'use strict';

const { body, param, validationResult } = require('express-validator');

/**
 * Middleware to return validation errors.
 */
function validate(req, res, next) {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    return res.status(422).json({
      success: false,
      message: 'Validation failed',
      errors: errors.array().map((e) => ({ field: e.path, message: e.msg })),
    });
  }
  next();
}

/**
 * Validation rules for translation request.
 */
const translateValidation = [
  body('text')
    .trim()
    .notEmpty()
    .withMessage('Text is required')
    .isLength({ max: 5000 })
    .withMessage('Text must not exceed 5000 characters'),
  body('source')
    .trim()
    .notEmpty()
    .withMessage('Source language is required')
    .isLength({ min: 2, max: 10 }),
  body('target')
    .trim()
    .notEmpty()
    .withMessage('Target language is required')
    .isLength({ min: 2, max: 10 }),
  validate,
];

/**
 * Validation rules for favorites.
 */
const favoriteValidation = [
  body('sourceText').trim().notEmpty().withMessage('Source text is required'),
  body('translatedText').trim().notEmpty().withMessage('Translated text is required'),
  body('sourceLanguage').trim().notEmpty().withMessage('Source language is required'),
  body('targetLanguage').trim().notEmpty().withMessage('Target language is required'),
  validate,
];

module.exports = { translateValidation, favoriteValidation, validate };
