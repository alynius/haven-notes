const { describe, it, before, after } = require('node:test');
const assert = require('node:assert/strict');
const path = require('node:path');
const fs = require('node:fs');
const os = require('node:os');
const crypto = require('node:crypto');

// ---------------------------------------------------------------------------
// Setup: configure env vars BEFORE requiring the app so that server.js picks
// up the test values. Registration is off by default, so turn it on here, and
// raise the login rate limit because these tests register many accounts.
// ---------------------------------------------------------------------------
const tmpDir = fs.mkdtempSync(path.join(os.tmpdir(), 'haven-test-'));
const DB_FILE = path.join(tmpDir, 'test.db');

process.env.DB_PATH = DB_FILE;
process.env.ALLOW_REGISTRATION = 'true';
process.env.AUTH_RATE_LIMIT_MAX = '1000';
process.env.BCRYPT_ROUNDS = '10';
process.env.LOG_REQUESTS = 'false';

const app = require('../server');

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------
let server;
let BASE;

function url(p) {
  return `${BASE}${p}`;
}

async function registerUser(email, password) {
  const res = await fetch(url('/auth/register'), {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email, password }),
  });
  const body = await res.json();
  return { status: res.status, body };
}

async function loginUser(email, password) {
  const res = await fetch(url('/auth/login'), {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ email, password }),
  });
  const body = await res.json();
  return { status: res.status, body };
}

async function pushData(token, data) {
  const res = await fetch(url('/sync/push'), {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${token}`,
    },
    body: JSON.stringify(data),
  });
  const body = await res.json();
  return { status: res.status, body };
}

async function pullData(token, since = '1970-01-01T00:00:00.000Z') {
  const res = await fetch(url(`/sync/pull?since=${encodeURIComponent(since)}`), {
    headers: { Authorization: `Bearer ${token}` },
  });
  const body = await res.json();
  return { status: res.status, body };
}

function makeNote(overrides = {}) {
  const now = new Date().toISOString();
  return {
    id: crypto.randomUUID(),
    title: 'Test Note',
    bodyHTML: '<p>Hello</p>',
    bodyPlaintext: 'Hello',
    isPinned: false,
    isDeleted: false,
    createdAt: now,
    updatedAt: now,
    ...overrides,
  };
}

function makeTask(noteID, overrides = {}) {
  const now = new Date().toISOString();
  return {
    id: crypto.randomUUID(),
    noteID,
    text: 'Test Task',
    isCompleted: false,
    position: 0,
    createdAt: now,
    updatedAt: now,
    ...overrides,
  };
}

/** Unique email per call to avoid collisions between tests. */
let emailCounter = 0;
function uniqueEmail() {
  return `user${++emailCounter}-${Date.now()}@test.com`;
}

// ---------------------------------------------------------------------------
// Lifecycle
// ---------------------------------------------------------------------------
before(() => {
  return new Promise((resolve) => {
    // Listen on port 0 to get a random available port
    server = app.listen(0, () => {
      const { port } = server.address();
      BASE = `http://127.0.0.1:${port}`;
      resolve();
    });
  });
});

after(() => {
  return new Promise((resolve) => {
    server.close(() => {
      app.locals.store.close();
      // Clean up temp DB
      try {
        fs.rmSync(tmpDir, { recursive: true, force: true });
      } catch {
        // best-effort cleanup
      }
      resolve();
    });
  });
});

// ===========================================================================
// 1. Health Check
// ===========================================================================
describe('Health Check', () => {
  it('returns 200 with status "ok"', async () => {
    const res = await fetch(url('/health'));
    assert.equal(res.status, 200);
    const body = await res.json();
    assert.equal(body.status, 'ok');
  });

  it('response has timestamp and service name', async () => {
    const res = await fetch(url('/health'));
    const body = await res.json();
    assert.ok(body.timestamp, 'should have timestamp');
    assert.equal(body.service, 'haven-sync-server');
    // Timestamp should be a valid ISO string
    assert.ok(!isNaN(Date.parse(body.timestamp)), 'timestamp should be valid ISO date');
  });
});

