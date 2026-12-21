# Haven Sync Server

The sync server for [Haven](https://havennotes.app), the private, offline-first notes app for iPhone, iPad and Mac.

Haven keeps your notes on your device. With Haven Pro you can sync them between devices, and the sync goes through a server **you** run: this one. Haven's developers never receive your notes.

It is a small Node.js program that stores notes in a single SQLite file. A Raspberry Pi, a NAS, a home server or the smallest cloud VPS is plenty.

- [What the server can see](#what-the-server-can-see)
- [Requirements](#requirements)
- [Quick start with Docker](#quick-start-with-docker)
- [Install without Docker](#install-without-docker)
- [HTTPS with Caddy](#https-with-caddy)
- [Connect the Haven app](#connect-the-haven-app)
- [Accounts and device tokens](#accounts-and-device-tokens)
- [Configuration](#configuration)
- [Backups](#backups)
- [Upgrading](#upgrading)
- [API](#api)
- [Known issues in the current app](#known-issues-in-the-current-app)
- [Development](#development)

## What the server can see

The server stores what the app sends. If you turn on **Settings › Encryption** in the app, note titles and note text are encrypted on your device (AES-256-GCM, key derived from your password) before they are uploaded, and the server only ever holds ciphertext. Without encryption, the server stores notes in plain text.

Some data is never encrypted: note and folder IDs, timestamps, the pinned and deleted flags, and (in the current app version) the text of tasks. [SECURITY.md](SECURITY.md) has the full threat model.

## Requirements

- **A domain name with HTTPS.** The app only connects to `https://` addresses. The server itself speaks plain HTTP and expects a reverse proxy such as [Caddy](https://caddyserver.com) to handle TLS. Caddy gets certificates automatically.
- **Docker** with Compose, or **Node.js 22.9 or newer**.
- Under 100 MB of RAM, plus disk space for your notes.

If you don't want the server on the public internet, a private network such as [Tailscale](https://tailscale.com) also works: `tailscale serve` gives the machine an HTTPS address that only your own devices can reach.

## Quick start with Docker

```sh
git clone --depth 1 https://github.com/alynius/haven-notes.git
cd haven-notes/sync-server
docker compose up -d
```

The server now listens on `127.0.0.1:3000` and keeps its database in the `haven-data` volume. Check it:

```sh
curl http://127.0.0.1:3000/health
# {"status":"ok","database":"ok",...}
```

Create your account. The command prints the **device token** you will paste into the app:

```sh
docker compose exec haven-sync node cli.js user:add you@example.com
```

Next, [set up HTTPS](#https-with-caddy) and [connect the app](#connect-the-haven-app).

## Install without Docker

```sh
git clone --depth 1 https://github.com/alynius/haven-notes.git
cd haven-notes/sync-server
npm ci --omit=dev
cp .env.example .env        # optional: edit settings
npm start
```

`better-sqlite3` and `bcrypt` ship prebuilt binaries for common systems. On unusual platforms npm compiles them, which needs Python 3, `make` and a C++ compiler.

Create your account:

```sh
npm run cli -- user:add you@example.com
```

To keep the server running after you log out, use your system's service manager. A minimal systemd unit (`/etc/systemd/system/haven-sync.service`):

```ini
[Unit]
Description=Haven sync server
After=network.target

[Service]
User=haven
WorkingDirectory=/opt/haven-sync-server
ExecStart=/usr/bin/node --env-file-if-exists=.env server.js
Restart=on-failure
NoNewPrivileges=true
ProtectSystem=strict
ReadWritePaths=/opt/haven-sync-server/data

[Install]
WantedBy=multi-user.target
```

Then `sudo systemctl enable --now haven-sync`.

## HTTPS with Caddy

Point a DNS name (for example `sync.example.com`) at your server and open ports 80 and 443.

**Caddy installed on the same machine.** Put this in `/etc/caddy/Caddyfile` and reload Caddy:

```caddyfile
sync.example.com {
	reverse_proxy 127.0.0.1:3000
}
```

Without Docker, also set `TRUST_PROXY=loopback` in `.env` so rate limits see real client addresses. (`docker-compose.yml` already sets `TRUST_PROXY=1`.)

**Caddy in Docker Compose.** Uncomment the `caddy` service in `docker-compose.yml` and create a `Caddyfile` next to it:

```caddyfile
sync.example.com {
	reverse_proxy haven-sync:3000
}
```

**Serving under a path** such as `https://example.com/haven` works too; strip the prefix in the proxy and enter the full address in the app:

```caddyfile
example.com {
	handle_path /haven/* {
		reverse_proxy 127.0.0.1:3000
	}
}
```

**nginx** works as well. Raise its upload limit, which is 1 MB by default and too small for a first sync: `client_max_body_size 50m;`, and pass `X-Forwarded-For`.

Test it from another machine:

```sh
curl https://sync.example.com/health
```

## Connect the Haven app

On each device (Haven Pro is required):

1. Open **Settings › Sync Settings** and turn on **Enable Sync**.
2. **Server URL:** `https://sync.example.com`
3. **Auth Token:** the `hvn_...` token from `user:add` or `token:create`.
4. Tap **Save Configuration**, then **Sync Now**.

Use one token per device (`token:create you@example.com --name "iPad"`), so you can revoke a lost device without touching the others. The app syncs every five minutes while sync is on.

## Accounts and device tokens

Run these on the server: prefix them with `npm run cli --` (without Docker) or `docker compose exec haven-sync node cli.js` (with Docker).

| Command | What it does |
|---|---|
| `user:add <email>` | Create an account and print its first device token. Add `--password` to also set a password (only needed for `POST /auth/login`). |
| `user:list` | Accounts with their note and token counts. |
| `user:passwd <email>` | Set or change a password. |
| `user:remove <email> --yes` | Delete an account and all of its synced data. |
| `token:create <email> [--name NAME] [--expires-days N]` | New device token. |
| `token:list` | All tokens with names and last use. Token values are never shown again. |
| `token:revoke <token-id>` | Revoke a token; that device stops syncing. |
| `backup <file>` | Consistent copy of the database. |

The email address is only an account name; the server never sends email.

Tokens don't expire unless you pass `--expires-days`, because the app has no way to renew one. An expired token makes sync fail until you paste a new one. The server stores only a SHA-256 hash of each token, so a token can't be recovered: if you lose one, create another.

Accounts can also be created over HTTP with `POST /auth/register`, but only if you set `ALLOW_REGISTRATION=true`. Leave it off unless you want anyone who can reach the server to be able to create an account.

## Configuration

Set these as environment variables, in `.env` (without Docker) or under `environment:` in `docker-compose.yml`. All are optional.

| Variable | Default | Meaning |
|---|---|---|
| `HOST` | `127.0.0.1` (`0.0.0.0` in Docker) | Address to listen on. |
| `PORT` | `3000` | Port to listen on. |
| `DB_PATH` | `./data/haven.db` (`/data/haven.db` in Docker) | SQLite database file. |
| `TRUST_PROXY` | off (`1` in compose) | Set when a reverse proxy is in front: `loopback`, a number of proxies, or a list of proxy addresses. `true` is refused because it would let clients fake their address. |
| `ALLOW_REGISTRATION` | `false` | Allow `POST /auth/register`. |
| `MAX_PUSH_SIZE` | `50mb` | Largest sync upload. The app uploads all pending changes at once, so a first sync of a large library can be big. |
| `MAX_ITEMS_PER_PUSH` | `50000` | Most notes, tasks or deletions in one upload. |
| `RATE_LIMIT_WINDOW_MINUTES` | `15` | Rate limit window. |
| `AUTH_RATE_LIMIT_MAX` | `10` | Login and registration attempts per client address per window. |
| `SYNC_RATE_LIMIT_MAX` | `300` | Sync requests per client address per window. |
| `BCRYPT_ROUNDS` | `12` | bcrypt cost for passwords (10 to 15). |
| `LOG_REQUESTS` | `true` | One log line per request: method, path, status, time. Bodies, query strings and tokens are never logged. |

The server checks these at startup and refuses to start with a clear message if one is invalid.

## Backups

Everything lives in the database file (`DB_PATH`). While the server runs, SQLite also keeps `-wal` and `-shm` files next to it, so copying `haven.db` alone can give you an incomplete backup. Use the backup command instead. It is safe to run while the server is up:

```sh
# Without Docker
npm run cli -- backup ./backups/haven-$(date +%F).db

# With Docker: write into the volume, then copy it out
docker compose exec haven-sync node cli.js backup /data/backup-$(date +%F).db
docker compose cp haven-sync:/data/backup-$(date +%F).db ./
docker compose exec haven-sync rm /data/backup-$(date +%F).db
```

A nightly cron job (without Docker):

```cron
15 3 * * * cd /opt/haven-sync-server && /usr/bin/node --env-file-if-exists=.env cli.js backup ./backups/haven-$(date +\%F).db
```

Backups hold the same data as the server: plain-text notes unless the app's encryption is on. Store them somewhere private.

**Restore:** stop the server, move the old `haven.db`, `haven.db-wal` and `haven.db-shm` aside, copy the backup to `haven.db`, and start the server again.

## Upgrading

Back up first. Then:

```sh
git pull
docker compose up -d --build      # with Docker
# or, without Docker:
npm ci --omit=dev && sudo systemctl restart haven-sync
```

Database changes are applied automatically when the server starts.

## API

These are the endpoints the Haven app uses. All requests and responses are JSON.

| Method and path | Auth | Purpose |
|---|---|---|
| `GET /health` | none | `{"status":"ok","database":"ok",...}`; 503 if the database is unavailable. |
| `POST /sync/push` | `Authorization: Bearer <token>` | Upload changes: `{"notes":[...],"tasks":[...],"deletedNoteIDs":[...],"deletedTaskIDs":[...]}`. Replies `{"serverTimestamp":"..."}`. |
| `GET /sync/pull?since=<serverTimestamp>` | `Authorization: Bearer <token>` | Changes since the cursor from the previous pull (omit `since` for everything): `{"notes":[...],"tasks":[...],"deletedNoteIDs":[...],"deletedTaskIDs":[...],"serverTimestamp":"..."}`. |
| `POST /auth/login` | none | `{"email","password","deviceName"?}` returns a new device token. For accounts that have a password. |
| `POST /auth/register` | none | Same body; only with `ALLOW_REGISTRATION=true`. |

A note is `{"id","title","bodyHTML","bodyPlaintext","isPinned","isDeleted","folderID"?,"createdAt","updatedAt"}` and a task is `{"id","noteID","text","isCompleted","position","createdAt","updatedAt"}`. Dates are ISO 8601; the server returns them in whole seconds (`2026-11-29T10:15:00Z`), the form the app's decoder reads.

When two devices change the same note, the server keeps the version it received last. The app resolves conflicts on its side when it pulls.

Errors look like `{"error":"..."}` with status 400 (bad input, with a `detail` naming the field), 401 (missing, invalid or revoked token), 403, 404, 413 (upload over `MAX_PUSH_SIZE`) or 429 (rate limited).

## Known issues in the current app

These are bugs in the Haven app, not the server. They will be fixed in an app update.

- **Encryption across devices.** Each device generates its own random salt when you set up encryption, so two devices with the same password end up with different keys and can't read each other's notes. Until the fix ships, sync between devices only works with encryption turned off on all of them.
- **Tasks.** Tasks are uploaded, but tasks pulled from the server are not yet applied on other devices, and task text is not encrypted.

## Development

```sh
npm install
npm test          # node:test, no extra tools
npm run dev       # restarts on file changes
```

| Path | Contents |
|---|---|
| `server.js` | Entry point: reads config, opens the database, starts listening. |
| `app.js` | Express app: middleware, routes, error handling. |
| `config.js` | Environment variables, defaults and validation. |
| `db.js` | SQLite schema, migrations and all queries. |
| `cli.js` | Admin commands. |
| `routes/`, `middleware/`, `lib/` | Endpoints, auth and security middleware, helpers. |
| `test/` | API contract, security, CLI and end-to-end tests. |

Security issues: please report them privately, as described in [SECURITY.md](SECURITY.md).

## License

[MIT](LICENSE)
