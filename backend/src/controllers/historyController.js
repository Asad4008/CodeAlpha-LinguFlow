'use strict';

const { db } = require('../config/firebase');
const { sendSuccess, sendError } = require('../utils/responseHelper');
const { v4: uuidv4 } = require('uuid');
const logger = require('../utils/logger');

const HISTORY_LIMIT = 100;

/**
 * GET /api/history
 * Returns user's translation history (most recent first).
 */
async function getHistory(req, res, next) {
  try {
    const snapshot = await db
      .collection('translation_history')
      .doc(req.user.uid)
      .collection('items')
      .orderBy('createdAt', 'desc')
      .limit(HISTORY_LIMIT)
      .get();

    const items = snapshot.docs.map((doc) => ({ id: doc.id, ...doc.data() }));
    return sendSuccess(res, { items, count: items.length });
  } catch (error) {
    next(error);
  }
}

/**
 * DELETE /api/history/:id
 * Deletes a single history item.
 */
async function deleteHistoryItem(req, res, next) {
  try {
    const { id } = req.params;
    await db
      .collection('translation_history')
      .doc(req.user.uid)
      .collection('items')
      .doc(id)
      .delete();

    return sendSuccess(res, { message: 'History item deleted' });
  } catch (error) {
    next(error);
  }
}

/**
 * DELETE /api/history
 * Clears all history for the user.
 */
async function clearHistory(req, res, next) {
  try {
    const snapshot = await db
      .collection('translation_history')
      .doc(req.user.uid)
      .collection('items')
      .get();

    const batch = db.batch();
    snapshot.docs.forEach((doc) => batch.delete(doc.ref));
    await batch.commit();

    logger.info(`Cleared ${snapshot.size} history items for user ${req.user.uid}`);
    return sendSuccess(res, { message: `Cleared ${snapshot.size} history items` });
  } catch (error) {
    next(error);
  }
}

module.exports = { getHistory, deleteHistoryItem, clearHistory };
