'use strict';

const express = require('express');
const router = express.Router();
const { authenticate } = require('../middleware/authMiddleware');
const { getHistory, deleteHistoryItem, clearHistory } = require('../controllers/historyController');

router.use(authenticate); // All history routes require auth

router.get('/', getHistory);
router.delete('/:id', deleteHistoryItem);
router.delete('/', clearHistory);

module.exports = router;
