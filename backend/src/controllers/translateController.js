'use strict';

const translationService = require('../services/translationService');
const { sendSuccess, sendError } = require('../utils/responseHelper');
const logger = require('../utils/logger');

/**
 * POST /api/translate
 * Translate text with Microsoft Translator (Google fallback).
 */
async function translateText(req, res, next) {
  try {
    const { text, source, target } = req.body;
    logger.info(`Translation request: "${text.substring(0, 50)}…" [${source}→${target}]`);

    const { translatedText, provider } = await translationService.translate(text, source, target);

    // Log analytics to Firestore if user is authenticated
    if (req.user) {
      try {
        const { db } = require('../config/firebase');
        const { v4: uuidv4 } = require('uuid');
        await db
          .collection('translation_history')
          .doc(req.user.uid)
          .collection('items')
          .doc(uuidv4())
          .set({
            sourceText: text,
            translatedText,
            sourceLanguage: source,
            targetLanguage: target,
            provider,
            createdAt: new Date(),
          });
      } catch (firestoreErr) {
        logger.warn(`Firestore history save failed: ${firestoreErr.message}`);
      }
    }

    return sendSuccess(res, { translatedText, provider });
  } catch (error) {
    logger.error(`Translation error: ${error.message}`);
    next(error);
  }
}

module.exports = { translateText };
