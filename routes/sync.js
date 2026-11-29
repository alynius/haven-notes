const express = require('express');
const { db, stmts } = require('../db');
const { authenticate } = require('../middleware/auth');

const router = express.Router();

// All sync routes require auth
router.use(authenticate);

// POST /sync/push
router.post('/push', (req, res) => {
  try {
    const userID = req.userID;
    const { notes = [], tasks = [], deletedNoteIDs = [], deletedTaskIDs = [] } = req.body;

    // Wrap everything in a transaction for atomicity
    const pushTransaction = db.transaction(() => {
      // Upsert notes
      for (const note of notes) {
        stmts.upsertNote.run({
          id: note.id,
          user_id: userID,
          title: note.title || '',
          body_html: note.bodyHTML || '',
          body_plaintext: note.bodyPlaintext || '',
          is_pinned: note.isPinned ? 1 : 0,
          is_deleted: note.isDeleted ? 1 : 0,
          created_at: note.createdAt,
          updated_at: note.updatedAt,
        });
      }

      // Upsert tasks
      for (const task of tasks) {
        stmts.upsertTask.run({
          id: task.id,
          user_id: userID,
          note_id: task.noteID,
          text: task.text || '',
          is_completed: task.isCompleted ? 1 : 0,
          position: task.position || 0,
          created_at: task.createdAt,
          updated_at: task.updatedAt,
        });
      }

      // Process note deletions
      for (const noteID of deletedNoteIDs) {
        stmts.insertTombstone.run(noteID, userID, 'note');
        stmts.deleteNote.run(noteID, userID);
      }

      // Process task deletions
      for (const taskID of deletedTaskIDs) {
        stmts.insertTombstone.run(taskID, userID, 'task');
        stmts.deleteTask.run(taskID, userID);
      }
    });

    pushTransaction();

    res.json({
      serverTimestamp: new Date().toISOString()
    });
  } catch (err) {
    console.error('Push error:', err);
    res.status(500).json({ error: 'Failed to process push' });
  }
});

// GET /sync/pull?since=ISO8601
router.get('/pull', (req, res) => {
  try {
    const userID = req.userID;
    const since = req.query.since || '1970-01-01T00:00:00.000Z';

    // Capture server timestamp BEFORE querying for consistency
    const serverTimestamp = new Date().toISOString();

    // Pull changed notes
    const noteRows = stmts.pullNotes.all(userID, since);
    const notes = noteRows.map(row => ({
      id: row.id,
      title: row.title,
      bodyHTML: row.body_html,
      bodyPlaintext: row.body_plaintext,
      isPinned: row.is_pinned === 1,
      isDeleted: row.is_deleted === 1,
      createdAt: row.created_at,
      updatedAt: row.updated_at,
    }));

    // Pull changed tasks
    const taskRows = stmts.pullTasks.all(userID, since);
    const tasks = taskRows.map(row => ({
      id: row.id,
      noteID: row.note_id,
      text: row.text,
      isCompleted: row.is_completed === 1,
      position: row.position,
      createdAt: row.created_at,
      updatedAt: row.updated_at,
    }));

    // Pull deletions
    const deletedNoteRows = stmts.pullDeletedNotes.all(userID, since);
    const deletedNoteIDs = deletedNoteRows.map(row => row.id);

    const deletedTaskRows = stmts.pullDeletedTasks.all(userID, since);
    const deletedTaskIDs = deletedTaskRows.map(row => row.id);

    res.json({
      notes,
      tasks,
      deletedNoteIDs,
      deletedTaskIDs,
      serverTimestamp,
    });
  } catch (err) {
    console.error('Pull error:', err);
    res.status(500).json({ error: 'Failed to process pull' });
  }
});

module.exports = router;
