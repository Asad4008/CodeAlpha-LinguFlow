'use strict';

const rateLimit = require('express-rate-limit');
const config = require('../config/environment');

/**
 * General API rate limiter: 100 req/15min.
 */
const apiLimiter = rateLimit({
  windowMs: config.rateLimit.windowMs,
  max: config.rateLimit.max,
  standardHeaders: true,
  legacyHeaders: false,
  message: {
    success: false,
    message: 'Too many requests. Please try again later.',
  },
});

/**
 * Strict limiter for translation endpoint: 30 req/min.
 */
const translateLimiter = rateLimit({
  windowMs: config.translateRateLimit.windowMs,
  max: config.translateRateLimit.max,
  standardHeaders: true,
  legacyHeaders: false,
  message: {
    success: false,
    message: 'Translation rate limit exceeded. Please wait a moment.',
  },
});

module.exports = { apiLimiter, translateLimiter };
