#!/usr/bin/env node
'use strict';

/**
 * Admin commands for a Haven sync server. Run on the machine (or in the
 * container) that holds the database:
 *
 *   npm run cli -- user:add you@example.com
 *   docker compose exec haven-sync node cli.js user:add you@example.com
 */

const fs = require('node:fs');
const path = require('node:path');
const { parseArgs } = require('node:util');
const { loadConfig } = require('./config');
const { openStore } = require('./db');
const { checkPassword, createPasswordHasher } = require('./lib/passwords');
const { normalizeEmail } = require('./lib/validate');

const HELP = `Haven sync server admin

Usage: node cli.js <command> [options]

Accounts
  user:add <email> [--password] [--name DEVICE]
                              Create an account and print its first device token.
                              --password also sets a password, which is only
                              needed for POST /auth/login.
  user:list                   List accounts with note and token counts.
  user:passwd <email>         Set or change an account's password.
  user:remove <email> --yes   Delete an account and all of its synced data.

Device tokens (what the Haven app's "Auth Token" field needs)
  token:create <email> [--name DEVICE] [--expires-days N]
                              Print a new token for an account.
  token:list                  List tokens (never the token values).
  token:revoke <token-id>     Revoke a token; that device stops syncing.

Maintenance
  backup <file>               Write a consistent copy of the database.

The database is DB_PATH (default ./data/haven.db).`;

class CLIError extends Error {}

function requireEmail(value) {
  const email = normalizeEmail(value || '');
  if (!email) throw new CLIError('Give an email address, e.g. you@example.com');
  return email;
}

function requireUser(store, email) {
  const user = store.getUserByEmail(email);
  if (!user) throw new CLIError(`No account for ${email}. Create it with: user:add ${email}`);
  return user;
}

function promptHidden(question) {
  return new Promise((resolve, reject) => {
    const { stdin, stdout } = process;
    stdout.write(question);
    stdin.setRawMode(true);
    stdin.resume();
    stdin.setEncoding('utf8');
    let value = '';
    function done(err) {
      stdin.removeListener('data', onData);
      stdin.setRawMode(false);
      stdin.pause();
      stdout.write('\n');
      if (err) reject(err);
      else resolve(value);
    }
    function onData(chunk) {
      for (const ch of chunk) {
        if (ch === '\r' || ch === '\n') return done();
        if (ch === '\u0003') return done(new CLIError('Cancelled'));
        if (ch === '\u007f' || ch === '\b') value = value.slice(0, -1);
        else value += ch;
      }
    }
    stdin.on('data', onData);
  });
}

/** Ask for a new password twice on a terminal, or read one line from stdin. */
async function readNewPassword() {
  let password;
  if (process.stdin.isTTY) {
    password = await promptHidden('New password: ');
    const again = await promptHidden('Repeat password: ');
    if (password !== again) throw new CLIError('Passwords do not match');
  } else {
    password = fs.readFileSync(0, 'utf8').split(/\r?\n/)[0];
  }
  const problem = checkPassword(password);
  if (problem) throw new CLIError(problem);
  return password;
}

function printToken(email, { id, token }) {
  console.log(`Device token for ${email} (token id ${id}):\n`);
  console.log(`  ${token}\n`);
  console.log('Paste it into Haven: Settings > Sync > Auth Token. It is shown only this once.');
}

function table(rows, columns) {
  if (rows.length === 0) return '(none)';
  const widths = columns.map(([key, title]) => Math.max(title.length, ...rows.map((r) => String(r[key] ?? '-').length)));
  const line = (cells) => cells.map((c, i) => String(c).padEnd(widths[i])).join('  ').trimEnd();
  return [line(columns.map(([, title]) => title)), ...rows.map((r) => line(columns.map(([key]) => r[key] ?? '-')))].join('\n');
}

