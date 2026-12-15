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

class EIdentityRoutes {
  protect = protect;
  createProfile = createProfile;
  getProfile = getProfile;
  updateProfile = updateProfile;
  getInternalProfile = getInternalProfile;
  vault = vault;
  cnicReview = cnicReview;
  identityRouter = express.Router();
  internalRouter = express.Router();

  constructor() {
    this.identityRouter.get('/cnic-review', this.cnicReview.status);
    this.identityRouter.post('/cnic-review', this.cnicReview.submit);
    this.identityRouter.get('/cnic-review/pending', this.cnicReview.pending);
    this.identityRouter.patch('/cnic-review/:id', this.cnicReview.decide);
    // User-facing routes (mounted at /identity)
    this.identityRouter.post('/profile', this.protect, this.createProfile);
    this.identityRouter.get('/profile', this.protect, this.getProfile);
    this.identityRouter.patch('/profile', this.protect, this.updateProfile);
    this.identityRouter.get('/documents', this.protect, this.vault.listDocuments);
    this.identityRouter.post('/documents', this.protect, this.vault.upload.array('files', 2), this.vault.createDocument);
    this.identityRouter.post('/documents/consent', this.protect, this.vault.createConsent);
    this.identityRouter.post('/documents/:id/extend', this.protect, this.vault.extendDocument);
    this.identityRouter.delete('/documents/:id', this.protect, this.vault.deleteDocument);
    this.identityRouter.get('/notifications', this.protect, this.vault.listNotifications);
    this.identityRouter.patch('/notifications/:id/read', this.protect, this.vault.readNotification);
    // Internal service-to-service routes (mounted at /internal/identity)
    this.internalRouter.get('/:userId', this.protect, this.getInternalProfile);
    this.internalRouter.post('/:userId/documents/validate', this.protect, this.vault.validateConsent);
  }
}

const instance = new EIdentityRoutes();

module.exports = {
  identityRouter: instance.identityRouter,
  internalRouter: instance.internalRouter,
};
