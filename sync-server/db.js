'use strict';

const fs = require('node:fs');
const path = require('node:path');
const crypto = require('node:crypto');
const Database = require('better-sqlite3');
const { createClock } = require('./lib/clock');
const { generateToken, hashToken } = require('./lib/tokens');

/**
 * Schema migrations, applied in order and tracked with PRAGMA user_version.
 * Version 1 is the schema of the first (private) release, written with
 * IF NOT EXISTS so databases created by that release upgrade in place.
 */
const MIGRATIONS = [
  // 1: base schema
  (db) => {
    db.exec(`
      CREATE TABLE IF NOT EXISTS users (
        id TEXT PRIMARY KEY,
        email TEXT UNIQUE NOT NULL,
        password_hash TEXT NOT NULL,
        created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
      );

      CREATE TABLE IF NOT EXISTS notes (
        id TEXT NOT NULL,
        user_id TEXT NOT NULL,
        title TEXT NOT NULL DEFAULT '',
        body_html TEXT NOT NULL DEFAULT '',
        body_plaintext TEXT NOT NULL DEFAULT '',
        is_pinned INTEGER NOT NULL DEFAULT 0,
        is_deleted INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        server_updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
        PRIMARY KEY (id, user_id),
        FOREIGN KEY (user_id) REFERENCES users(id)
      );

      CREATE TABLE IF NOT EXISTS tasks (
        id TEXT NOT NULL,
        user_id TEXT NOT NULL,
        note_id TEXT NOT NULL,
        text TEXT NOT NULL DEFAULT '',
        is_completed INTEGER NOT NULL DEFAULT 0,
        position INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        server_updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
        PRIMARY KEY (id, user_id),
        FOREIGN KEY (user_id) REFERENCES users(id)
      );

      CREATE TABLE IF NOT EXISTS tombstones (
        id TEXT NOT NULL,
        user_id TEXT NOT NULL,
        entity_type TEXT NOT NULL CHECK (entity_type IN ('note', 'task')),
        deleted_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
        PRIMARY KEY (id, user_id, entity_type)
      );

      CREATE INDEX IF NOT EXISTS idx_notes_user_updated ON notes(user_id, server_updated_at);
      CREATE INDEX IF NOT EXISTS idx_tasks_user_updated ON tasks(user_id, server_updated_at);
      CREATE INDEX IF NOT EXISTS idx_tombstones_user_deleted ON tombstones(user_id, deleted_at);
    `);
  },

  // 2: folder IDs on notes (the app sends folderID) and revocable device tokens
  (db) => {
    const columns = db.prepare(`PRAGMA table_info(notes)`).all().map((c) => c.name);
    if (!columns.includes('folder_id')) {
      db.exec(`ALTER TABLE notes ADD COLUMN folder_id TEXT`);
    }
    db.exec(`
      CREATE TABLE IF NOT EXISTS tokens (
        id TEXT PRIMARY KEY,
        user_id TEXT NOT NULL REFERENCES users(id),
        name TEXT NOT NULL DEFAULT '',
        token_hash TEXT NOT NULL UNIQUE,
        created_at TEXT NOT NULL,
        last_used_at TEXT,
        expires_at TEXT
      );
      CREATE INDEX IF NOT EXISTS idx_tokens_user ON tokens(user_id);
    `);
  },
];

function migrate(db) {
  const current = db.pragma('user_version', { simple: true });
  for (let version = current + 1; version <= MIGRATIONS.length; version++) {
    db.transaction(() => {
      MIGRATIONS[version - 1](db);
      db.pragma(`user_version = ${version}`);
    })();
  }
}

// Dates written by older releases may carry fractional seconds; the app's
// decoder only reads whole seconds, so normalise on the way out.
function swiftDate(value) {
  const ms = Date.parse(value);
  return Number.isNaN(ms) ? value : new Date(ms).toISOString().replace(/\.\d{3}Z$/, 'Z');
}

const HOUR_MS = 60 * 60 * 1000;

