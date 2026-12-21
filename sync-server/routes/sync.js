'use strict';

const express = require('express');
const { authenticate } = require('../middleware/auth');
const { syncLimiter } = require('../middleware/security');
const validate = require('../lib/validate');

/**
 * The two endpoints the Haven app calls (Haven/Services/Sync/SyncHTTPClient.swift):
 *
 *   POST /sync/push   body: { notes, tasks, deletedNoteIDs, deletedTaskIDs }
 *   GET  /sync/pull?since=<serverTimestamp from the previous pull>
 *        returns: { notes, tasks, deletedNoteIDs, deletedTaskIDs, serverTimestamp }
 *
 * The server stores what it is given. When the app has end-to-end encryption
 * turned on, note titles and bodies arrive already encrypted.
 */
function syncRouter({ store, config }) {
  const router = express.Router();

  // Rate limit and check the token before reading any request body, so
  // unauthenticated clients cannot make the server parse large uploads.
  router.use(syncLimiter(config));
  router.use(authenticate(store));

  router.post('/push', express.json({ limit: config.maxPushSize }), (req, res) => {
    let payload;
    try {
      payload = validate.pushPayload(req.body, { maxItems: config.maxItemsPerPush });
    } catch (err) {
      if (err instanceof validate.ValidationError) {
        return res.status(400).json({ error: 'Invalid sync payload', detail: err.message });
      }
      throw err;
    }

    const serverTimestamp = store.push(req.userID, payload);
    res.json({ serverTimestamp });
  });

  router.get('/pull', (req, res) => {
    let since;
    try {
      since = validate.parseSince(req.query.since);
    } catch (err) {
      if (err instanceof validate.ValidationError) {
        return res.status(400).json({ error: err.message });
      }
      throw err;
    }

    res.json(store.pull(req.userID, since));
  });

  return router;
}

module.exports = { syncRouter };
