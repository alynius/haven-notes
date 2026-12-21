'use strict';

/**
 * Validation for the sync payloads sent by the Haven app.
 *
 * The shapes mirror the app's Swift models (Note, NoteTask and
 * SyncPushPayload in Haven/Services/Sync/SyncHTTPClient.swift). Each function
 * returns a clean row for the database or throws a ValidationError whose
 * message names the bad field. Nothing from the payload is echoed back.
 */

const MAX_ID_LENGTH = 128;
const MAX_EMAIL_LENGTH = 254;

class ValidationError extends Error {
  constructor(message) {
    super(message);
    this.name = 'ValidationError';
  }
}

// ISO 8601 date-time with a time zone, as produced by Swift's JSONEncoder
// (.iso8601 gives "2026-11-29T10:15:00Z"); fractions and offsets are accepted.
const ISO_DATE_TIME = /^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(\.\d{1,9})?(Z|[+-]\d{2}:?\d{2})$/;

/**
 * Turn any accepted date into the exact form Swift's `.iso8601` decoder can
 * read back: UTC, whole seconds, no fraction ("2026-11-29T10:15:00Z").
 * The app's decoder rejects fractional seconds, so storing them would break
 * every pull.
 */
function toSwiftDate(value, field) {
  if (typeof value !== 'string' || !ISO_DATE_TIME.test(value)) {
    throw new ValidationError(`${field} must be an ISO 8601 date-time string`);
  }
  const ms = Date.parse(value);
  if (Number.isNaN(ms)) throw new ValidationError(`${field} is not a valid date`);
  return new Date(ms).toISOString().replace(/\.\d{3}Z$/, 'Z');
}

/** Parse the `since` cursor of GET /sync/pull into a comparable stamp. */
function parseSince(value) {
  if (value === undefined || value === '') return '1970-01-01T00:00:00.000Z';
  if (typeof value !== 'string' || !ISO_DATE_TIME.test(value) || Number.isNaN(Date.parse(value))) {
    throw new ValidationError('since must be the serverTimestamp returned by a previous pull');
  }
  return new Date(Date.parse(value)).toISOString();
}

function id(value, field) {
  if (typeof value !== 'string' || value.length === 0 || value.length > MAX_ID_LENGTH) {
    throw new ValidationError(`${field} must be a non-empty string of at most ${MAX_ID_LENGTH} characters`);
  }
  return value;
}

function optionalID(value, field) {
  if (value === undefined || value === null) return null;
  return id(value, field);
}

function text(value, field) {
  if (value === undefined || value === null) return '';
  if (typeof value !== 'string') throw new ValidationError(`${field} must be a string`);
  return value;
}

function flag(value, field) {
  if (value === undefined || value === null) return 0;
  if (typeof value !== 'boolean') throw new ValidationError(`${field} must be true or false`);
  return value ? 1 : 0;
}

function integer(value, field) {
  if (value === undefined || value === null) return 0;
  if (!Number.isSafeInteger(value)) throw new ValidationError(`${field} must be a whole number`);
  return value;
}

function list(value, field, maxItems) {
  if (value === undefined || value === null) return [];
  if (!Array.isArray(value)) throw new ValidationError(`${field} must be an array`);
  if (value.length > maxItems) {
    throw new ValidationError(`${field} has more than ${maxItems} items; raise MAX_ITEMS_PER_PUSH on the server`);
  }
  return value;
}

function object(value, field) {
  if (value === null || typeof value !== 'object' || Array.isArray(value)) {
    throw new ValidationError(`${field} must be an object`);
  }
  return value;
}

function note(raw, field) {
  object(raw, field);
  return {
    id: id(raw.id, `${field}.id`),
    title: text(raw.title, `${field}.title`),
    body_html: text(raw.bodyHTML, `${field}.bodyHTML`),
    body_plaintext: text(raw.bodyPlaintext, `${field}.bodyPlaintext`),
    is_pinned: flag(raw.isPinned, `${field}.isPinned`),
    is_deleted: flag(raw.isDeleted, `${field}.isDeleted`),
    folder_id: optionalID(raw.folderID, `${field}.folderID`),
    created_at: toSwiftDate(raw.createdAt, `${field}.createdAt`),
    updated_at: toSwiftDate(raw.updatedAt, `${field}.updatedAt`),
  };
}

function task(raw, field) {
  object(raw, field);
  return {
    id: id(raw.id, `${field}.id`),
    note_id: id(raw.noteID, `${field}.noteID`),
    text: text(raw.text, `${field}.text`),
    is_completed: flag(raw.isCompleted, `${field}.isCompleted`),
    position: integer(raw.position, `${field}.position`),
    created_at: toSwiftDate(raw.createdAt, `${field}.createdAt`),
    updated_at: toSwiftDate(raw.updatedAt, `${field}.updatedAt`),
  };
}

/** Validate a whole POST /sync/push body. */
function pushPayload(body, { maxItems }) {
  if (body === undefined) throw new ValidationError('Request body must be JSON with Content-Type: application/json');
  object(body, 'body');
  return {
    notes: list(body.notes, 'notes', maxItems).map((n, i) => note(n, `notes[${i}]`)),
    tasks: list(body.tasks, 'tasks', maxItems).map((t, i) => task(t, `tasks[${i}]`)),
    deletedNoteIDs: list(body.deletedNoteIDs, 'deletedNoteIDs', maxItems).map((v, i) => id(v, `deletedNoteIDs[${i}]`)),
    deletedTaskIDs: list(body.deletedTaskIDs, 'deletedTaskIDs', maxItems).map((v, i) => id(v, `deletedTaskIDs[${i}]`)),
  };
}

const EMAIL_PATTERN = /^[^\s@]+@[^\s@]+$/;

function normalizeEmail(value) {
  if (typeof value !== 'string') return null;
  const email = value.trim().toLowerCase();
  if (email.length === 0 || email.length > MAX_EMAIL_LENGTH || !EMAIL_PATTERN.test(email)) return null;
  return email;
}

module.exports = {
  ValidationError,
  pushPayload,
  parseSince,
  toSwiftDate,
  normalizeEmail,
  MAX_ID_LENGTH,
};
