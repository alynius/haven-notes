'use strict';

const path = require('node:path');

/**
 * Read the server configuration from environment variables.
 * Every value has a safe default, so the server runs with no .env file at all.
 * Invalid values stop the server at startup instead of failing later.
 */
function loadConfig(env = process.env) {
  const errors = [];

  function int(name, fallback, { min, max }) {
    const raw = env[name];
    if (raw === undefined || raw === '') return fallback;
    const value = Number(raw);
    if (!Number.isInteger(value) || value < min || value > max) {
      errors.push(`${name} must be a whole number between ${min} and ${max} (got "${raw}")`);
      return fallback;
    }
    return value;
  }

  function bool(name, fallback) {
    const raw = env[name];
    if (raw === undefined || raw === '') return fallback;
    const value = String(raw).trim().toLowerCase();
    if (['1', 'true', 'yes', 'on'].includes(value)) return true;
    if (['0', 'false', 'no', 'off'].includes(value)) return false;
    errors.push(`${name} must be true or false (got "${raw}")`);
    return fallback;
  }

  function size(name, fallback) {
    const raw = env[name];
    if (raw === undefined || raw === '') return fallback;
    if (!/^\d+(b|kb|mb)$/i.test(String(raw).trim())) {
      errors.push(`${name} must look like 512kb or 50mb (got "${raw}")`);
      return fallback;
    }
    return String(raw).trim().toLowerCase();
  }

  // Express "trust proxy" setting. Off by default: only turn it on when a
  // reverse proxy (Caddy, nginx) sits in front, otherwise clients could fake
  // their IP address with an X-Forwarded-For header and dodge rate limits.
  function trustProxy(raw) {
    if (raw === undefined || raw === '') return false;
    const value = String(raw).trim();
    if (/^(false|0|no|off)$/i.test(value)) return false;
    if (/^\d+$/.test(value)) return Number(value);
    if (/^true$/i.test(value)) {
      errors.push('TRUST_PROXY=true trusts any client-supplied address; use the number of proxies (e.g. 1) or "loopback" instead');
      return false;
    }
    return value; // e.g. "loopback", "uniquelocal" or a comma-separated list of addresses
  }

  const config = {
    host: env.HOST || '127.0.0.1',
    port: int('PORT', 3000, { min: 0, max: 65535 }),
    dbPath: path.resolve(env.DB_PATH || path.join(__dirname, 'data', 'haven.db')),
    trustProxy: trustProxy(env.TRUST_PROXY),
    allowRegistration: bool('ALLOW_REGISTRATION', false),
    maxPushSize: size('MAX_PUSH_SIZE', '50mb'),
    maxItemsPerPush: int('MAX_ITEMS_PER_PUSH', 50000, { min: 1, max: 1000000 }),
    authRateLimitMax: int('AUTH_RATE_LIMIT_MAX', 10, { min: 1, max: 100000 }),
    syncRateLimitMax: int('SYNC_RATE_LIMIT_MAX', 300, { min: 1, max: 1000000 }),
    rateLimitWindowMinutes: int('RATE_LIMIT_WINDOW_MINUTES', 15, { min: 1, max: 1440 }),
    bcryptRounds: int('BCRYPT_ROUNDS', 12, { min: 10, max: 15 }),
    logRequests: bool('LOG_REQUESTS', true),
  };

  if (errors.length > 0) {
    const err = new Error(`Invalid configuration:\n  - ${errors.join('\n  - ')}`);
    err.code = 'HAVEN_BAD_CONFIG';
    throw err;
  }

  return Object.freeze(config);
}

module.exports = { loadConfig };
