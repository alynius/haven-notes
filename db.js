const Database = require('better-sqlite3');
const path = require('path');

const DB_PATH = process.env.DB_PATH || path.join(__dirname, 'haven.db');

const db = new Database(DB_PATH);

// Enable WAL mode for better concurrent read performance
db.pragma('journal_mode = WAL');
db.pragma('foreign_keys = ON');

// Create tables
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

// Prepared statements for reuse
const stmts = {
  // Users
  insertUser: db.prepare(`INSERT INTO users (id, email, password_hash) VALUES (?, ?, ?)`),
  getUserByEmail: db.prepare(`SELECT id, email, password_hash FROM users WHERE email = ?`),
  getUserByID: db.prepare(`SELECT id, email FROM users WHERE id = ?`),

  // Notes
  upsertNote: db.prepare(`
    INSERT INTO notes (id, user_id, title, body_html, body_plaintext, is_pinned, is_deleted, created_at, updated_at, server_updated_at)
    VALUES (@id, @user_id, @title, @body_html, @body_plaintext, @is_pinned, @is_deleted, @created_at, @updated_at, strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
    ON CONFLICT(id, user_id) DO UPDATE SET
      title = @title,
      body_html = @body_html,
      body_plaintext = @body_plaintext,
      is_pinned = @is_pinned,
      is_deleted = @is_deleted,
      updated_at = @updated_at,
      server_updated_at = strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
  `),

  pullNotes: db.prepare(`
    SELECT id, title, body_html, body_plaintext, is_pinned, is_deleted, created_at, updated_at
    FROM notes WHERE user_id = ? AND server_updated_at > ?
  `),

  deleteNote: db.prepare(`DELETE FROM notes WHERE id = ? AND user_id = ?`),

  // Tasks
  upsertTask: db.prepare(`
    INSERT INTO tasks (id, user_id, note_id, text, is_completed, position, created_at, updated_at, server_updated_at)
    VALUES (@id, @user_id, @note_id, @text, @is_completed, @position, @created_at, @updated_at, strftime('%Y-%m-%dT%H:%M:%fZ', 'now'))
    ON CONFLICT(id, user_id) DO UPDATE SET
      note_id = @note_id,
      text = @text,
      is_completed = @is_completed,
      position = @position,
      updated_at = @updated_at,
      server_updated_at = strftime('%Y-%m-%dT%H:%M:%fZ', 'now')
  `),

  pullTasks: db.prepare(`
    SELECT id, note_id, text, is_completed, position, created_at, updated_at
    FROM tasks WHERE user_id = ? AND server_updated_at > ?
  `),

  deleteTask: db.prepare(`DELETE FROM tasks WHERE id = ? AND user_id = ?`),

  // Tombstones
  insertTombstone: db.prepare(`
    INSERT OR IGNORE INTO tombstones (id, user_id, entity_type) VALUES (?, ?, ?)
  `),

  pullDeletedNotes: db.prepare(`
    SELECT id FROM tombstones WHERE user_id = ? AND entity_type = 'note' AND deleted_at > ?
  `),

  pullDeletedTasks: db.prepare(`
    SELECT id FROM tombstones WHERE user_id = ? AND entity_type = 'task' AND deleted_at > ?
  `),
};

module.exports = { db, stmts };
