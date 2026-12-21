'use strict';

/**
 * A clock that never repeats or goes backwards.
 *
 * Every change stored on the server gets a stamp from this clock, and every
 * pull hands the client a stamp as its cursor ("serverTimestamp"). Because a
 * pull also takes a fresh stamp, any change written after that pull gets a
 * strictly later stamp, so the next `since=` query cannot skip it, even when
 * both happen in the same millisecond or the system clock is moved back.
 *
 * Stamps are ISO 8601 strings with milliseconds (what Date#toISOString gives),
 * so they sort correctly as plain strings in SQLite.
 */
function createClock(initialStamp) {
  let last = 0;
  if (initialStamp) {
    const parsed = Date.parse(initialStamp);
    if (!Number.isNaN(parsed)) last = parsed;
  }

  return {
    next() {
      const now = Date.now();
      last = now > last ? now : last + 1;
      return new Date(last).toISOString();
    },
  };
}

module.exports = { createClock };
