'use strict';

const express = require('express');
const router = express.Router();
const { getSupportedLanguages } = require('../controllers/languagesController');

// GET /api/languages — public endpoint, no auth required
router.get('/', getSupportedLanguages);

module.exports = router;
