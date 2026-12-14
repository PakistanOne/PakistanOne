const User = require('../models/User');
const Otp = require('../models/Otp');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { OAuth2Client } = require('google-auth-library');

class AuthController {
  constructor({
    UserModel = User,
    OtpModel = Otp,
    bcryptLibrary = bcrypt,
    jwtLibrary = jwt,
    googleClient = new OAuth2Client(),
    environment = process.env,
  } = {}) {
    this.User = UserModel;
    this.Otp = OtpModel;
    this.bcrypt = bcryptLibrary;
    this.jwt = jwtLibrary;
    this.googleClient = googleClient;
    this.environment = environment;
    this.googleLogin = this.googleLogin.bind(this);
    this.registerUser = this.registerUser.bind(this);
    this.loginUser = this.loginUser.bind(this);
    this.getUserProfile = this.getUserProfile.bind(this);
    this.forgotPassword = this.forgotPassword.bind(this);
    this.verifyOtp = this.verifyOtp.bind(this);
    this.resetPassword = this.resetPassword.bind(this);
  }

async googleLogin(req, res) {
  if (typeof req.body.idToken !== 'string' || !req.body.idToken) {
    return res.status(400).json({ message: 'Google ID token is required.' });
  }
  if (!this.environment.GOOGLE_CLIENT_ID) {
    return res.status(503).json({ message: 'Google sign-in is not configured.' });
  }
  let payload;
  try {
    const ticket = await this.googleClient.verifyIdToken({
      idToken: req.body.idToken,
      audience: this.environment.GOOGLE_CLIENT_ID,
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
    let user = await this.User.findOne({ googleId: payload.sub });
    if (!user) {
      user = await this.User.findOne({ email: payload.email.toLowerCase() });
      if (user && (user.googleId || !(payload.email.endsWith('@gmail.com') || payload.hd))) {
        return res.status(409).json({ message: 'Please sign in with your password to this existing account.' });
      }
      if (!user) user = new this.User({ fullName: payload.name || payload.email, email: payload.email });
      user.googleId = payload.sub;
    }
    user.lastLogin = Date.now();
    await user.save();
    const token = this.jwt.sign({ id: user._id, email: user.email, role: user.role }, this.environment.JWT_SECRET, { expiresIn: '7d' });
    return res.json({ success: true, token, user: { _id: user._id, fullName: user.fullName, email: user.email, role: user.role } });
  } catch (error) {
    console.error('Google login failed:', error.message);
    return res.status(500).json({ message: 'Unable to complete Google sign-in.' });
  }
}

/**
 * @desc    Register a new user
 * @route   POST /api/auth/register
 * @access  Public
 */
async registerUser(req, res) {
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
    const userExists = await this.User.findOne({ email });

    if (userExists) {
      return res.status(400).json({
        success: false,
        message: 'User already exists',
      });
    }

    // 4. Hash password using bcryptjs
    const salt = await this.bcrypt.genSalt(10);
    const hashedPassword = await this.bcrypt.hash(password, salt);

    // 5. Create new user in MongoDB
    const user = await this.User.create({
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
}

/**
 * @desc    Login user & get token
 * @route   POST /api/auth/login
 * @access  Public
 */
async loginUser(req, res) {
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
    const user = await this.User.findOne({ email });

    // 3. If the user does not exist
    if (!user || !user.password) {
      return res.status(401).json({
        success: false,
        message: 'Invalid email or password',
      });
    }

    // 4. Compare the entered password with the hashed password
    const isMatch = await this.bcrypt.compare(password, user.password);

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

    const token = this.jwt.sign(payload, this.environment.JWT_SECRET, {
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
}

/**
 * @desc    Get user profile
 * @route   GET /api/auth/profile
 * @access  Private
 */
async getUserProfile(req, res) {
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
}

/**
 * @desc    Forgot Password (Generate OTP)
 * @route   POST /api/auth/forgot-password
 * @access  Public
 */
async forgotPassword(req, res) {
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
    const user = await this.User.findOne({ email });

    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'User with this email does not exist',
      });
    }

    // 3. Generate a secure 6-digit numeric OTP
    const otpCode = Math.floor(100000 + Math.random() * 900000).toString();

    // 4. Delete any previous OTP records for that user
    await this.Otp.deleteMany({ userId: user._id });

    // 5. Save a new OTP document
    // Expires in 5 minutes
    const expiresAt = new Date(Date.now() + 5 * 60 * 1000);

    await this.Otp.create({
      userId: user._id,
      otpCode,
      expiresAt,
    });

    // 6. Return response (including OTP for development)
    return res.status(200).json({
      success: true,
      message: 'OTP generated successfully.',
      otp: otpCode, // For development purposes ONLY
    });
  } catch (error) {
    console.error('Error in forgotPassword:', error);
    return res.status(500).json({
      success: false,
      message: 'Server error',
    });
  }
}

/**
 * @desc    Verify OTP
 * @route   POST /api/auth/verify-otp
 * @access  Public
 */
async verifyOtp(req, res) {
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
    const user = await this.User.findOne({ email });

    // 3. Return 404 if user does not exist
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'User not found',
      });
    }

    // 4. Find OTP document for that user
    const otpRecord = await this.Otp.findOne({ userId: user._id });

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
}

/**
 * @desc    Reset Password
 * @route   POST /api/auth/reset-password
 * @access  Public
 */
async resetPassword(req, res) {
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
    const user = await this.User.findOne({ email });

    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'User not found',
      });
    }

    // 4. Find OTP
    const otpRecord = await this.Otp.findOne({ userId: user._id });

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
    const salt = await this.bcrypt.genSalt(10);
    const hashedPassword = await this.bcrypt.hash(newPassword, salt);

    // 9. Update user's password
    user.password = hashedPassword;
    await user.save();

    // 10. Delete OTP document after successful reset
    await this.Otp.deleteMany({ userId: user._id });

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
}
}

const authController = new AuthController();

module.exports = {
  googleLogin: authController.googleLogin,
  registerUser: authController.registerUser,
  loginUser: authController.loginUser,
  getUserProfile: authController.getUserProfile,
  forgotPassword: authController.forgotPassword,
  verifyOtp: authController.verifyOtp,
  resetPassword: authController.resetPassword,
  AuthController,
  authController,
};
