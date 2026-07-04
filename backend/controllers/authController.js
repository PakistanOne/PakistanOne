const User = require('../models/User');
const Otp = require('../models/Otp');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { OAuth2Client } = require('google-auth-library');
const { sendEmail } = require('../services/emailService');
const { getPasswordResetTemplate } = require('../utils/emailTemplates');

const googleClient = new OAuth2Client(process.env.GOOGLE_CLIENT_ID);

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
    if (!user) {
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

/**
 * @desc    Forgot Password (Generate OTP)
 * @route   POST /api/auth/forgot-password
 * @access  Public
 */
const forgotPassword = async (req, res) => {
  try {
    const { email } = req.body;

    // 1. Validate that the email is provided
    if (!email) {
      return res.status(400).json({
        success: false,
        message: 'Email is required',
      });
    }

    // 2. Check whether the user exists
    const user = await User.findOne({ email });

    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'User with this email does not exist',
      });
    }

    // 3. Generate a secure 6-digit numeric OTP
    const otpCode = Math.floor(100000 + Math.random() * 900000).toString();

    // 4. Delete any previous OTP records for that user
    await Otp.deleteMany({ userId: user._id });

    // 5. Save a new OTP document
    // Expires in 5 minutes
    const expiresAt = new Date(Date.now() + 5 * 60 * 1000);

    await Otp.create({
      userId: user._id,
      otpCode,
      expiresAt,
    });

    // 6. Send OTP via email
    const subject = 'PakistanOne Password Reset Code';
    const text = `Your PakistanOne password reset code is: ${otpCode}. This code will expire in 5 minutes.`;
    const html = getPasswordResetTemplate(otpCode);
    
    const emailSent = await sendEmail(user.email, subject, text, html);
    if (!emailSent) {
      return res.status(500).json({
        success: false,
        message: 'Failed to send OTP email. Please try again.',
      });
    }

    // 7. Return success response
    return res.status(200).json({
      success: true,
      message: 'OTP sent to your email successfully.',
    });
  } catch (error) {
    console.error('Error in forgotPassword:', error);
    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};

/**
 * @desc    Verify OTP
 * @route   POST /api/auth/verify-otp
 * @access  Public
 */
const verifyOtp = async (req, res) => {
  try {
    const { email, otp } = req.body;

    // 1. Validate that email and otp are provided
    if (!email || !otp) {
      return res.status(400).json({
        success: false,
        message: 'Email and OTP are required',
      });
    }

    // 2. Find user by email
    const user = await User.findOne({ email });

    // 3. Return 404 if user does not exist
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'User not found',
      });
    }

    // 4. Find OTP document for that user
    const otpRecord = await Otp.findOne({ userId: user._id });

    // 5. Return 400 if OTP does not exist
    if (!otpRecord) {
      return res.status(400).json({
        success: false,
        message: 'Invalid or expired OTP.',
      });
    }

    // 6. Return 400 if OTP has expired
    if (otpRecord.expiresAt < new Date()) {
      return res.status(400).json({
        success: false,
        message: 'OTP has expired.',
      });
    }

    // 7. Compare submitted OTP with stored OTP
    if (otpRecord.otpCode !== otp) {
      return res.status(400).json({
        success: false,
        message: 'Incorrect OTP.',
      });
    }

    // 8. Return success if OTP is valid
    return res.status(200).json({
      success: true,
      message: 'OTP verified successfully.',
    });
  } catch (error) {
    console.error('Error in verifyOtp:', error);
    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};

/**
 * @desc    Reset Password
 * @route   POST /api/auth/reset-password
 * @access  Public
 */
const resetPassword = async (req, res) => {
  try {
    const { email, otp, newPassword } = req.body;

    // 1. Validate that email, otp, and newPassword are provided
    if (!email || !otp || !newPassword) {
      return res.status(400).json({
        success: false,
        message: 'Email, OTP, and new password are required',
      });
    }

    // 2. Validate password length
    if (newPassword.length < 6) {
      return res.status(400).json({
        success: false,
        message: 'Password must be at least 6 characters long',
      });
    }

    // 3. Find user
    const user = await User.findOne({ email });

    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'User not found',
      });
    }

    // 4. Find OTP
    const otpRecord = await Otp.findOne({ userId: user._id });

    // 5. Verify OTP exists
    if (!otpRecord) {
      return res.status(400).json({
        success: false,
        message: 'Invalid or expired OTP.',
      });
    }

    // 6. Verify OTP not expired
    if (otpRecord.expiresAt < new Date()) {
      return res.status(400).json({
        success: false,
        message: 'OTP has expired.',
      });
    }

    // 7. Verify OTP matches
    if (otpRecord.otpCode !== otp) {
      return res.status(400).json({
        success: false,
        message: 'Incorrect OTP.',
      });
    }

    // 8. Hash new password using bcryptjs
    const salt = await bcrypt.genSalt(10);
    const hashedPassword = await bcrypt.hash(newPassword, salt);

    // 9. Update user's password
    user.password = hashedPassword;
    await user.save();

    // 10. Delete OTP document after successful reset
    await Otp.deleteMany({ userId: user._id });

    // 11. Return success
    return res.status(200).json({
      success: true,
      message: 'Password reset successfully.',
    });
  } catch (error) {
    console.error('Error in resetPassword:', error);
    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
};

/**
 * @desc    Google Sign-In
 * @route   POST /api/auth/google
 * @access  Public
 */
const googleSignIn = async (req, res) => {
  try {
    const { idToken } = req.body;

    if (!idToken) {
      return res.status(400).json({
        success: false,
        message: 'Google ID token is required',
      });
    }

    // Verify the token
    const ticket = await googleClient.verifyIdToken({
      idToken,
      audience: process.env.GOOGLE_CLIENT_ID,
    });
    const payload = ticket.getPayload();

    const { email, name, picture, sub } = payload;

    // Check if user exists
    let user = await User.findOne({ email });

    if (user) {
      // User exists, update Google info if missing
      user.googleId = sub;
      if (!user.profilePicture && picture) user.profilePicture = picture;
      if (user.authProvider !== 'google') user.authProvider = 'google';
      user.lastLogin = Date.now();
      user.isVerified = true;
      await user.save();
    } else {
      // User doesn't exist, create new
      user = await User.create({
        fullName: name,
        email,
        googleId: sub,
        profilePicture: picture,
        authProvider: 'google',
        isVerified: true,
      });
    }

    // Generate JWT
    const jwtPayload = {
      id: user._id,
      email: user.email,
      role: user.role,
    };

    const token = jwt.sign(jwtPayload, process.env.JWT_SECRET, {
      expiresIn: '7d',
    });

    return res.status(200).json({
      success: true,
      message: 'Google Sign-In successful',
      token,
      user: {
        _id: user._id,
        fullName: user.fullName,
        email: user.email,
        role: user.role,
        profilePicture: user.profilePicture,
      },
    });
  } catch (error) {
    console.error('Error in googleSignIn:', error);
    return res.status(500).json({
      success: false,
      message: 'Failed to authenticate with Google',
    });
  }
};

module.exports = {
  registerUser,
  loginUser,
  getUserProfile,
  forgotPassword,
  verifyOtp,
  resetPassword,
  googleSignIn,
};
