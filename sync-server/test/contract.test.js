'use strict';

// The API contract with the Haven app (Haven/Services/Sync/SyncHTTPClient.swift
// and the Note / NoteTask models). These tests send payloads shaped exactly
// like the Swift encoder's output and check that the replies can be decoded
// by the Swift decoder.

const { describe, it, before, after } = require('node:test');
const assert = require('node:assert/strict');
const path = require('node:path');
const Database = require('better-sqlite3');
const { startServer, createAccount, request, swiftNote, swiftTask, tempDir } = require('./helpers');
const { openStore } = require('../db');
const { createClock } = require('../lib/clock');
const validate = require('../lib/validate');

// Swift's JSONDecoder with .iso8601 only accepts whole-second UTC dates.
const SWIFT_DATE = /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$/;

let srv;
before(async () => {
  srv = await startServer();
});
after(() => srv.close());

const push = (token, body) => request(srv.base, 'POST', '/sync/push', { token, body });
const pull = (token, since) =>
  request(srv.base, 'GET', since === undefined ? '/sync/pull' : `/sync/pull?since=${encodeURIComponent(since)}`, { token });

describe('Contract: response shapes match the Swift models', () => {
  it('pull returns exactly the keys of SyncPullResponse, Note and NoteTask', async () => {
    const { token } = createAccount(srv.store);
    const note = swiftNote({ folderID: 'FOLDER-1' });
    await push(token, { notes: [note], tasks: [swiftTask(note.id)], deletedNoteIDs: [], deletedTaskIDs: [] });

    const res = await pull(token);
    assert.equal(res.status, 200);
    assert.deepEqual(Object.keys(res.body).sort(), ['deletedNoteIDs', 'deletedTaskIDs', 'notes', 'serverTimestamp', 'tasks']);
    assert.equal(typeof res.body.serverTimestamp, 'string');
    assert.deepEqual(Object.keys(res.body.notes[0]).sort(),
      ['bodyHTML', 'bodyPlaintext', 'createdAt', 'folderID', 'id', 'isDeleted', 'isPinned', 'title', 'updatedAt']);
    assert.deepEqual(Object.keys(res.body.tasks[0]).sort(),
      ['createdAt', 'id', 'isCompleted', 'noteID', 'position', 'text', 'updatedAt']);
  });

  it('first sync sends no since parameter and gets everything', async () => {
    const { token } = createAccount(srv.store);
    await push(token, { notes: [swiftNote(), swiftNote()] });
    const res = await pull(token);
    assert.equal(res.status, 200);
    assert.equal(res.body.notes.length, 2);
  });

  it('dates come back in the whole-second form Swift can decode', async () => {
    const { token } = createAccount(srv.store);
    const note = swiftNote({ createdAt: '2026-11-29T10:15:00.123Z', updatedAt: '2026-11-29T11:15:00+01:00' });
    await push(token, { notes: [note], tasks: [swiftTask(note.id, { createdAt: '2026-01-02T03:04:05.999Z' })] });

    const res = await pull(token);
    const pulled = res.body.notes[0];
    assert.match(pulled.createdAt, SWIFT_DATE);
    assert.match(pulled.updatedAt, SWIFT_DATE);
    assert.equal(pulled.createdAt, '2026-11-29T10:15:00Z');
    assert.equal(pulled.updatedAt, '2026-11-29T10:15:00Z');
    assert.match(res.body.tasks[0].createdAt, SWIFT_DATE);
  });

  it('Swift-encoded dates round-trip unchanged', async () => {
    const { token } = createAccount(srv.store);
    const note = swiftNote();
    await push(token, { notes: [note] });
    const pulled = (await pull(token)).body.notes[0];
    assert.equal(pulled.createdAt, note.createdAt);
    assert.equal(pulled.updatedAt, note.updatedAt);
  });

  it('folderID round-trips, and is null when the app leaves it out', async () => {
    const { token } = createAccount(srv.store);
    const inFolder = swiftNote({ folderID: 'C0FFEE-FOLDER' });
    const noFolder = swiftNote(); // Swift omits nil optionals
    await push(token, { notes: [inFolder, noFolder] });

    const notes = (await pull(token)).body.notes;
    assert.equal(notes.find((n) => n.id === inFolder.id).folderID, 'C0FFEE-FOLDER');
    assert.equal(notes.find((n) => n.id === noFolder.id).folderID, null);
  });

  it('stores end-to-end encrypted fields byte for byte', async () => {
    const { token } = createAccount(srv.store);
    // What EncryptionService.encryptNote produces: base64 AES-GCM sealed boxes.
    const sealed = 'qL0rU3Qk7zWb2m5GJ9n4oA0b1c2d3e4f5g6h7i8j9k0lMnOpQrStUvWxYz+/AB==';
    const note = swiftNote({ title: sealed, bodyHTML: sealed, bodyPlaintext: sealed });
    await push(token, { notes: [note] });
    const pulled = (await pull(token)).body.notes[0];
    assert.equal(pulled.title, sealed);
    assert.equal(pulled.bodyHTML, sealed);
    assert.equal(pulled.bodyPlaintext, sealed);
  });

  it('push replies with a serverTimestamp', async () => {
    const { token } = createAccount(srv.store);
    const res = await push(token, { notes: [], tasks: [], deletedNoteIDs: [], deletedTaskIDs: [] });
    assert.equal(res.status, 200);
    assert.ok(!Number.isNaN(Date.parse(res.body.serverTimestamp)));
  });
});

