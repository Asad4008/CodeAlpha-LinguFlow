'use strict';

const express = require('express');
const router = express.Router();
const { authenticate } = require('../middleware/authMiddleware');
const { translateLimiter } = require('../middleware/rateLimiter');
const { translateValidation } = require('../middleware/validator');
const { translateText } = require('../controllers/translateController');

// POST /api/translate — requires auth + strict rate limit
router.post('/', authenticate, translateLimiter, translateValidation, translateText);

module.exports = router;
