'use strict';

const express = require('express');
const { checkPassword } = require('../lib/passwords');
const { normalizeEmail } = require('../lib/validate');
const { authLimiter } = require('../middleware/security');

function deviceName(value, fallback) {
  if (typeof value !== 'string') return fallback;
  const name = value.trim().slice(0, 100);
  return name || fallback;
}

/**
 * /auth/register and /auth/login hand out device tokens over HTTP.
 * They are optional: the CLI (`node cli.js user:add`) is the main way to
 * create accounts, and registration is off unless ALLOW_REGISTRATION=true.
 */
function authRouter({ store, config, passwords }) {
  const router = express.Router();

  router.use(authLimiter(config));
  router.use(express.json({ limit: '16kb' }));

  // POST /auth/register  { email, password, deviceName? } -> { token, userID }
  router.post('/register', async (req, res) => {
    if (!config.allowRegistration) {
      return res.status(403).json({ error: 'Registration is disabled on this server' });
    }

    const { email: rawEmail, password, deviceName: rawName } = req.body || {};
    if (!rawEmail || !password) {
      return res.status(400).json({ error: 'Email and password are required' });
    }
    const email = normalizeEmail(rawEmail);
    if (!email) {
      return res.status(400).json({ error: 'Invalid email format' });
    }
    const passwordProblem = checkPassword(password);
    if (passwordProblem) {
      return res.status(400).json({ error: passwordProblem });
    }

    if (store.getUserByEmail(email)) {
      return res.status(409).json({ error: 'Email already registered' });
    }

    const passwordHash = await passwords.hash(password);
    let user;
    try {
      user = store.createUser(email, passwordHash);
    } catch (err) {
      if (err && err.code === 'SQLITE_CONSTRAINT_UNIQUE') {
        return res.status(409).json({ error: 'Email already registered' });
      }
      throw err;
    }

    const { token } = store.createToken(user.id, { name: deviceName(rawName, 'registered over HTTP') });
    res.status(201).json({ token, userID: user.id });
  });

  // POST /auth/login  { email, password, deviceName? } -> { token, userID }
  // Each login creates a new device token; revoke old ones with the CLI.
  router.post('/login', async (req, res) => {
    const { email: rawEmail, password, deviceName: rawName } = req.body || {};
    if (!rawEmail || !password) {
      return res.status(400).json({ error: 'Email and password are required' });
    }

    const email = normalizeEmail(rawEmail);
    const user = email ? store.getUserByEmail(email) : null;
    const usableHash = user && user.password_hash.startsWith('$2') ? user.password_hash : null;
    const valid = typeof password === 'string' && (await passwords.verify(password, usableHash));

    if (!user || !valid) {
      return res.status(401).json({ error: 'Invalid credentials' });
    }

    if (passwords.needsRehash(user.password_hash)) {
      store.setPassword(user.id, await passwords.hash(password));
    }

    const { token } = store.createToken(user.id, { name: deviceName(rawName, 'login over HTTP') });
    res.json({ token, userID: user.id });
  });

  return router;
}

module.exports = { authRouter };