describe('Contract: the since cursor never skips a change', () => {
  it('a change pushed right after a pull shows up in the next pull, even in the same millisecond', () => {
    const { userID } = createAccount(srv.store);
    let cursor = srv.store.pull(userID, '1970-01-01T00:00:00.000Z').serverTimestamp;
    // Call the store directly in a tight loop so pull, push and the next pull
    // land in the same millisecond; the old timestamp-based cursor lost these.
    for (let i = 0; i < 200; i++) {
      const note = validate.pushPayload({ notes: [swiftNote({ title: `n${i}` })] }, { maxItems: 10 });
      srv.store.push(userID, note);
      const next = srv.store.pull(userID, cursor);
      assert.deepEqual(next.notes.map((n) => n.id), [note.notes[0].id], `change ${i} must appear exactly once`);
      assert.ok(next.serverTimestamp > cursor);
      cursor = next.serverTimestamp;
    }
  });

  it('a pull right after a push does not return that push again', async () => {
    const { token } = createAccount(srv.store);
    await push(token, { notes: [swiftNote()] });
    const first = await pull(token);
    const second = await pull(token, first.body.serverTimestamp);
    assert.equal(first.body.notes.length, 1);
    assert.equal(second.body.notes.length, 0);
  });

  it('stamps keep increasing when the clock reports the same or an earlier time', () => {
    const future = new Date(Date.now() + 60_000).toISOString();
    const clock = createClock(future);
    const a = clock.next();
    const b = clock.next();
    assert.ok(a > future);
    assert.ok(b > a);
  });
});

describe('Contract: echoes from the app are not re-broadcast', () => {
  it('a note pushed back unchanged (only updatedAt differs) is not sent out again', async () => {
    const { token } = createAccount(srv.store);
    const note = swiftNote();
    await push(token, { notes: [note] });
    const cursor = (await pull(token)).body.serverTimestamp;

    await push(token, { notes: [{ ...note, updatedAt: '2026-11-29T12:00:00Z' }] });
    assert.equal((await pull(token, cursor)).body.notes.length, 0);

    await push(token, { notes: [{ ...note, title: 'Edited', updatedAt: '2026-11-29T12:01:00Z' }] });
    const changed = await pull(token, cursor);
    assert.equal(changed.body.notes.length, 1);
    assert.equal(changed.body.notes[0].title, 'Edited');
    assert.equal(changed.body.notes[0].updatedAt, '2026-11-29T12:01:00Z');
  });

  it('the same holds for tasks', async () => {
    const { token } = createAccount(srv.store);
    const task = swiftTask('NOTE-1');
    await push(token, { tasks: [task] });
    const cursor = (await pull(token)).body.serverTimestamp;
    await push(token, { tasks: [{ ...task, updatedAt: '2026-11-29T12:00:00Z' }] });
    assert.equal((await pull(token, cursor)).body.tasks.length, 0);
    await push(token, { tasks: [{ ...task, isCompleted: true }] });
    assert.equal((await pull(token, cursor)).body.tasks.length, 1);
  });
});

