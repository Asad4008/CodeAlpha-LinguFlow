'use strict';

const express = require('express');
const router = express.Router();
const { authenticate } = require('../middleware/authMiddleware');
const { favoriteValidation } = require('../middleware/validator');
const { getFavorites, saveFavorite, deleteFavorite } = require('../controllers/favoritesController');

router.use(authenticate); // All favorites routes require auth

router.get('/', getFavorites);
router.post('/', favoriteValidation, saveFavorite);
router.delete('/:id', deleteFavorite);

module.exports = router;