function openStore(dbPath) {
  const isNewFile = !fs.existsSync(dbPath);
  fs.mkdirSync(path.dirname(dbPath), { recursive: true, mode: 0o700 });

  const db = new Database(dbPath);
  if (isNewFile) {
    // Notes are private: keep the database readable by the server's user only.
    // SQLite gives the -wal and -shm files the same permissions.
    try {
      fs.chmodSync(dbPath, 0o600);
    } catch {
      // Not fatal (e.g. on file systems without Unix permissions).
    }
  }

  db.pragma('journal_mode = WAL');
  db.pragma('foreign_keys = ON');
  migrate(db);

  const s = {
    // Users
    insertUser: db.prepare(`INSERT INTO users (id, email, password_hash, created_at) VALUES (?, ?, ?, ?)`),
    getUserByEmail: db.prepare(`SELECT id, email, password_hash FROM users WHERE email = ?`),
    setPassword: db.prepare(`UPDATE users SET password_hash = ? WHERE id = ?`),
    listUsers: db.prepare(`
      SELECT u.id, u.email, u.created_at,
        (SELECT COUNT(*) FROM notes n WHERE n.user_id = u.id) AS notes,
        (SELECT COUNT(*) FROM tokens t WHERE t.user_id = u.id) AS tokens
      FROM users u ORDER BY u.created_at
    `),
    deleteUserNotes: db.prepare(`DELETE FROM notes WHERE user_id = ?`),
    deleteUserTasks: db.prepare(`DELETE FROM tasks WHERE user_id = ?`),
    deleteUserTombstones: db.prepare(`DELETE FROM tombstones WHERE user_id = ?`),
    deleteUserTokens: db.prepare(`DELETE FROM tokens WHERE user_id = ?`),
    deleteUser: db.prepare(`DELETE FROM users WHERE id = ?`),

    // Tokens
    insertToken: db.prepare(`
      INSERT INTO tokens (id, user_id, name, token_hash, created_at, expires_at)
      VALUES (?, ?, ?, ?, ?, ?)
    `),
    findToken: db.prepare(`
      SELECT t.id, t.user_id, t.expires_at, t.last_used_at, u.email
      FROM tokens t JOIN users u ON u.id = t.user_id
      WHERE t.token_hash = ?
    `),
    touchToken: db.prepare(`UPDATE tokens SET last_used_at = ? WHERE id = ?`),
    listTokens: db.prepare(`
      SELECT t.id, u.email, t.name, t.created_at, t.last_used_at, t.expires_at
      FROM tokens t JOIN users u ON u.id = t.user_id
      ORDER BY u.email, t.created_at
    `),
    revokeToken: db.prepare(`DELETE FROM tokens WHERE id = ?`),

    // Notes. The app pushes a note back after applying it from a pull (with
    // a fresh updatedAt), so an upsert whose content is unchanged is skipped;
    // otherwise every device would re-send every note on every sync.
    upsertNote: db.prepare(`
      INSERT INTO notes (id, user_id, title, body_html, body_plaintext, is_pinned, is_deleted, folder_id, created_at, updated_at, server_updated_at)
      VALUES (@id, @user_id, @title, @body_html, @body_plaintext, @is_pinned, @is_deleted, @folder_id, @created_at, @updated_at, @stamp)
      ON CONFLICT(id, user_id) DO UPDATE SET
        title = excluded.title,
        body_html = excluded.body_html,
        body_plaintext = excluded.body_plaintext,
        is_pinned = excluded.is_pinned,
        is_deleted = excluded.is_deleted,
        folder_id = excluded.folder_id,
        updated_at = excluded.updated_at,
        server_updated_at = excluded.server_updated_at
      WHERE notes.title IS NOT excluded.title
         OR notes.body_html IS NOT excluded.body_html
         OR notes.body_plaintext IS NOT excluded.body_plaintext
         OR notes.is_pinned IS NOT excluded.is_pinned
         OR notes.is_deleted IS NOT excluded.is_deleted
         OR notes.folder_id IS NOT excluded.folder_id
    `),
    pullNotes: db.prepare(`
      SELECT id, title, body_html, body_plaintext, is_pinned, is_deleted, folder_id, created_at, updated_at
      FROM notes WHERE user_id = ? AND server_updated_at > ?
    `),
    deleteNote: db.prepare(`DELETE FROM notes WHERE id = ? AND user_id = ?`),

    // Tasks
    upsertTask: db.prepare(`
      INSERT INTO tasks (id, user_id, note_id, text, is_completed, position, created_at, updated_at, server_updated_at)
      VALUES (@id, @user_id, @note_id, @text, @is_completed, @position, @created_at, @updated_at, @stamp)
      ON CONFLICT(id, user_id) DO UPDATE SET
        note_id = excluded.note_id,
        text = excluded.text,
        is_completed = excluded.is_completed,
        position = excluded.position,
        updated_at = excluded.updated_at,
        server_updated_at = excluded.server_updated_at
      WHERE tasks.note_id IS NOT excluded.note_id
         OR tasks.text IS NOT excluded.text
         OR tasks.is_completed IS NOT excluded.is_completed
         OR tasks.position IS NOT excluded.position
    `),
    pullTasks: db.prepare(`
      SELECT id, note_id, text, is_completed, position, created_at, updated_at
      FROM tasks WHERE user_id = ? AND server_updated_at > ?
    `),
    deleteTask: db.prepare(`DELETE FROM tasks WHERE id = ? AND user_id = ?`),

    // Tombstones: the latest operation the server received wins, so a delete
    // refreshes the tombstone and a later upsert of the same ID clears it.
    upsertTombstone: db.prepare(`
      INSERT INTO tombstones (id, user_id, entity_type, deleted_at) VALUES (?, ?, ?, ?)
      ON CONFLICT(id, user_id, entity_type) DO UPDATE SET deleted_at = excluded.deleted_at
    `),
    clearTombstone: db.prepare(`DELETE FROM tombstones WHERE id = ? AND user_id = ? AND entity_type = ?`),
    pullDeleted: db.prepare(`
      SELECT id FROM tombstones WHERE user_id = ? AND entity_type = ? AND deleted_at > ?
    `),

    latestStamp: db.prepare(`
      SELECT MAX(stamp) AS stamp FROM (
        SELECT MAX(server_updated_at) AS stamp FROM notes
        UNION ALL SELECT MAX(server_updated_at) FROM tasks
        UNION ALL SELECT MAX(deleted_at) FROM tombstones
      )
    `),
    ping: db.prepare(`SELECT 1 AS ok`),
  };

  const clock = createClock(s.latestStamp.get().stamp);

  const store = {
    db,

    // ---- users -----------------------------------------------------------
    createUser(email, passwordHash) {
      const id = crypto.randomUUID();
      s.insertUser.run(id, email, passwordHash, new Date().toISOString());
      return { id, email };
    },

    getUserByEmail(email) {
      return s.getUserByEmail.get(email) || null;
    },

    setPassword(userID, passwordHash) {
      s.setPassword.run(passwordHash, userID);
    },

    listUsers() {
      return s.listUsers.all();
    },

    /** Remove a user and everything they synced. */
    deleteUser: db.transaction((userID) => {
      s.deleteUserNotes.run(userID);
      s.deleteUserTasks.run(userID);
      s.deleteUserTombstones.run(userID);
      s.deleteUserTokens.run(userID);
      s.deleteUser.run(userID);
    }),

    // ---- device tokens ---------------------------------------------------
    /** Create a device token. The plain token is returned once and never stored. */
    createToken(userID, { name = '', expiresAt = null } = {}) {
      const id = crypto.randomUUID();
      const token = generateToken();
      s.insertToken.run(id, userID, String(name).slice(0, 100), hashToken(token), new Date().toISOString(), expiresAt);
      return { id, token };
    },

    /** Look up the user for a presented token, or null if it is unknown or expired. */
    authenticateToken(token) {
      const row = s.findToken.get(hashToken(token));
      if (!row) return null;
      const now = Date.now();
      if (row.expires_at && Date.parse(row.expires_at) <= now) return null;
      if (!row.last_used_at || now - Date.parse(row.last_used_at) > HOUR_MS) {
        s.touchToken.run(new Date(now).toISOString(), row.id);
      }
      return { userID: row.user_id, email: row.email, tokenID: row.id };
    },

    listTokens() {
      return s.listTokens.all();
    },

    revokeToken(tokenID) {
      return s.revokeToken.run(tokenID).changes > 0;
    },

    // ---- sync ------------------------------------------------------------
    push: db.transaction((userID, { notes, tasks, deletedNoteIDs, deletedTaskIDs }) => {
      const stamp = clock.next();
      for (const note of notes) {
        s.upsertNote.run({ ...note, user_id: userID, stamp });
        s.clearTombstone.run(note.id, userID, 'note');
      }
      for (const task of tasks) {
        s.upsertTask.run({ ...task, user_id: userID, stamp });
        s.clearTombstone.run(task.id, userID, 'task');
      }
      for (const noteID of deletedNoteIDs) {
        s.deleteNote.run(noteID, userID);
        s.upsertTombstone.run(noteID, userID, 'note', stamp);
      }
      for (const taskID of deletedTaskIDs) {
        s.deleteTask.run(taskID, userID);
        s.upsertTombstone.run(taskID, userID, 'task', stamp);
      }
      return stamp;
    }),

    pull: db.transaction((userID, since) => {
      // Reserve a stamp first: anything stored after this pull gets a later
      // stamp, so passing this value back as `since` never skips a change.
      const serverTimestamp = clock.next();

      const notes = s.pullNotes.all(userID, since).map((row) => ({
        id: row.id,
        title: row.title,
        bodyHTML: row.body_html,
        bodyPlaintext: row.body_plaintext,
        isPinned: row.is_pinned === 1,
        isDeleted: row.is_deleted === 1,
        folderID: row.folder_id,
        createdAt: swiftDate(row.created_at),
        updatedAt: swiftDate(row.updated_at),
      }));

      const tasks = s.pullTasks.all(userID, since).map((row) => ({
        id: row.id,
        noteID: row.note_id,
        text: row.text,
        isCompleted: row.is_completed === 1,
        position: row.position,
        createdAt: swiftDate(row.created_at),
        updatedAt: swiftDate(row.updated_at),
      }));

      const deletedNoteIDs = s.pullDeleted.all(userID, 'note', since).map((row) => row.id);
      const deletedTaskIDs = s.pullDeleted.all(userID, 'task', since).map((row) => row.id);

      return { notes, tasks, deletedNoteIDs, deletedTaskIDs, serverTimestamp };
    }),

    // ---- maintenance -----------------------------------------------------
    ping() {
      return s.ping.get().ok === 1;
    },

    /** Write a consistent copy of the database while the server keeps running. */
    backup(destination) {
      return db.backup(destination);
    },

    close() {
      if (db.open) db.close();
    },
  };

  return store;
}

module.exports = { openStore };
