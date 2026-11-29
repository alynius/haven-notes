'use strict';

// Shared helpers for the test files. Each call to startServer() gets its own
// temporary database and its own configuration, so tests can try settings
// such as low rate limits without affecting each other.

const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const crypto = require('node:crypto');
const { loadConfig } = require('../config');
const { openStore } = require('../db');
const { createApp } = require('../app');

const quietLogger = { log() {}, warn() {}, error() {} };

function tempDir() {
  return fs.mkdtempSync(path.join(os.tmpdir(), 'haven-test-'));
}

async function startServer(env = {}, { dbPath } = {}) {
  const dir = tempDir();
  const config = loadConfig({
    DB_PATH: dbPath || path.join(dir, 'haven.db'),
    LOG_REQUESTS: 'false',
    BCRYPT_ROUNDS: '10',
    ...env,
  });
  const store = openStore(config.dbPath);
  const app = createApp({ config, store, logger: quietLogger });
  const server = await new Promise((resolve) => {
    const s = app.listen(0, '127.0.0.1', () => resolve(s));
  });
  const base = `http://127.0.0.1:${server.address().port}`;

  return {
    base,
    config,
    store,
    dir,
    async close() {
      await new Promise((resolve) => server.close(resolve));
      store.close();
      fs.rmSync(dir, { recursive: true, force: true });
    },
  };
}

/** Create an account directly in the store and return a device token for it. */
function createAccount(store, email = `user-${crypto.randomUUID()}@example.com`) {
  const user = store.createUser(email, '!');
  const { token, id } = store.createToken(user.id, { name: 'test' });
  return { email, userID: user.id, token, tokenID: id };
}

async function request(base, method, urlPath, { token, body, headers = {} } = {}) {
  const init = { method, headers: { ...headers } };
  if (token) init.headers.Authorization = `Bearer ${token}`;
  if (body !== undefined) {
    init.headers['Content-Type'] = init.headers['Content-Type'] || 'application/json';
    init.body = typeof body === 'string' ? body : JSON.stringify(body);
  }
  const res = await fetch(`${base}${urlPath}`, init);
  const textBody = await res.text();
  let json = null;
  try {
    json = JSON.parse(textBody);
  } catch {
    json = null;
  }
  return { status: res.status, headers: res.headers, body: json, text: textBody };
}

/** A note exactly as the Swift app encodes it (JSONEncoder, .iso8601 dates). */
function swiftNote(overrides = {}) {
  return {
    id: crypto.randomUUID().toUpperCase(),
    title: 'Groceries',
    bodyHTML: '<p>Milk</p>',
    bodyPlaintext: 'Milk',
    isPinned: false,
    isDeleted: false,
    createdAt: '2026-11-29T10:15:00Z',
    updatedAt: '2026-11-29T10:16:30Z',
    ...overrides,
  };
}

function swiftTask(noteID, overrides = {}) {
  return {
    id: crypto.randomUUID().toUpperCase(),
    noteID,
    text: 'Buy milk',
    isCompleted: false,
    position: 0,
    createdAt: '2026-11-29T10:15:00Z',
    updatedAt: '2026-11-29T10:15:00Z',
    ...overrides,
  };
}

module.exports = { startServer, createAccount, request, swiftNote, swiftTask, tempDir, quietLogger };
