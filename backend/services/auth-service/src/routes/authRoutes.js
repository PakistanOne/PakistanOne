const express = require('express');
const authController = require('../controllers/authController');
const authMiddleware = require('../middleware/authMiddleware');
const adminUserController = require('../controllers/adminUserController');
const personalizationController = require('../controllers/personalizationController');

class AuthRoutes {
  constructor({
    expressLibrary = express,
    authHandlers = authController,
    middleware = authMiddleware,
    adminHandlers = adminUserController,
    personalizationHandlers = personalizationController,
  } = {}) {
    this.express = expressLibrary;
    this.authController = authHandlers;
    this.authMiddleware = middleware;
    this.adminUserController = adminHandlers;
    this.personalizationController = personalizationHandlers;
    this.router = this.createRouter();
  }

  createRouter() {
    const router = this.express.Router();
    const auth = this.authController;
    const personalization = this.personalizationController;
    const { protect, protectSession } = this.authMiddleware;

    router.post('/register', auth.registerUser);
    router.post('/login', auth.loginUser);
    router.post('/google', auth.googleLogin);
    router.get('/profile', protect, auth.getUserProfile);
    router.get('/admin/users', protectSession, this.adminUserController.listUsers);
    router.get('/internal/session', protectSession, this.getInternalSession.bind(this));
    router.get('/personalization', protect, personalization.getPersonalization);
    router.post('/personalization/recent', protect, personalization.addRecentService);
    router.delete('/personalization/recent/:key', protect, personalization.removeRecentService);
    router.post('/personalization/saved', protect, personalization.saveService);
    router.delete('/personalization/saved/:key', protect, personalization.removeSavedService);
    router.post('/service-requests', protect, personalization.submitServiceRequest);
    router.post('/forgot-password', auth.forgotPassword);
    router.post('/verify-otp', auth.verifyOtp);
    router.post('/reset-password', auth.resetPassword);
    return router;
  }

  getInternalSession(req, res) {
    res.set('Cache-Control', 'no-store');
    res.json({ id: String(req.user._id), role: req.user.role });
  }
}

const authRoutes = new AuthRoutes();

module.exports = authRoutes.router;
module.exports.AuthRoutes = AuthRoutes;
module.exports.authRoutes = authRoutes;
