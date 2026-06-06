'use strict';

const translationService = require('../services/translationService');
const { sendSuccess } = require('../utils/responseHelper');

/**
 * GET /api/languages
 * Returns list of supported translation languages.
 */
async function getSupportedLanguages(req, res, next) {
  try {
    const languages = await translationService.getSupportedLanguages();
    return sendSuccess(res, { languages });
  } catch (error) {
    next(error);
  }
}

module.exports = { getSupportedLanguages };