async function run(argv) {
  const { values, positionals } = parseArgs({
    args: argv,
    allowPositionals: true,
    options: {
      password: { type: 'boolean', default: false },
      name: { type: 'string' },
      'expires-days': { type: 'string' },
      yes: { type: 'boolean', default: false },
      help: { type: 'boolean', short: 'h', default: false },
    },
  });

  const [command, arg] = positionals;
  if (!command || values.help || command === 'help') {
    console.log(HELP);
    return;
  }

  const config = loadConfig();
  const store = openStore(config.dbPath);
  const passwords = createPasswordHasher(config.bcryptRounds);

  try {
    switch (command) {
      case 'user:add': {
        const email = requireEmail(arg);
        if (store.getUserByEmail(email)) throw new CLIError(`An account for ${email} already exists`);
        // Accounts without a password can only sync with device tokens.
        const hash = values.password ? await passwords.hash(await readNewPassword()) : '!';
        const user = store.createUser(email, hash);
        console.log(`Created account ${email}.`);
        printToken(email, store.createToken(user.id, { name: values.name || 'first device' }));
        break;
      }

      case 'user:list':
        console.log(table(store.listUsers(), [['email', 'EMAIL'], ['created_at', 'CREATED'], ['notes', 'NOTES'], ['tokens', 'TOKENS']]));
        break;

      case 'user:passwd': {
        const email = requireEmail(arg);
        const user = requireUser(store, email);
        store.setPassword(user.id, await passwords.hash(await readNewPassword()));
        console.log(`Password updated for ${email}.`);
        break;
      }

      case 'user:remove': {
        const email = requireEmail(arg);
        const user = requireUser(store, email);
        if (!values.yes) throw new CLIError(`This deletes ${email} and all of its notes. Run again with --yes to confirm.`);
        store.deleteUser(user.id);
        console.log(`Deleted ${email} and all of its synced data.`);
        break;
      }

      case 'token:create': {
        const email = requireEmail(arg);
        const user = requireUser(store, email);
        let expiresAt = null;
        if (values['expires-days'] !== undefined) {
          const days = Number(values['expires-days']);
          if (!Number.isInteger(days) || days < 1 || days > 3650) throw new CLIError('--expires-days must be a whole number from 1 to 3650');
          expiresAt = new Date(Date.now() + days * 86400000).toISOString();
        }
        printToken(email, store.createToken(user.id, { name: values.name || 'device', expiresAt }));
        break;
      }

      case 'token:list':
        console.log(table(store.listTokens(), [
          ['id', 'TOKEN ID'], ['email', 'EMAIL'], ['name', 'NAME'],
          ['created_at', 'CREATED'], ['last_used_at', 'LAST USED'], ['expires_at', 'EXPIRES'],
        ]));
        break;

      case 'token:revoke': {
        if (!arg) throw new CLIError('Give the token id from token:list');
        if (!store.revokeToken(arg)) throw new CLIError(`No token with id ${arg}`);
        console.log(`Revoked token ${arg}.`);
        break;
      }

      case 'backup': {
        if (!arg) throw new CLIError('Give a file to write the backup to, e.g. backup ./haven-backup.db');
        const destination = path.resolve(arg);
        if (fs.existsSync(destination)) throw new CLIError(`${destination} already exists; choose a new file name`);
        fs.mkdirSync(path.dirname(destination), { recursive: true, mode: 0o700 });
        await store.backup(destination);
        try {
          fs.chmodSync(destination, 0o600);
        } catch {
          // best effort
        }
        console.log(`Backup written to ${destination}`);
        break;
      }

      default:
        throw new CLIError(`Unknown command "${command}". Run "node cli.js help".`);
    }
  } finally {
    store.close();
  }
}

run(process.argv.slice(2)).catch((err) => {
  if (err instanceof CLIError || err.code === 'HAVEN_BAD_CONFIG' || err.code === 'ERR_PARSE_ARGS_UNKNOWN_OPTION') {
    console.error(err.message);
  } else {
    console.error(err);
  }
  process.exit(1);
});
