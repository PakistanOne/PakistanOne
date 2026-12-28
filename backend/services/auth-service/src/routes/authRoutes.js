const express = require('express');
const router = express.Router();
const financeRoutes = require('./financeRoutes');
const paymentPlacesRoutes = require('./paymentPlacesRoutes');
const { 
  registerUser,
  googleLogin,
  loginUser, 
  getUserProfile, 
  forgotPassword,
  verifyOtp,
  resetPassword
} = require('../controllers/authController');
const { protect, protectSession } = require('../middleware/authMiddleware');
const { listUsers, listServiceSuggestions } = require('../controllers/adminUserController');
const {
  getPersonalization,
  addRecentService,
  saveService,
  removeRecentService,
  removeSavedService,
  submitServiceRequest,
} = require('../controllers/personalizationController');

// @route   POST /api/auth/register
// @desc    Register a new user
// @access  Public
router.post('/register', registerUser);

// @route   POST /api/auth/login
// @desc    Login user & get token
// @access  Public
router.post('/login', loginUser);
router.post('/google', googleLogin);

// @route   GET /api/auth/profile
// @desc    Get user profile
// @access  Private
router.get('/profile', protect, getUserProfile);
router.get('/admin/users', protectSession, listUsers);
router.get('/admin/service-requests', protectSession, listServiceSuggestions);
router.get('/internal/session', protectSession, (req, res) => {
  res.set('Cache-Control', 'no-store');
  res.json({ id: String(req.user._id), role: req.user.role });
});

router.get('/personalization', protect, getPersonalization);
router.post('/personalization/recent', protect, addRecentService);
router.delete('/personalization/recent/:key', protect, removeRecentService);
router.post('/personalization/saved', protect, saveService);
router.delete('/personalization/saved/:key', protect, removeSavedService);
router.post('/service-requests', protect, submitServiceRequest);
router.use('/finance/payment-places', paymentPlacesRoutes);
router.use('/finance', financeRoutes);

// @route   POST /api/auth/forgot-password
// @desc    Forgot Password (Generate OTP)
// @access  Public
router.post('/forgot-password', forgotPassword);

// @route   POST /api/auth/verify-otp
// @desc    Verify OTP
// @access  Public
router.post('/verify-otp', verifyOtp);

// @route   POST /api/auth/reset-password
// @desc    Reset Password
// @access  Public
router.post('/reset-password', resetPassword);

module.exports = router;
