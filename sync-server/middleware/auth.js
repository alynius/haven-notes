'use strict';

const { looksLikeToken } = require('../lib/tokens');

/**
 * Require "Authorization: Bearer <device token>" on a route.
 * The Haven app sends exactly this header with the token the user pasted
 * into Settings › Sync. Every failure gets the same 401 so the response does
 * not say whether a token exists, was revoked or has expired.
 */
function authenticate(store) {
  return function authenticateRequest(req, res, next) {
    const header = req.get('authorization');
    const match = typeof header === 'string' ? /^Bearer (\S+)$/.exec(header) : null;

    if (!match) {
      return res.status(401).json({ error: 'Missing or invalid Authorization header' });
    }

    const token = match[1];
    const session = looksLikeToken(token) ? store.authenticateToken(token) : null;
    if (!session) {
      return res.status(401).json({ error: 'Invalid or revoked token' });
    }

    req.userID = session.userID;
    req.userEmail = session.email;
    req.tokenID = session.tokenID;
    next();
  };
}

module.exports = { authenticate };
