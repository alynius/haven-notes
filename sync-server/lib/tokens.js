'use strict';

const crypto = require('node:crypto');

// Device tokens look like "hvn_" followed by 43 base64url characters (32 random bytes).
const TOKEN_PREFIX = 'hvn_';
const TOKEN_PATTERN = /^hvn_[A-Za-z0-9_-]{43}$/;

function generateToken() {
  return TOKEN_PREFIX + crypto.randomBytes(32).toString('base64url');
}

/**
 * Tokens are stored as SHA-256 hashes, never in plain text, so a copy of the
 * database does not hand out working tokens. A token has 256 bits of
 * randomness, so a fast hash is enough (unlike passwords, which need bcrypt).
 */
function hashToken(token) {
  return crypto.createHash('sha256').update(token, 'utf8').digest('hex');
}

function looksLikeToken(value) {
  return typeof value === 'string' && TOKEN_PATTERN.test(value);
}

module.exports = { generateToken, hashToken, looksLikeToken, TOKEN_PREFIX };
