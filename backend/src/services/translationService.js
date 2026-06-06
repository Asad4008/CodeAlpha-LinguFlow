'use strict';

const msTranslator = require('./microsoftTranslator');
const googleTranslator = require('./googleTranslator');
const logger = require('../utils/logger');

/**
 * Translation orchestration service.
 * Primary: Microsoft Translator → Fallback: Google Translate
 */

/**
 * Translate text with automatic fallback.
 * @param {string} text - Text to translate
 * @param {string} from - Source language code
 * @param {string} to - Target language code
 * @returns {Promise<{translatedText: string, provider: string}>}
 */
async function translate(text, from, to) {
  // Try Microsoft Translator first
  try {
    const translatedText = await msTranslator.translateText(text, from, to);
    return { translatedText, provider: 'microsoft' };
  } catch (msError) {
    logger.warn(`Microsoft Translator failed: ${msError.message}. Trying Google...`);

    // Fallback to Google Translate
    try {
      const translatedText = await googleTranslator.translateText(text, from, to);
      return { translatedText, provider: 'google' };
    } catch (googleError) {
      logger.error(`Google Translate also failed: ${googleError.message}`);
      throw new Error(
        'Translation service unavailable. Both Microsoft and Google Translate failed.',
      );
    }
  }
}

/**
 * Get supported languages (from Microsoft Translator + static fallback).
 */
async function getSupportedLanguages() {
  try {
    return await msTranslator.getSupportedLanguages();
  } catch (error) {
    logger.warn(`Language fetch failed: ${error.message}. Using static list.`);
    return getStaticLanguages();
  }
}

function getStaticLanguages() {
  return [
    { code: 'en', name: 'English', flag: '🇺🇸', nativeName: 'English' },
    { code: 'ur', name: 'Urdu', flag: '🇵🇰', nativeName: 'اردو' },
    { code: 'ar', name: 'Arabic', flag: '🇸🇦', nativeName: 'العربية' },
    { code: 'fr', name: 'French', flag: '🇫🇷', nativeName: 'Français' },
    { code: 'de', name: 'German', flag: '🇩🇪', nativeName: 'Deutsch' },
    { code: 'es', name: 'Spanish', flag: '🇪🇸', nativeName: 'Español' },
    { code: 'hi', name: 'Hindi', flag: '🇮🇳', nativeName: 'हिंदी' },
    { code: 'zh', name: 'Chinese', flag: '🇨🇳', nativeName: '中文' },
    { code: 'ja', name: 'Japanese', flag: '🇯🇵', nativeName: '日本語' },
    { code: 'tr', name: 'Turkish', flag: '🇹🇷', nativeName: 'Türkçe' },
    { code: 'it', name: 'Italian', flag: '🇮🇹', nativeName: 'Italiano' },
    { code: 'ko', name: 'Korean', flag: '🇰🇷', nativeName: '한국어' },
    { code: 'ru', name: 'Russian', flag: '🇷🇺', nativeName: 'Русский' },
    { code: 'pt', name: 'Portuguese', flag: '🇧🇷', nativeName: 'Português' },
  ];
}

module.exports = { translate, getSupportedLanguages };
