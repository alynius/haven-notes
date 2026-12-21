'use strict';

const { rateLimit } = require('express-rate-limit');

/**
 * Response headers for a JSON-only API. No CORS headers are sent on purpose:
 * the Haven app is a native client, so browsers on other sites get no access.
 * HSTS belongs on the TLS reverse proxy (Caddy sends it by default).
 */
function securityHeaders(req, res, next) {
  res.set({
    'X-Content-Type-Options': 'nosniff',
    'Content-Security-Policy': "default-src 'none'; frame-ancestors 'none'",
    'Cross-Origin-Resource-Policy': 'same-origin',
    'Referrer-Policy': 'no-referrer',
    'X-Frame-Options': 'DENY',
    'Cache-Control': 'no-store',
  });
  next();
}

function limiter({ windowMinutes, max, message, keyGenerator }) {
  return rateLimit({
    windowMs: windowMinutes * 60 * 1000,
    limit: max,
    standardHeaders: 'draft-7',
    legacyHeaders: false,
    message: { error: message },
    ...(keyGenerator ? { keyGenerator } : {}),
  });
}

/** Login and registration: few attempts per client IP address. */
function authLimiter(config) {
  return limiter({
    windowMinutes: config.rateLimitWindowMinutes,
    max: config.authRateLimitMax,
    message: 'Too many attempts. Try again later.',
  });
}

/** Sync requests: generous, per client IP address. */
function syncLimiter(config) {
  return limiter({
    windowMinutes: config.rateLimitWindowMinutes,
    max: config.syncRateLimitMax,
    message: 'Too many sync requests. Try again later.',
  });
}

module.exports = { securityHeaders, authLimiter, syncLimiter };
