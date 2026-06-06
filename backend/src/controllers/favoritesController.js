'use strict';

const { db } = require('../config/firebase');
const { sendSuccess, sendError } = require('../utils/responseHelper');
const { v4: uuidv4 } = require('uuid');
const logger = require('../utils/logger');

/**
 * GET /api/favorites
 * Returns user's saved favorite translations.
 */
async function getFavorites(req, res, next) {
  try {
    const snapshot = await db
      .collection('favorites')
      .doc(req.user.uid)
      .collection('items')
      .orderBy('createdAt', 'desc')
      .get();

    const items = snapshot.docs.map((doc) => ({ id: doc.id, ...doc.data() }));
    return sendSuccess(res, { items, count: items.length });
  } catch (error) {
    next(error);
  }
}

/**
 * POST /api/favorites
 * Saves a translation as a favorite.
 */
async function saveFavorite(req, res, next) {
  try {
    const { sourceText, translatedText, sourceLanguage, targetLanguage } = req.body;
    const id = uuidv4();

    await db
      .collection('favorites')
      .doc(req.user.uid)
      .collection('items')
      .doc(id)
      .set({
        sourceText,
        translatedText,
        sourceLanguage,
        targetLanguage,
        isFavorite: true,
        createdAt: new Date(),
      });

    // Increment user's totalFavorites
    await db.collection('users').doc(req.user.uid).update({
      totalFavorites: require('firebase-admin').firestore.FieldValue.increment(1),
    }).catch(() => {}); // Non-critical

    logger.info(`Favorite saved for user ${req.user.uid}: ${id}`);
    return sendSuccess(res, { id, message: 'Saved to favorites' }, 201);
  } catch (error) {
    next(error);
  }
}

/**
 * DELETE /api/favorites/:id
 * Removes a translation from favorites.
 */
async function deleteFavorite(req, res, next) {
  try {
    const { id } = req.params;
    await db
      .collection('favorites')
      .doc(req.user.uid)
      .collection('items')
      .doc(id)
      .delete();

    logger.info(`Favorite deleted for user ${req.user.uid}: ${id}`);
    return sendSuccess(res, { message: 'Removed from favorites' });
  } catch (error) {
    next(error);
  }
}

module.exports = { getFavorites, saveFavorite, deleteFavorite };