// ===========================================================================
// 2. Auth - Register
// ===========================================================================
describe('Auth - Register', () => {
  it('registers a new user successfully (201)', async () => {
    const { status } = await registerUser(uniqueEmail(), 'password123');
    assert.equal(status, 201);
  });

  it('returns token and userID', async () => {
    const { body } = await registerUser(uniqueEmail(), 'password123');
    assert.ok(body.token, 'should return a token');
    assert.ok(body.userID, 'should return a userID');
    assert.equal(typeof body.token, 'string');
    assert.equal(typeof body.userID, 'string');
  });

  it('rejects missing email (400)', async () => {
    const res = await fetch(url('/auth/register'), {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ password: 'password123' }),
    });
    assert.equal(res.status, 400);
  });

  it('rejects missing password (400)', async () => {
    const res = await fetch(url('/auth/register'), {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email: uniqueEmail() }),
    });
    assert.equal(res.status, 400);
  });

  it('rejects short password < 8 chars (400)', async () => {
    const { status } = await registerUser(uniqueEmail(), 'short');
    assert.equal(status, 400);
  });

  it('rejects invalid email format (400)', async () => {
    const { status } = await registerUser('not-an-email', 'password123');
    assert.equal(status, 400);
  });

  it('rejects duplicate email (409)', async () => {
    const email = uniqueEmail();
    await registerUser(email, 'password123');
    const { status } = await registerUser(email, 'password456');
    assert.equal(status, 409);
  });
});

// ===========================================================================
// 3. Auth - Login
// ===========================================================================
describe('Auth - Login', () => {
  const loginEmail = uniqueEmail();
  const loginPassword = 'securepassword';

  before(async () => {
    await registerUser(loginEmail, loginPassword);
  });

  it('logs in with correct credentials (200)', async () => {
    const { status } = await loginUser(loginEmail, loginPassword);
    assert.equal(status, 200);
  });

  it('returns token and userID', async () => {
    const { body } = await loginUser(loginEmail, loginPassword);
    assert.ok(body.token, 'should return a token');
    assert.ok(body.userID, 'should return a userID');
  });

  it('rejects wrong password (401)', async () => {
    const { status } = await loginUser(loginEmail, 'wrongpassword');
    assert.equal(status, 401);
  });

  it('rejects non-existent email (401)', async () => {
    const { status } = await loginUser('ghost@nowhere.com', 'password123');
    assert.equal(status, 401);
  });

  it('rejects missing fields (400)', async () => {
    const res = await fetch(url('/auth/login'), {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({}),
    });
    assert.equal(res.status, 400);
  });
});

// ===========================================================================
// 4. Sync - Push
// ===========================================================================
describe('Sync - Push', () => {
  let token;

  before(async () => {
    const { body } = await registerUser(uniqueEmail(), 'password123');
    token = body.token;
  });

  it('rejects without auth token (401)', async () => {
    const res = await fetch(url('/sync/push'), {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ notes: [] }),
    });
    assert.equal(res.status, 401);
  });

  it('rejects with invalid token (401)', async () => {
    const res = await fetch(url('/sync/push'), {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: 'Bearer totally.invalid.token',
      },
      body: JSON.stringify({ notes: [] }),
    });
    assert.equal(res.status, 401);
  });

  it('pushes a single note successfully', async () => {
    const note = makeNote({ title: 'Single push' });
    const { status, body } = await pushData(token, { notes: [note] });
    assert.equal(status, 200);
    assert.ok(body.serverTimestamp);
  });

  it('pushes multiple notes + tasks', async () => {
    const note1 = makeNote({ title: 'Note A' });
    const note2 = makeNote({ title: 'Note B' });
    const task1 = makeTask(note1.id, { text: 'Task 1' });
    const task2 = makeTask(note2.id, { text: 'Task 2' });

    const { status } = await pushData(token, {
      notes: [note1, note2],
      tasks: [task1, task2],
    });
    assert.equal(status, 200);
  });

  it('pushes note updates (upsert)', async () => {
    const note = makeNote({ title: 'Original' });
    await pushData(token, { notes: [note] });

    // Update the same note
    const updated = { ...note, title: 'Updated', updatedAt: new Date().toISOString() };
    const { status } = await pushData(token, { notes: [updated] });
    assert.equal(status, 200);

    // Verify the update took effect
    const pull = await pullData(token);
    const found = pull.body.notes.find((n) => n.id === note.id);
    assert.ok(found, 'note should exist after upsert');
    assert.equal(found.title, 'Updated');
  });

  it('pushes deletions (deletedNoteIDs, deletedTaskIDs)', async () => {
    const note = makeNote({ title: 'To be deleted' });
    const task = makeTask(note.id, { text: 'Also deleted' });
    await pushData(token, { notes: [note], tasks: [task] });

    const { status } = await pushData(token, {
      deletedNoteIDs: [note.id],
      deletedTaskIDs: [task.id],
    });
    assert.equal(status, 200);
  });

  it('returns serverTimestamp', async () => {
    const { body } = await pushData(token, { notes: [] });
    assert.ok(body.serverTimestamp, 'response should include serverTimestamp');
    assert.ok(!isNaN(Date.parse(body.serverTimestamp)), 'serverTimestamp should be valid ISO date');
  });
});

