const { createHmac, randomInt } = require('node:crypto');
const User = require('../models/User');
const Otp = require('../models/Otp');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { OAuth2Client } = require('google-auth-library');
const { sendEmail } = require('../services/emailService');
const { getPasswordResetTemplate } = require('../utils/emailTemplates');
const googleClient = new OAuth2Client();

const googleLogin = async (req, res) => {
  if (typeof req.body.idToken !== 'string' || !req.body.idToken) {
    return res.status(400).json({ message: 'Google ID token is required.' });
  }
  if (!process.env.GOOGLE_CLIENT_ID) {
    return res.status(503).json({ message: 'Google sign-in is not configured.' });
  }
  let payload;
  try {
    const ticket = await googleClient.verifyIdToken({
      idToken: req.body.idToken,
      audience: process.env.GOOGLE_CLIENT_ID,
    });
    payload = ticket.getPayload();
    if (!payload?.sub || !payload.email || !payload.email_verified) {
      return res.status(401).json({ message: 'Google email is not verified.' });
    }
  } catch (error) {
    // Keep the token private, but leave the verifier reason in the Auth log so
    // audience, expiry, and Google key/network failures can be distinguished.
    console.warn('Google ID token verification failed:', error.message);
    return res.status(401).json({ message: 'Google sign-in could not be verified. Please try again.' });
  }
  try {
    let user = await User.findOne({ googleId: payload.sub });
    if (!user) {
      user = await User.findOne({ email: payload.email.toLowerCase() });
      if (user && (user.googleId || !(payload.email.endsWith('@gmail.com') || payload.hd))) {
        return res.status(409).json({ message: 'Please sign in with your password to this existing account.' });
      }
      if (!user) user = new User({ fullName: payload.name || payload.email, email: payload.email });
      user.googleId = payload.sub;
    }
    user.lastLogin = Date.now();
    await user.save();
    const token = jwt.sign({ id: user._id, email: user.email, role: user.role }, process.env.JWT_SECRET, { expiresIn: '7d' });
    return res.json({ success: true, token, user: { _id: user._id, fullName: user.fullName, email: user.email, role: user.role } });
  } catch (error) {
    console.error('Google login failed:', error.message);
    return res.status(500).json({ message: 'Unable to complete Google sign-in.' });
  }
};

/**
 * @desc    Register a new user
 * @route   POST /api/auth/register
 * @access  Public
 */
