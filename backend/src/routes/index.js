'use strict';

const express = require('express');
const router = express.Router();
const { apiLimiter } = require('../middleware/rateLimiter');
const translateRoutes = require('./translateRoutes');
const languageRoutes = require('./languageRoutes');
const historyRoutes = require('./historyRoutes');
const favoriteRoutes = require('./favoriteRoutes');

// Apply general rate limiting to all /api routes
router.use(apiLimiter);

// Health check
router.get('/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString() });
});

// Feature routes
router.use('/translate', translateRoutes);
router.use('/languages', languageRoutes);
router.use('/history', historyRoutes);
router.use('/favorites', favoriteRoutes);

module.exports = router;
