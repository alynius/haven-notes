'use strict';

const bcrypt = require('bcrypt');

const MIN_PASSWORD_LENGTH = 8;
// bcrypt only looks at the first 72 bytes of a password and silently ignores
// the rest, so longer passwords are rejected instead of being cut short.
const MAX_PASSWORD_BYTES = 72;

function checkPassword(password) {
  if (typeof password !== 'string') return 'Password must be a string';
  if (password.length < MIN_PASSWORD_LENGTH) {
    return `Password must be at least ${MIN_PASSWORD_LENGTH} characters`;
  }
  if (Buffer.byteLength(password, 'utf8') > MAX_PASSWORD_BYTES) {
    return `Password must be at most ${MAX_PASSWORD_BYTES} bytes`;
  }
  return null;
}

function createPasswordHasher(rounds) {
  let dummyHash = null;

  return {
    hash(password) {
      return bcrypt.hash(password, rounds);
    },

    /**
     * Compare a password with a stored hash. When the account does not exist,
     * still run bcrypt against a dummy hash so the response takes the same
     * time and does not reveal which email addresses have accounts.
     */
    async verify(password, storedHash) {
      if (!storedHash) {
        if (!dummyHash) dummyHash = await bcrypt.hash('haven-dummy-password', rounds);
        await bcrypt.compare(String(password), dummyHash);
        return false;
      }
      return bcrypt.compare(password, storedHash);
    },

    needsRehash(storedHash) {
      try {
        return bcrypt.getRounds(storedHash) < rounds;
      } catch {
        return false;
      }
    },
  };
}

module.exports = { checkPassword, createPasswordHasher, MIN_PASSWORD_LENGTH, MAX_PASSWORD_BYTES };
