const express = require('express');
const { protect } = require('../middleware/authMiddleware');
const {
  createProfile,
  getProfile,
  updateProfile,
  getInternalProfile,
} = require('../controllers/eIdentityController');

const identityRouter = express.Router();
const internalRouter = express.Router();

// User-facing routes (mounted at /identity)
identityRouter.post('/profile', protect, createProfile);
identityRouter.get('/profile', protect, getProfile);
identityRouter.patch('/profile', protect, updateProfile);

// Internal service-to-service routes (mounted at /internal/identity)
internalRouter.get('/:userId', protect, getInternalProfile);

module.exports = {
  identityRouter,
  internalRouter
};
