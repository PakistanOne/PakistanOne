const jwt = require('jsonwebtoken');
const User = require('../models/User');

const protectRequest = (reportDependencyFailures = false) => async (req, res, next) => {
  let token;

  if (reportDependencyFailures && !process.env.JWT_SECRET) {
    return res.status(503).json({ success: false, message: 'Auth is temporarily unavailable.' });
  }

  // 1. Read the Authorization header. Expected format: Bearer <JWT_TOKEN>
  if (req.headers.authorization && req.headers.authorization.startsWith('Bearer')) {
    try {
      // Get token from header
      token = req.headers.authorization.split(' ')[1];

      // 2. Verify the JWT
      const decoded = jwt.verify(token, process.env.JWT_SECRET);

      // 5. If valid, fetch the user and attach to req.user (excluding password)
      req.user = await User.findById(decoded.id).select('-password');

      if (!req.user) {
        return res.status(401).json({
          success: false,
          message: 'Invalid or expired token.',
        });
      }

      next();
    } catch (error) {
      if (reportDependencyFailures && !(
        error instanceof jwt.JsonWebTokenError || error.name === 'CastError'
      )) {
        return res.status(503).json({ success: false, message: 'Auth is temporarily unavailable.' });
      }
      console.error('Error in auth middleware:', error);
      // 4. Invalid or expired token
      return res.status(401).json({
        success: false,
        message: 'Invalid or expired token.',
      });
    }
  }

  // 3. If the token is missing
  if (!token) {
    return res.status(401).json({
      success: false,
      message: 'Access denied. No token provided.',
    });
  }
};

module.exports = {
  protect: protectRequest(),
  protectSession: protectRequest(true),
};
