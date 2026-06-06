'use strict';

const admin = require('firebase-admin');
const logger = require('../utils/logger');

let app;

/**
 * Initialize Firebase Admin SDK.
 * Uses GOOGLE_APPLICATION_CREDENTIALS env var or service account JSON.
 */
function initializeFirebase() {
  if (admin.apps.length > 0) return admin.app();

  try {
    if (process.env.FIREBASE_SERVICE_ACCOUNT_JSON) {
      const serviceAccount = JSON.parse(process.env.FIREBASE_SERVICE_ACCOUNT_JSON);
      app = admin.initializeApp({
        credential: admin.credential.cert(serviceAccount),
      });
    } else {
      // Fallback: uses GOOGLE_APPLICATION_CREDENTIALS env var
      app = admin.initializeApp({
        credential: admin.credential.applicationDefault(),
      });
    }
    logger.info('✅ Firebase Admin SDK initialized');
  } catch (error) {
    logger.error('❌ Firebase initialization failed:', error.message);
    if (process.env.NODE_ENV === 'production') {
      process.exit(1);
    }
  }

  return app;
}

const firebaseApp = initializeFirebase();
const db = admin.firestore();
const auth = admin.auth();

module.exports = { db, auth, admin, firebaseApp };