// ===========================================================================
// 5. Sync - Pull
// ===========================================================================
describe('Sync - Pull', () => {
  let token;

  before(async () => {
    const { body } = await registerUser(uniqueEmail(), 'password123');
    token = body.token;
  });

  it('rejects without auth token (401)', async () => {
    const res = await fetch(url('/sync/pull?since=1970-01-01T00:00:00.000Z'));
    assert.equal(res.status, 401);
  });

  it('pulls all data with since=1970 (initial sync)', async () => {
    const note = makeNote({ title: 'Pull test' });
    await pushData(token, { notes: [note] });

    const { status, body } = await pullData(token, '1970-01-01T00:00:00.000Z');
    assert.equal(status, 200);
    assert.ok(Array.isArray(body.notes));
    assert.ok(Array.isArray(body.tasks));
    assert.ok(Array.isArray(body.deletedNoteIDs));
    assert.ok(Array.isArray(body.deletedTaskIDs));
    assert.ok(body.notes.length >= 1, 'should return at least the pushed note');
  });

  it('pulls only changes since a specific timestamp', async () => {
    // Push a note, record timestamp, then push another note
    const note1 = makeNote({ title: 'Before' });
    await pushData(token, { notes: [note1] });

    // Small delay so server_updated_at differs
    await new Promise((r) => setTimeout(r, 50));
    const midpoint = new Date().toISOString();
    await new Promise((r) => setTimeout(r, 50));

    const note2 = makeNote({ title: 'After' });
    await pushData(token, { notes: [note2] });

    const { body } = await pullData(token, midpoint);
    const titles = body.notes.map((n) => n.title);
    assert.ok(titles.includes('After'), 'should include note pushed after midpoint');
    assert.ok(!titles.includes('Before'), 'should NOT include note pushed before midpoint');
  });

  it('returns deleted note/task IDs from tombstones', async () => {
    const note = makeNote({ title: 'Will be deleted' });
    const task = makeTask(note.id, { text: 'Task to delete' });
    await pushData(token, { notes: [note], tasks: [task] });

    await pushData(token, {
      deletedNoteIDs: [note.id],
      deletedTaskIDs: [task.id],
    });

    const { body } = await pullData(token);
    assert.ok(body.deletedNoteIDs.includes(note.id), 'deleted note ID should appear');
    assert.ok(body.deletedTaskIDs.includes(task.id), 'deleted task ID should appear');
  });

  it('returns correct camelCase field names (bodyHTML, isPinned, noteID, isCompleted)', async () => {
    const note = makeNote({
      title: 'CamelCase check',
      bodyHTML: '<p>Body</p>',
      isPinned: true,
    });
    const task = makeTask(note.id, { text: 'CC task', isCompleted: true });
    await pushData(token, { notes: [note], tasks: [task] });

    const { body } = await pullData(token);
    const pulledNote = body.notes.find((n) => n.id === note.id);
    assert.ok(pulledNote, 'note should be returned');
    assert.ok('bodyHTML' in pulledNote, 'should have bodyHTML key');
    assert.ok('isPinned' in pulledNote, 'should have isPinned key');
    assert.equal(pulledNote.isPinned, true);

    const pulledTask = body.tasks.find((t) => t.id === task.id);
    assert.ok(pulledTask, 'task should be returned');
    assert.ok('noteID' in pulledTask, 'should have noteID key');
    assert.ok('isCompleted' in pulledTask, 'should have isCompleted key');
    assert.equal(pulledTask.isCompleted, true);
  });

  it('different users cannot see each other\'s data', async () => {
    // User A already has data. Register User B and push different data.
    const { body: userB } = await registerUser(uniqueEmail(), 'password123');
    const noteB = makeNote({ title: 'User B private note' });
    await pushData(userB.token, { notes: [noteB] });

    // User A should NOT see User B's note
    const pullA = await pullData(token);
    const titlesA = pullA.body.notes.map((n) => n.title);
    assert.ok(!titlesA.includes('User B private note'), 'User A must not see User B data');

    // User B should NOT see User A's notes
    const pullB = await pullData(userB.token);
    const titlesB = pullB.body.notes.map((n) => n.title);
    assert.ok(!titlesB.includes('Pull test'), 'User B must not see User A data');
  });
});

