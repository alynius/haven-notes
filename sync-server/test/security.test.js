'use strict';

// Tests for the security fixes made before the open-source release.

const { describe, it, before, after } = require('node:test');
const assert = require('node:assert/strict');
const crypto = require('node:crypto');
const { startServer, createAccount, request, swiftNote } = require('./helpers');
const { loadConfig } = require('../config');
const { hashToken } = require('../lib/tokens');

describe('Registration', () => {
  let srv;
  before(async () => {
    srv = await startServer(); // defaults: registration off
  });
  after(() => srv.close());

  it('is off by default, so strangers cannot create accounts', async () => {
    const res = await request(srv.base, 'POST', '/auth/register', {
      body: { email: 'stranger@example.com', password: 'password123' },
    });
    assert.equal(res.status, 403);
    assert.equal(srv.store.getUserByEmail('stranger@example.com'), null);
  });
});

describe('Login', () => {
  let srv;
  before(async () => {
    srv = await startServer({ ALLOW_REGISTRATION: 'true', AUTH_RATE_LIMIT_MAX: '1000' });
  });
  after(() => srv.close());

  it('gives the same answer for an unknown email and a wrong password', async () => {
    await request(srv.base, 'POST', '/auth/register', { body: { email: 'real@example.com', password: 'password123' } });
    const unknown = await request(srv.base, 'POST', '/auth/login', { body: { email: 'ghost@example.com', password: 'password123' } });
    const wrong = await request(srv.base, 'POST', '/auth/login', { body: { email: 'real@example.com', password: 'nope-nope-nope' } });
    assert.equal(unknown.status, 401);
    assert.equal(wrong.status, 401);
    assert.deepEqual(unknown.body, wrong.body);
  });

  it('cannot log in to an account created without a password', async () => {
    const { email } = createAccount(srv.store);
    const res = await request(srv.base, 'POST', '/auth/login', { body: { email, password: '!' } });
    assert.equal(res.status, 401);
  });

  it('rejects non-string credentials with 4xx instead of crashing', async () => {
    for (const body of [{ email: 42, password: 'password123' }, { email: 'a@b.c', password: { $gt: '' } }, ['x']]) {
      const res = await request(srv.base, 'POST', '/auth/login', { body });
      assert.ok(res.status >= 400 && res.status < 500, `got ${res.status} for ${JSON.stringify(body)}`);
    }
  });

  it('rejects passwords longer than bcrypt can check (72 bytes)', async () => {
    const res = await request(srv.base, 'POST', '/auth/register', {
      body: { email: 'long@example.com', password: 'x'.repeat(73) },
    });
    assert.equal(res.status, 400);
  });

  it('hashes passwords with bcrypt', async () => {
    await request(srv.base, 'POST', '/auth/register', { body: { email: 'hash@example.com', password: 'password123' } });
    const row = srv.store.getUserByEmail('hash@example.com');
    assert.match(row.password_hash, /^\$2[aby]\$1\d\$/);
  });
});

describe('Rate limiting', () => {
  it('blocks repeated login attempts from one address', async () => {
    const srv = await startServer({ AUTH_RATE_LIMIT_MAX: '3' });
    try {
      const statuses = [];
      for (let i = 0; i < 5; i++) {
        const res = await request(srv.base, 'POST', '/auth/login', { body: { email: 'a@example.com', password: 'wrong-password' } });
        statuses.push(res.status);
      }
      assert.deepEqual(statuses, [401, 401, 401, 429, 429]);
    } finally {
      await srv.close();
    }
  });

  it('cannot be dodged with a fake X-Forwarded-For header when TRUST_PROXY is off', async () => {
    const srv = await startServer({ AUTH_RATE_LIMIT_MAX: '2' });
    try {
      const statuses = [];
      for (let i = 0; i < 4; i++) {
        const res = await request(srv.base, 'POST', '/auth/login', {
          body: { email: 'a@example.com', password: 'wrong-password' },
          headers: { 'X-Forwarded-For': `203.0.113.${i}` },
        });
        statuses.push(res.status);
      }
      assert.deepEqual(statuses, [401, 401, 429, 429]);
    } finally {
      await srv.close();
    }
  });

  it('limits sync requests', async () => {
    const srv = await startServer({ SYNC_RATE_LIMIT_MAX: '2' });
    try {
      const { token } = createAccount(srv.store);
      const statuses = [];
      for (let i = 0; i < 3; i++) statuses.push((await request(srv.base, 'GET', '/sync/pull', { token })).status);
      assert.deepEqual(statuses, [200, 200, 429]);
    } finally {
      await srv.close();
    }
  });
});

