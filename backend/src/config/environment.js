'use strict';

/**
 * Environment variable validation.
 * Fails fast on startup if required vars are missing.
 */
const required = [
  'MICROSOFT_TRANSLATOR_KEY',
  'MICROSOFT_TRANSLATOR_REGION',
];

const missing = required.filter((key) => !process.env[key]);
if (missing.length > 0 && process.env.NODE_ENV === 'production') {
  console.error(`❌ Missing required environment variables: ${missing.join(', ')}`);
  process.exit(1);
}

module.exports = {
  port: parseInt(process.env.PORT, 10) || 3000,
  nodeEnv: process.env.NODE_ENV || 'development',

  // Microsoft Translator
  msTranslator: {
    key: process.env.MICROSOFT_TRANSLATOR_KEY || '',
    region: process.env.MICROSOFT_TRANSLATOR_REGION || 'eastus',
    endpoint: 'https://api.cognitive.microsofttranslator.com',
    version: '3.0',
  },

  // Google Translate (fallback)
  googleTranslate: {
    apiKey: process.env.GOOGLE_TRANSLATE_API_KEY || '',
    endpoint: 'https://translation.googleapis.com/language/translate/v2',
  },

  // Rate Limiting
  rateLimit: {
    windowMs: 15 * 60 * 1000, // 15 minutes
    max: parseInt(process.env.RATE_LIMIT_MAX, 10) || 100,
  },

  // Translation rate limit (stricter)
  translateRateLimit: {
    windowMs: 1 * 60 * 1000, // 1 minute
    max: parseInt(process.env.TRANSLATE_RATE_LIMIT_MAX, 10) || 30,
  },

  // CORS
  allowedOrigins: process.env.ALLOWED_ORIGINS
    ? process.env.ALLOWED_ORIGINS.split(',')
    : ['http://localhost:3000'],
};
