'use strict';

const express = require('express');

/** GET /health — for uptime checks, Docker HEALTHCHECK and load balancers. */
function healthRouter({ store }) {
  const router = express.Router();

  router.get('/', (req, res) => {
    let databaseOK = false;
    try {
      databaseOK = store.ping();
    } catch {
      databaseOK = false;
    }

    res.status(databaseOK ? 200 : 503).json({
      status: databaseOK ? 'ok' : 'error',
      database: databaseOK ? 'ok' : 'unavailable',
      timestamp: new Date().toISOString(),
      service: 'haven-sync-server',
    });
  });

  return router;
}

module.exports = { healthRouter };
