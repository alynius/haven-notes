# Security

## Reporting a vulnerability

Please report security problems privately, not in a public issue.

- **Preferred:** on GitHub, open the **Security** tab of this repository and choose **Report a vulnerability**.
- **Or email** privacy@havennotes.app with "Security" in the subject.

Include what you found, how to reproduce it, and the version or commit you tested. We aim to reply within 7 days and to ship a fix for serious issues within 30 days. We will credit you in the release notes unless you prefer not to be named.

Only the latest release gets security fixes. Upgrade instructions are in the [README](README.md#upgrading).

## Threat model

The server is run by the person who uses it (or someone they trust, like a family member). It may face the public internet. It is designed so that a stranger who can reach it cannot read, change or add data, and so that the operator only learns what the app does not encrypt.

### What the server can and can't see

| Data | Encryption on in the app (Settings › Encryption) | Encryption off |
|---|---|---|
| Note title, note body (HTML and plain text) | Ciphertext only (AES-256-GCM, encrypted on the device) | Plain text |
| Task text, completed state, position | Plain text (the current app does not encrypt tasks) | Plain text |
| Note, task and folder IDs; created and updated times; pinned and deleted flags | Visible | Visible |
| Size of each note, number of notes, when each device syncs | Visible | Visible |
| Account email, bcrypt password hash, SHA-256 hashes of device tokens | Stored | Stored |
| Client IP addresses | Held in memory for rate limiting; not logged or stored | Same |

With encryption on, the key is derived on the device from the user's encryption password (PBKDF2-SHA256, 600,000 iterations) and kept in the device's Keychain. The server never receives the password or the key.

Anyone who controls the server, or gets a copy of the database or a backup, can read everything in the "Visible" and "Plain text" cells above.

### What a malicious or compromised server could do

Encryption protects the content of notes, not the sync protocol. A server under someone else's control could:

- delete notes on every device by sending deletions, or withhold, roll back or replay old versions of notes;
- change unencrypted fields: tasks, pinned and deleted flags, folders, timestamps;
- learn usage patterns from metadata (how many notes, how big, when they change).

It could not read encrypted titles and bodies or forge new ones: AES-GCM rejects modified ciphertext. It could still copy an encrypted field from one note into another, because the app does not bind ciphertext to the note it belongs to. Keep your own backups and run the server on a machine you trust.

### Device tokens

A device token gives full read and write access to one account's synced data, so treat it like a password. Tokens:

- are 256 random bits (`hvn_` plus 43 characters), so they can't be guessed;
- are stored only as SHA-256 hashes, so a copy of the database does not contain working tokens;
- don't expire unless created with `--expires-days`, because the app can't renew them;
- are revoked with `token:revoke`. Revoke the token of a lost or sold device.

### Out of scope

- A compromised phone or computer running the app.
- The security of the host operating system, Docker, the reverse proxy and its TLS setup.
- Denial of service by an authenticated user of the same server (each account can upload up to `MAX_PUSH_SIZE` per request).

## How the server protects itself

- **Authentication:** every `/sync` request needs a valid device token in `Authorization: Bearer`. Invalid, revoked and expired tokens get the same 401.
- **Accounts:** created with the CLI by default. `POST /auth/register` is off unless `ALLOW_REGISTRATION=true`.
- **Passwords** (optional, only for `POST /auth/login`): bcrypt with cost 12, upgraded on login if the cost was lower; 8 to 72 bytes, because bcrypt ignores anything past 72 bytes. Unknown accounts still run a bcrypt comparison, so response time doesn't reveal which emails exist.
- **Rate limits** per client address: 10 login or registration attempts and 300 sync requests per 15 minutes by default. Behind a reverse proxy, `TRUST_PROXY` makes the limits use the real client address; `TRUST_PROXY=true` is refused because it would let clients choose their own address.
- **Input:** every field of an upload is type-checked and size-limited; one bad item rejects the whole upload, which is applied in a single transaction. The token is checked before an upload body is read. Login and registration bodies are capped at 16 KB, sync uploads at `MAX_PUSH_SIZE` (50 MB).
- **SQL:** all queries are prepared statements with bound parameters. Every query is scoped to the authenticated account, and rows are keyed by (ID, account), so one account can't read or overwrite another's notes even with the same IDs.
- **Errors:** clients get short fixed messages. Stack traces, request bodies, query strings and tokens are never sent back or logged.
- **HTTP:** no CORS headers (browsers on other sites can't call the API), `X-Content-Type-Options: nosniff`, a restrictive `Content-Security-Policy`, `Cache-Control: no-store`, and no `X-Powered-By`.
- **Transport:** the server speaks plain HTTP and binds to 127.0.0.1 by default. HTTPS is the reverse proxy's job; the app refuses non-HTTPS server addresses.
- **Files:** a new database is created readable only by the server's user (mode 600), and the Docker image runs as a non-root user.

## Checklist for operators

- Run behind HTTPS (Caddy, nginx with certbot, or Tailscale), and don't publish port 3000 to the internet.
- Leave `ALLOW_REGISTRATION` off. Create accounts with `user:add`.
- Set `TRUST_PROXY` to match your proxy setup (`loopback` or `1`), never higher than the number of proxies you actually have.
- Use one token per device and revoke unused ones (`token:list`, `token:revoke`).
- Turn on encryption in the app if anyone else can access the server or its backups.
- Back up the database and keep backups private: they contain notes.
- Keep Node.js, Docker images and this server up to date.