const registerUser = async (req, res) => {
  try {
    const { fullName, email, password } = req.body;

    // 1. Validate all fields are provided
    if (!fullName || !email || !password) {
      return res.status(400).json({
        success: false,
        message: 'All fields are required',
      });
    }

    // 2. Validate password length
    if (password.length < 6) {
      return res.status(400).json({
        success: false,
        message: 'Password must be at least 6 characters long',
      });
    }

    // 3. Check if email already exists
    const userExists = await User.findOne({ email });

    if (userExists) {
      return res.status(400).json({
        success: false,
        message: 'User already exists',
      });
    }

    // 4. Hash password using bcryptjs
    const salt = await bcrypt.genSalt(10);
    const hashedPassword = await bcrypt.hash(password, salt);

    // 5. Create new user in MongoDB
    const user = await User.create({
      fullName,
      email,
      password: hashedPassword,
    });

    if (user) {
      // 6. Return success response
      return res.status(201).json({
        success: true,
        message: 'User registered successfully',
      });
    } else {
      return res.status(400).json({
        success: false,
        message: 'Invalid user data',
      });
    }
  } catch (error) {
    console.error('Error in registerUser:', error);
    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};

/**
 * @desc    Login user & get token
 * @route   POST /api/auth/login
 * @access  Public
 */
const loginUser = async (req, res) => {
  try {
    const { email, password } = req.body;

    // 1. Validate that email and password are provided
    if (!email || !password) {
      return res.status(401).json({
        success: false,
        message: 'Invalid email or password',
      });
    }

    // 2. Find the user by email
    const user = await User.findOne({ email });

    // 3. If the user does not exist
    if (!user || !user.password) {
      return res.status(401).json({
        success: false,
        message: 'Invalid email or password',
      });
    }

    // 4. Compare the entered password with the hashed password
    const isMatch = await bcrypt.compare(password, user.password);

    // 5. If the password is incorrect
    if (!isMatch) {
      return res.status(401).json({
        success: false,
        message: 'Invalid email or password',
      });
    }

    // 6. Generate a JWT token
    const payload = {
      id: user._id,
      email: user.email,
      role: user.role,
    };

    const token = jwt.sign(payload, process.env.JWT_SECRET, {
      expiresIn: '7d',
    });

    // 7. Update lastLogin
    user.lastLogin = Date.now();
    await user.save();

    // 8. Return success response
    return res.status(200).json({
      success: true,
      message: 'Login successful',
      token,
      user: {
        _id: user._id,
        fullName: user.fullName,
        email: user.email,
        role: user.role,
      },
    });
  } catch (error) {
    console.error('Error in loginUser:', error);
    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};

/**
 * @desc    Get user profile
 * @route   GET /api/auth/profile
 * @access  Private
 */
const getUserProfile = async (req, res) => {
  try {
    return res.status(200).json({
      success: true,
      user: req.user,
    });
  } catch (error) {
    console.error('Error in getUserProfile:', error);
    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};

const normalizeEmail = value => typeof value === 'string' ? value.trim().toLowerCase() : '';
const codeIsValid = code => typeof code === 'string' && /^\d{6}$/.test(code);
const resetDigest = (userId, code) => createHmac('sha256', process.env.JWT_SECRET)
  .update(`password-reset:${userId}:${code}`)
  .digest('hex');
const validReset = (userId, code) => ({
  _id: userId,
  otpCode: resetDigest(userId, code),
  expiresAt: { $gt: new Date() },
  attempts: { $lt: 5 },
});

const invalidReset = res => res.status(400).json({
  success: false,
  message: 'Invalid or expired OTP.',
});

const countIncorrectCode = ({ _id, otpCode, expiresAt, attempts }) => Otp.updateOne(
  { _id, otpCode: { $ne: otpCode }, expiresAt, attempts },
  { $inc: { attempts: 1 } },
);

const forgotPassword = async (req, res) => {
  const email = normalizeEmail(req.body.email);
  if (!email) return res.status(400).json({ success: false, message: 'Email is required' });
  if (!process.env.EMAIL_USER || !process.env.EMAIL_PASS) {
    return res.status(503).json({ success: false, message: 'Password recovery is temporarily unavailable.' });
  }

  try {
    const user = await User.findOne({ email }).select('_id');
    if (user) {
      const now = new Date();
      const code = String(randomInt(100000, 1000000));
      const otpCode = resetDigest(user._id, code);
      try {
        // Use the account ID as the reset document ID. The active window also
        // limits how often a reset email can be requested for this account.
        await Otp.updateOne({ _id: user._id, expiresAt: { $lte: now } }, {
          $set: { userId: user._id, otpCode, expiresAt: new Date(+now + 5 * 60000), attempts: 0 },
        }, { upsert: true });
        void sendEmail(email, 'PakistanOne password reset', `Your code is ${code}.`, getPasswordResetTemplate(code));
      } catch (error) {
        if (error.code !== 11000) throw error;
      }
    }
    return res.json({ success: true, message: 'If that account exists, a reset code will be emailed.' });
  } catch (error) {
    console.error('Password recovery request failed:', error.name);
    return res.status(500).json({ success: false, message: 'Server error' });
  }
};

const verifyOtp = async (req, res) => {
  const email = normalizeEmail(req.body.email);
  const { otp } = req.body;
  if (!email || !codeIsValid(otp)) return invalidReset(res);

  try {
    const user = await User.findOne({ email }).select('_id');
    if (!user) return invalidReset(res);
    const filter = validReset(user._id, otp);
    if (!(await Otp.exists(filter))) {
      await countIncorrectCode(filter);
      return invalidReset(res);
    }

    return res.json({ success: true, message: 'OTP verified successfully.' });
  } catch (error) {
    console.error('Password recovery verification failed:', error.name);
    return res.status(500).json({ success: false, message: 'Server error' });
  }
};

const resetPassword = async (req, res) => {
  const email = normalizeEmail(req.body.email);
  const { otp, newPassword } = req.body;
  if (!email || !codeIsValid(otp)) return invalidReset(res);
  if (typeof newPassword !== 'string' || newPassword.length < 6 || Buffer.byteLength(newPassword) > 72) {
    return res.status(400).json({ success: false, message: 'Choose a password of at least 6 characters and at most 72 bytes.' });
  }

  try {
    const user = await User.findOne({ email });
    if (!user) return invalidReset(res);
    const filter = validReset(user._id, otp);
    if (!(await Otp.exists(filter))) {
      await countIncorrectCode(filter);
      return invalidReset(res);
    }
    const hashedPassword = await bcrypt.hash(newPassword, 10);
    const consumed = await Otp.findOneAndDelete(validReset(user._id, otp));
    if (!consumed) return invalidReset(res);

    user.password = hashedPassword;
    user.failedLoginAttempts = 0;
    user.lockUntil = null;
    await user.save();
    return res.json({ success: true, message: 'Password reset successfully.' });
  } catch (error) {
    console.error('Password reset failed:', error.name);
    return res.status(500).json({ success: false, message: 'Server error' });
  }
};

module.exports = {
  googleLogin,
  registerUser,
  loginUser,
  getUserProfile,
  forgotPassword,
  verifyOtp,
  resetPassword,
};
