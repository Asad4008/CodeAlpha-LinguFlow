'use strict';

const { auth } = require('../config/firebase');
const { sendError } = require('../utils/responseHelper');
const logger = require('../utils/logger');

/**
 * Firebase JWT token verification middleware.
 * Extracts and validates the Bearer token from the Authorization header.
 */
async function authenticate(req, res, next) {
  const authHeader = req.headers.authorization;

  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return sendError(res, 'Authorization token is required', 401);
  }

  const token = authHeader.slice(7);

  try {
    const decodedToken = await auth.verifyIdToken(token);
    req.user = decodedToken; // { uid, email, name, ... }
    next();
  } catch (error) {
    logger.warn(`Auth failed: ${error.message}`);
    return sendError(res, 'Invalid or expired authorization token', 401);
  }
}

module.exports = { authenticate };
