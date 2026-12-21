'use strict';

// The admin CLI is how self-hosters create the account and token the app needs.

const { describe, it, before, after } = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const { spawnSync } = require('node:child_process');
const { startServer, request, tempDir } = require('./helpers');
const { openStore } = require('../db');

const CLI = path.join(__dirname, '..', 'cli.js');
const TOKEN = /hvn_[A-Za-z0-9_-]{43}/;

let srv;
let dbPath;

function cli(args, { input } = {}) {
  const result = spawnSync(process.execPath, [CLI, ...args], {
    env: { PATH: process.env.PATH, DB_PATH: dbPath, BCRYPT_ROUNDS: '10' },
    input: input ?? '',
    encoding: 'utf8',
  });
  return { code: result.status, out: result.stdout, err: result.stderr };
}

before(async () => {
  dbPath = path.join(tempDir(), 'cli.db');
  srv = await startServer({}, { dbPath });
});
after(async () => {
  await srv.close();
  fs.rmSync(path.dirname(dbPath), { recursive: true, force: true });
});

describe('CLI', () => {
  it('user:add creates an account and prints a token the app can use', async () => {
    const { code, out } = cli(['user:add', 'Me@Example.com']);
    assert.equal(code, 0);
    const token = out.match(TOKEN)[0];
    const res = await request(srv.base, 'GET', '/sync/pull', { token });
    assert.equal(res.status, 200);
  });

  it('user:add refuses an existing account', () => {
    const { code, err } = cli(['user:add', 'me@example.com']);
    assert.equal(code, 1);
    assert.match(err, /already exists/);
  });

  it('user:add --password reads a password from stdin and enables /auth/login', async () => {
    const { code } = cli(['user:add', 'pw@example.com', '--password'], { input: 'correct horse battery\n' });
    assert.equal(code, 0);
    const res = await request(srv.base, 'POST', '/auth/login', {
      body: { email: 'pw@example.com', password: 'correct horse battery' },
    });
    assert.equal(res.status, 200);
    assert.match(res.body.token, TOKEN);
  });

  it('user:add --password rejects a short password', () => {
    const { code, err } = cli(['user:add', 'short@example.com', '--password'], { input: 'short\n' });
    assert.equal(code, 1);
    assert.match(err, /at least 8/);
  });

  it('token:create, token:list and token:revoke manage device tokens', async () => {
    const created = cli(['token:create', 'me@example.com', '--name', 'iPad']);
    assert.equal(created.code, 0);
    const token = created.out.match(TOKEN)[0];
    const tokenID = created.out.match(/token id ([0-9a-f-]{36})/)[1];

    const listed = cli(['token:list']);
    assert.match(listed.out, /iPad/);
    assert.ok(!listed.out.includes(token), 'token:list must not print token values');

    assert.equal(cli(['token:revoke', tokenID]).code, 0);
    const res = await request(srv.base, 'GET', '/sync/pull', { token });
    assert.equal(res.status, 401);
  });

  it('token:create --expires-days sets an expiry', () => {
    const { code } = cli(['token:create', 'me@example.com', '--expires-days', '30']);
    assert.equal(code, 0);
    assert.match(cli(['token:list']).out, /20\d\d-\d\d-\d\dT/);
  });

  it('user:remove needs --yes and then deletes the account and its notes', async () => {
    const { out } = cli(['user:add', 'gone@example.com']);
    const token = out.match(TOKEN)[0];
    await request(srv.base, 'POST', '/sync/push', {
      token,
      body: { notes: [{ id: 'n1', title: 't', createdAt: '2026-01-01T00:00:00Z', updatedAt: '2026-01-01T00:00:00Z' }] },
    });

    const refused = cli(['user:remove', 'gone@example.com']);
    assert.equal(refused.code, 1);
    assert.match(refused.err, /--yes/);

    assert.equal(cli(['user:remove', 'gone@example.com', '--yes']).code, 0);
    assert.equal(srv.store.getUserByEmail('gone@example.com'), null);
    assert.equal(srv.store.db.prepare(`SELECT COUNT(*) AS n FROM notes WHERE id = 'n1'`).get().n, 0);
    assert.equal((await request(srv.base, 'GET', '/sync/pull', { token })).status, 401);
  });

  it('backup writes a database copy that opens and holds the accounts', () => {
    const dest = path.join(path.dirname(dbPath), 'backups', 'nightly', 'backup.db');
    const { code } = cli(['backup', dest]);
    assert.equal(code, 0);
    const copy = openStore(dest);
    try {
      assert.ok(copy.getUserByEmail('me@example.com'));
    } finally {
      copy.close();
    }
    assert.equal(cli(['backup', dest]).code, 1, 'must not overwrite an existing file');
  });

  it('prints help and rejects unknown commands', () => {
    assert.match(cli(['help']).out, /user:add/);
    assert.equal(cli(['nope']).code, 1);
  });
});