describe('Contract: deletions', () => {
  it('a note deleted and then pushed again is live (last operation wins)', async () => {
    const { token } = createAccount(srv.store);
    const note = swiftNote();
    await push(token, { notes: [note] });
    await push(token, { deletedNoteIDs: [note.id] });
    await push(token, { notes: [{ ...note, title: 'Back again' }] });

    const res = await pull(token);
    assert.equal(res.body.notes.find((n) => n.id === note.id).title, 'Back again');
    assert.ok(!res.body.deletedNoteIDs.includes(note.id));
  });

  it('deleting again reaches devices that already saw the first deletion', async () => {
    const { token } = createAccount(srv.store);
    const note = swiftNote();
    await push(token, { notes: [note] });
    await push(token, { deletedNoteIDs: [note.id] });
    const cursor = (await pull(token)).body.serverTimestamp;

    await push(token, { notes: [note] });
    await push(token, { deletedNoteIDs: [note.id] });
    const res = await pull(token, cursor);
    assert.deepEqual(res.body.deletedNoteIDs, [note.id]);
    assert.equal(res.body.notes.length, 0);
  });

  it('a note edited and deleted in the same push ends up deleted', async () => {
    const { token } = createAccount(srv.store);
    const note = swiftNote();
    await push(token, { notes: [note], deletedNoteIDs: [note.id] });
    const res = await pull(token);
    assert.equal(res.body.notes.length, 0);
    assert.deepEqual(res.body.deletedNoteIDs, [note.id]);
  });
});

describe('Upgrading a database from the first private release', () => {
  it('adds the new columns and tables and keeps existing notes', () => {
    const dir = tempDir();
    const file = path.join(dir, 'old.db');
    const legacy = new Database(file);
    legacy.exec(`
      CREATE TABLE users (id TEXT PRIMARY KEY, email TEXT UNIQUE NOT NULL, password_hash TEXT NOT NULL,
        created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')));
      CREATE TABLE notes (id TEXT NOT NULL, user_id TEXT NOT NULL, title TEXT NOT NULL DEFAULT '',
        body_html TEXT NOT NULL DEFAULT '', body_plaintext TEXT NOT NULL DEFAULT '',
        is_pinned INTEGER NOT NULL DEFAULT 0, is_deleted INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL, updated_at TEXT NOT NULL,
        server_updated_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ', 'now')),
        PRIMARY KEY (id, user_id), FOREIGN KEY (user_id) REFERENCES users(id));
      INSERT INTO users (id, email, password_hash) VALUES ('u1', 'old@example.com', '$2b$10$abcdefghijklmnopqrstuv');
      INSERT INTO notes (id, user_id, title, created_at, updated_at)
        VALUES ('n1', 'u1', 'Old note', '2026-03-26T09:00:00.123Z', '2026-03-26T09:30:00.456Z');
    `);
    legacy.close();

    const store = openStore(file);
    try {
      assert.equal(store.db.pragma('user_version', { simple: true }), 2);
      const { token } = store.createToken('u1', { name: 'after upgrade' });
      assert.ok(store.authenticateToken(token));
      const result = store.pull('u1', '1970-01-01T00:00:00.000Z');
      assert.equal(result.notes[0].title, 'Old note');
      assert.equal(result.notes[0].createdAt, '2026-03-26T09:00:00Z');
      assert.equal(result.notes[0].folderID, null);
      assert.ok(result.serverTimestamp > '2026-03-26');
    } finally {
      store.close();
    }
  });
});