// ===========================================================================
// 6. Full Sync Flow
// ===========================================================================
describe('Full Sync Flow', () => {
  it('register -> push notes -> pull notes -> verify round-trip', async () => {
    const email = uniqueEmail();
    const { body: reg } = await registerUser(email, 'password123');

    const note = makeNote({
      title: 'Round-trip',
      bodyHTML: '<p>Content</p>',
      bodyPlaintext: 'Content',
      isPinned: true,
    });
    await pushData(reg.token, { notes: [note] });

    const pull = await pullData(reg.token);
    const found = pull.body.notes.find((n) => n.id === note.id);
    assert.ok(found, 'pushed note should be pullable');
    assert.equal(found.title, 'Round-trip');
    assert.equal(found.bodyHTML, '<p>Content</p>');
    assert.equal(found.isPinned, true);
  });

  it('push update -> pull -> verify updated content', async () => {
    const { body: reg } = await registerUser(uniqueEmail(), 'password123');

    const note = makeNote({ title: 'V1' });
    const pushResult = await pushData(reg.token, { notes: [note] });
    const ts = pushResult.body.serverTimestamp;

    // Small delay to ensure server_updated_at differs
    await new Promise((r) => setTimeout(r, 50));

    const updated = { ...note, title: 'V2', updatedAt: new Date().toISOString() };
    await pushData(reg.token, { notes: [updated] });

    const pull = await pullData(reg.token, ts);
    const found = pull.body.notes.find((n) => n.id === note.id);
    assert.ok(found, 'updated note should appear in pull');
    assert.equal(found.title, 'V2');
  });

  it('push delete -> pull -> verify deletion appears', async () => {
    const { body: reg } = await registerUser(uniqueEmail(), 'password123');

    const note = makeNote({ title: 'Delete me' });
    await pushData(reg.token, { notes: [note] });

    await pushData(reg.token, { deletedNoteIDs: [note.id] });

    const pull = await pullData(reg.token);
    assert.ok(
      pull.body.deletedNoteIDs.includes(note.id),
      'deleted note ID should appear in pull'
    );
    // The note itself should no longer be in the notes array
    const found = pull.body.notes.find((n) => n.id === note.id);
    assert.ok(!found, 'deleted note should not appear in notes array');
  });

  it('two users: push data, verify isolation', async () => {
    const { body: a } = await registerUser(uniqueEmail(), 'password123');
    const { body: b } = await registerUser(uniqueEmail(), 'password123');

    const noteA = makeNote({ title: 'Alice note' });
    const noteB = makeNote({ title: 'Bob note' });
    const taskA = makeTask(noteA.id, { text: 'Alice task' });
    const taskB = makeTask(noteB.id, { text: 'Bob task' });

    await pushData(a.token, { notes: [noteA], tasks: [taskA] });
    await pushData(b.token, { notes: [noteB], tasks: [taskB] });

    const pullA = await pullData(a.token);
    const pullB = await pullData(b.token);

    // Alice only sees her own data
    assert.equal(pullA.body.notes.length, 1);
    assert.equal(pullA.body.notes[0].title, 'Alice note');
    assert.equal(pullA.body.tasks.length, 1);
    assert.equal(pullA.body.tasks[0].text, 'Alice task');

    // Bob only sees his own data
    assert.equal(pullB.body.notes.length, 1);
    assert.equal(pullB.body.notes[0].title, 'Bob note');
    assert.equal(pullB.body.tasks.length, 1);
    assert.equal(pullB.body.tasks[0].text, 'Bob task');
  });
});
