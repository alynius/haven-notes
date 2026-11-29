'use strict';

const { loadConfig } = require('./config');
const { openStore } = require('./db');
const { createApp } = require('./app');

function fail(message) {
  console.error(message);
  process.exit(1);
}

let config;
let store;
try {
  config = loadConfig();
  store = openStore(config.dbPath);
} catch (err) {
  fail(err.code === 'HAVEN_BAD_CONFIG' ? err.message : `Could not open the database: ${err.message}`);
}

const app = createApp({ config, store });
app.locals.store = store;
app.locals.config = config;

function start() {
  const server = app.listen(config.port, config.host, () => {
    const { address, port } = server.address();
    console.log(`Haven sync server listening on http://${address}:${port}`);
    console.log(`Database: ${config.dbPath}`);
    if (config.allowRegistration) {
      console.warn('Open registration is ON (ALLOW_REGISTRATION=true): anyone who can reach this server can create an account.');
    }
  });

  server.on('error', (err) => fail(`Server error: ${err.message}`));

  // Docker sends SIGTERM on stop. Finish in-flight requests, then close the
  // database cleanly so the WAL file is checkpointed.
  let stopping = false;
  function shutdown(signal) {
    if (stopping) return;
    stopping = true;
    console.log(`${signal} received, shutting down`);
    server.close(() => {
      store.close();
      process.exit(0);
    });
    setTimeout(() => {
      store.close();
      process.exit(0);
    }, 10000).unref();
  }
  process.on('SIGTERM', () => shutdown('SIGTERM'));
  process.on('SIGINT', () => shutdown('SIGINT'));

  return server;
}

if (require.main === module) {
  start();
}

module.exports = app;
