'use strict';

const express = require('express');
const { createPasswordHasher } = require('./lib/passwords');
const { securityHeaders } = require('./middleware/security');
const { healthRouter } = require('./routes/health');
const { authRouter } = require('./routes/auth');
const { syncRouter } = require('./routes/sync');

// Body-parser errors that are the client's fault, mapped to a status and a
// fixed message. The raw body is never logged or echoed back.
const CLIENT_ERRORS = {
  'entity.parse.failed': [400, 'Malformed JSON'],
  'entity.too.large': [413, 'Request body too large'],
  'encoding.unsupported': [415, 'Unsupported content encoding'],
  'charset.unsupported': [415, 'Unsupported charset'],
  'request.aborted': [400, 'Request aborted'],
  'request.size.invalid': [400, 'Request size did not match Content-Length'],
};

function createApp({ config, store, logger = console }) {
  const app = express();

  app.disable('x-powered-by');
  app.set('trust proxy', config.trustProxy);
  app.use(securityHeaders);

  if (config.logRequests) {
    app.use((req, res, next) => {
      const start = process.hrtime.bigint();
      res.on('finish', () => {
        const ms = Number(process.hrtime.bigint() - start) / 1e6;
        // Path only: query strings and headers (which carry tokens) are not logged.
        logger.log(`${req.method} ${req.originalUrl.split('?')[0]} ${res.statusCode} ${ms.toFixed(0)}ms`);
      });
      next();
    });
  }

  const passwords = createPasswordHasher(config.bcryptRounds);

  app.use('/health', healthRouter({ store }));
  app.use('/auth', authRouter({ store, config, passwords }));
  app.use('/sync', syncRouter({ store, config }));

  app.use((req, res) => {
    res.status(404).json({ error: 'Not found' });
  });

  // eslint-disable-next-line no-unused-vars
  app.use((err, req, res, next) => {
    const known = err && CLIENT_ERRORS[err.type];
    if (known) {
      if (known[0] === 413) {
        logger.warn(`Rejected ${req.method} ${req.originalUrl.split('?')[0]}: body over the size limit (see MAX_PUSH_SIZE)`);
      }
      return res.status(known[0]).json({ error: known[1] });
    }
    logger.error('Unhandled error:', err && err.stack ? err.stack : err);
    res.status(500).json({ error: 'Internal server error' });
  });

  return app;
}

module.exports = { createApp };
