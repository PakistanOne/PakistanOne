const express = require('express');
const { protect } = require('../middleware/authMiddleware');
const {
  createProfile,
  getProfile,
  updateProfile,
  getInternalProfile,
} = require('../controllers/eIdentityController');
const vault = require('../controllers/documentVaultController');
const cnicReview = require('../controllers/cnicReviewController');

const identityRouter = express.Router();
const internalRouter = express.Router();

identityRouter.get('/cnic-review', cnicReview.status);
identityRouter.post('/cnic-review', cnicReview.submit);
identityRouter.get('/cnic-review/pending', cnicReview.pending);
identityRouter.patch('/cnic-review/:id', cnicReview.decide);

// User-facing routes (mounted at /identity)
identityRouter.post('/profile', protect, createProfile);
identityRouter.get('/profile', protect, getProfile);
identityRouter.patch('/profile', protect, updateProfile);
identityRouter.get('/documents', protect, vault.listDocuments);
identityRouter.post('/documents', protect, vault.upload.array('files', 2), vault.createDocument);
identityRouter.post('/documents/consent', protect, vault.createConsent);
identityRouter.post('/documents/:id/extend', protect, vault.extendDocument);
identityRouter.delete('/documents/:id', protect, vault.deleteDocument);
identityRouter.get('/notifications', protect, vault.listNotifications);
identityRouter.patch('/notifications/:id/read', protect, vault.readNotification);

// Internal service-to-service routes (mounted at /internal/identity)
internalRouter.get('/:userId', protect, getInternalProfile);
internalRouter.post('/:userId/documents/validate', protect, vault.validateConsent);

module.exports = {
  identityRouter,
  internalRouter
};
