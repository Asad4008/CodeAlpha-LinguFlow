'use strict';

const axios = require('axios');
const config = require('../config/environment');
const logger = require('../utils/logger');

/**
 * Microsoft Cognitive Services Translator API service.
 * Primary translation engine.
 */

const client = axios.create({
  baseURL: config.msTranslator.endpoint,
  headers: {
    'Ocp-Apim-Subscription-Key': config.msTranslator.key,
    'Ocp-Apim-Subscription-Region': config.msTranslator.region,
    'Content-Type': 'application/json',
  },
  timeout: 15000,
});

/**
 * Translate text using Microsoft Translator.
 * @param {string} text - Source text
 * @param {string} from - Source language code (e.g. 'en')
 * @param {string} to - Target language code (e.g. 'ur')
 * @returns {Promise<string>} Translated text
 */
async function translateText(text, from, to) {
  const response = await client.post(
    `/translate?api-version=${config.msTranslator.version}&from=${from}&to=${to}`,
    [{ text }],
  );

  const result = response.data?.[0]?.translations?.[0]?.text;
  if (!result) {
    throw new Error('Microsoft Translator returned empty result');
  }

  logger.debug(`MS Translate: "${text}" → "${result}" [${from}→${to}]`);
  return result;
}

/**
 * Get list of supported languages from Microsoft Translator.
 * @returns {Promise<Array>} Language list
 */
async function getSupportedLanguages() {
  const response = await client.get(
    `/languages?api-version=${config.msTranslator.version}&scope=translation`,
  );

  const translationLanguages = response.data?.translation || {};
  return Object.entries(translationLanguages).map(([code, info]) => ({
    code,
    name: info.name,
    nativeName: info.nativeName,
    flag: getFlag(code),
  }));
}

/**
 * Maps language code to emoji flag.
 */
function getFlag(code) {
  const flags = {
    en: '🇺🇸', ur: '🇵🇰', ar: '🇸🇦', fr: '🇫🇷',
    de: '🇩🇪', es: '🇪🇸', hi: '🇮🇳', zh: '🇨🇳',
    ja: '🇯🇵', tr: '🇹🇷', it: '🇮🇹', ko: '🇰🇷',
    ru: '🇷🇺', pt: '🇧🇷', nl: '🇳🇱', pl: '🇵🇱',
    sv: '🇸🇪', da: '🇩🇰', fi: '🇫🇮', nb: '🇳🇴',
    id: '🇮🇩', ms: '🇲🇾', th: '🇹🇭', vi: '🇻🇳',
  };
  return flags[code] || '🌐';
}

module.exports = { translateText, getSupportedLanguages };