describe('Device tokens', () => {
  let srv;
  before(async () => {
    srv = await startServer();
  });
  after(() => srv.close());

  it('are stored only as hashes', () => {
    const { token, tokenID } = createAccount(srv.store);
    const row = srv.store.db.prepare('SELECT * FROM tokens WHERE id = ?').get(tokenID);
    assert.equal(row.token_hash, hashToken(token));
    assert.ok(!JSON.stringify(row).includes(token));
  });

  it('stop working once revoked', async () => {
    const { token, tokenID } = createAccount(srv.store);
    assert.equal((await request(srv.base, 'GET', '/sync/pull', { token })).status, 200);
    srv.store.revokeToken(tokenID);
    assert.equal((await request(srv.base, 'GET', '/sync/pull', { token })).status, 401);
  });

  it('stop working once expired', async () => {
    const { userID } = createAccount(srv.store);
    const { token } = srv.store.createToken(userID, { expiresAt: new Date(Date.now() - 1000).toISOString() });
    assert.equal((await request(srv.base, 'GET', '/sync/pull', { token })).status, 401);
  });

  it('reject JWTs signed with the old development secret', async () => {
    // header.payload.signature from the first private release's insecure default secret
    const header = Buffer.from('{"alg":"HS256","typ":"JWT"}').toString('base64url');
    const payload = Buffer.from('{"userID":"x","email":"x@example.com"}').toString('base64url');
    const sig = crypto.createHmac('sha256', 'dev-secret-change-me-in-production').update(`${header}.${payload}`).digest('base64url');
    const res = await request(srv.base, 'GET', '/sync/pull', { token: `${header}.${payload}.${sig}` });
    assert.equal(res.status, 401);
  });

  it('reject malformed Authorization headers', async () => {
    for (const value of ['Bearer', 'Basic abc', 'Bearer  two spaces', `bearer ${'a'.repeat(10)}`]) {
      const res = await request(srv.base, 'GET', '/sync/pull', { headers: { Authorization: value } });
      assert.equal(res.status, 401, value);
    }
  });
});

describe('Input validation and size limits', () => {
  let srv;
  let token;
  before(async () => {
    srv = await startServer({ MAX_PUSH_SIZE: '64kb', MAX_ITEMS_PER_PUSH: '5' });
    ({ token } = createAccount(srv.store));
  });
  after(() => srv.close());

  it('does not read upload bodies from clients without a valid token', async () => {
    const res = await request(srv.base, 'POST', '/sync/push', { body: { notes: [], padding: 'x'.repeat(200_000) } });
    assert.equal(res.status, 401);
  });

  it('answers 413 with a JSON error for pushes over MAX_PUSH_SIZE', async () => {
    const res = await request(srv.base, 'POST', '/sync/push', {
      token,
      body: { notes: [swiftNote({ bodyHTML: 'x'.repeat(100_000) })] },
    });
    assert.equal(res.status, 413);
    assert.deepEqual(res.body, { error: 'Request body too large' });
  });

  it('answers 400, not 500, for malformed JSON and does not echo it back', async () => {
    const res = await request(srv.base, 'POST', '/sync/push', { token, body: '{"notes": [ secret-text' });
    assert.equal(res.status, 400);
    assert.deepEqual(res.body, { error: 'Malformed JSON' });
    assert.ok(!res.text.includes('secret-text'));
  });

  it('rejects auth bodies over 16kb', async () => {
    const res = await request(srv.base, 'POST', '/auth/login', { body: { email: 'a@b.c', password: 'x'.repeat(20_000) } });
    assert.equal(res.status, 413);
  });

  const badPayloads = [
    ['a body that is not an object', []],
    ['notes that is not an array', { notes: 'nope' }],
    ['a note without an id', { notes: [{ ...swiftNote(), id: undefined }] }],
    ['an id that is too long', { notes: [swiftNote({ id: 'x'.repeat(129) })] }],
    ['a title that is an object', { notes: [swiftNote({ title: { $set: 1 } })] }],
    ['isPinned that is a string', { notes: [swiftNote({ isPinned: 'yes' })] }],
    ['a missing createdAt', { notes: [{ ...swiftNote(), createdAt: undefined }] }],
    ['a createdAt that is not a date', { notes: [swiftNote({ createdAt: 'yesterday' })] }],
    ['a task with a fractional position', { tasks: [{ id: 't', noteID: 'n', position: 1.5, createdAt: '2026-01-01T00:00:00Z', updatedAt: '2026-01-01T00:00:00Z' }] }],
    ['deletedNoteIDs with a number', { deletedNoteIDs: [42] }],
    ['more items than MAX_ITEMS_PER_PUSH', { deletedNoteIDs: ['1', '2', '3', '4', '5', '6'] }],
  ];
  for (const [label, body] of badPayloads) {
    it(`rejects ${label} with 400`, async () => {
      const res = await request(srv.base, 'POST', '/sync/push', { token, body });
      assert.equal(res.status, 400);
      assert.equal(res.body.error, 'Invalid sync payload');
    });
  }

  it('stores nothing from a push that has one bad item', async () => {
    const { token: fresh } = createAccount(srv.store);
    await request(srv.base, 'POST', '/sync/push', { token: fresh, body: { notes: [swiftNote(), swiftNote({ createdAt: 'bad' })] } });
    const res = await request(srv.base, 'GET', '/sync/pull', { token: fresh });
    assert.equal(res.body.notes.length, 0);
  });

  for (const query of ['?since=yesterday', '?since=a&since=b', "?since=1970-01-01T00:00:00Z'%20OR%201=1--"]) {
    it(`rejects pull${query} with 400`, async () => {
      const res = await request(srv.base, 'GET', `/sync/pull${query}`, { token });
      assert.equal(res.status, 400);
    });
  }

  it('treats SQL in IDs as plain text and keeps accounts apart', async () => {
    const a = createAccount(srv.store);
    const b = createAccount(srv.store);
    const evil = "x' OR '1'='1";
    await request(srv.base, 'POST', '/sync/push', { token: a.token, body: { notes: [swiftNote({ id: evil })] } });
    await request(srv.base, 'POST', '/sync/push', { token: b.token, body: { deletedNoteIDs: [evil] } });
    const pullA = await request(srv.base, 'GET', '/sync/pull', { token: a.token });
    assert.deepEqual(pullA.body.notes.map((n) => n.id), [evil]);
    assert.deepEqual(pullA.body.deletedNoteIDs, []);
  });

  it('does not let one account overwrite another account\'s note with the same id', async () => {
    const a = createAccount(srv.store);
    const b = createAccount(srv.store);
    const note = swiftNote({ title: 'A owns this' });
    await request(srv.base, 'POST', '/sync/push', { token: a.token, body: { notes: [note] } });
    await request(srv.base, 'POST', '/sync/push', { token: b.token, body: { notes: [{ ...note, title: 'B was here' }] } });
    const pullA = await request(srv.base, 'GET', '/sync/pull', { token: a.token });
    assert.equal(pullA.body.notes[0].title, 'A owns this');
  });
});

