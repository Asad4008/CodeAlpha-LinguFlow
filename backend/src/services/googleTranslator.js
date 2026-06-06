'use strict';

const axios = require('axios');
const config = require('../config/environment');
const logger = require('../utils/logger');

/**
 * Google Cloud Translation API — fallback service.
 */

/**
 * Translate text using Google Translate API.
 * @param {string} text - Source text
 * @param {string} from - Source language code
 * @param {string} to - Target language code
 * @returns {Promise<string>} Translated text
 */
async function translateText(text, from, to) {
  const response = await axios.post(
    `${config.googleTranslate.endpoint}?key=${config.googleTranslate.apiKey}`,
    {
      q: text,
      source: from,
      target: to,
      format: 'text',
    },
    { timeout: 15000 },
  );

  const result = response.data?.data?.translations?.[0]?.translatedText;
  if (!result) {
    throw new Error('Google Translate returned empty result');
  }

  logger.debug(`Google Translate: "${text}" → "${result}" [${from}→${to}]`);
  return result;
}

module.exports = { translateText };