describe('HTTP headers', () => {
  let srv;
  before(async () => {
    srv = await startServer();
  });
  after(() => srv.close());

  it('sends security headers and hides the framework', async () => {
    const res = await request(srv.base, 'GET', '/health');
    assert.equal(res.headers.get('x-powered-by'), null);
    assert.equal(res.headers.get('x-content-type-options'), 'nosniff');
    assert.equal(res.headers.get('cache-control'), 'no-store');
    assert.match(res.headers.get('content-security-policy'), /default-src 'none'/);
  });

  it('sends no CORS headers, so other websites cannot read the API from a browser', async () => {
    const { token } = createAccount(srv.store);
    const res = await request(srv.base, 'GET', '/sync/pull', { token, headers: { Origin: 'https://evil.example' } });
    assert.equal(res.headers.get('access-control-allow-origin'), null);
    const preflight = await request(srv.base, 'OPTIONS', '/sync/push', {
      headers: { Origin: 'https://evil.example', 'Access-Control-Request-Method': 'POST' },
    });
    assert.equal(preflight.headers.get('access-control-allow-origin'), null);
  });

  it('answers unknown paths with a plain 404', async () => {
    const res = await request(srv.base, 'GET', '/.env');
    assert.equal(res.status, 404);
    assert.deepEqual(res.body, { error: 'Not found' });
  });

  it('reports database health', async () => {
    const res = await request(srv.base, 'GET', '/health');
    assert.equal(res.status, 200);
    assert.equal(res.body.database, 'ok');
  });
});

describe('Configuration', () => {
  it('refuses TRUST_PROXY=true, which would let clients fake their address', () => {
    assert.throws(() => loadConfig({ TRUST_PROXY: 'true' }), /TRUST_PROXY/);
  });

  it('refuses invalid numbers and sizes', () => {
    assert.throws(() => loadConfig({ PORT: 'eighty' }), /PORT/);
    assert.throws(() => loadConfig({ MAX_PUSH_SIZE: 'huge' }), /MAX_PUSH_SIZE/);
    assert.throws(() => loadConfig({ BCRYPT_ROUNDS: '4' }), /BCRYPT_ROUNDS/);
  });

  it('has safe defaults', () => {
    const config = loadConfig({});
    assert.equal(config.host, '127.0.0.1');
    assert.equal(config.allowRegistration, false);
    assert.equal(config.trustProxy, false);
    assert.equal(config.bcryptRounds, 12);
  });
});
