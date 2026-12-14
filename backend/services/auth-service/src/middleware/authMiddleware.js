const jwt = require('jsonwebtoken');
const User = require('../models/User');

class AuthMiddleware {
  constructor({ jwtLibrary = jwt, UserModel = User, environment = process.env } = {}) {
    this.jwt = jwtLibrary;
    this.User = UserModel;
    this.environment = environment;
  }

  protectRequest(reportDependencyFailures = false) {
    return async (req, res, next) => {
      let token;

      if (reportDependencyFailures && !this.environment.JWT_SECRET) {
        return res.status(503).json({ success: false, message: 'Auth is temporarily unavailable.' });
      }

      if (req.headers.authorization && req.headers.authorization.startsWith('Bearer')) {
        try {
          token = req.headers.authorization.split(' ')[1];
          const decoded = this.jwt.verify(token, this.environment.JWT_SECRET);
          req.user = await this.User.findById(decoded.id).select('-password');

          if (!req.user) {
            return res.status(401).json({ success: false, message: 'Invalid or expired token.' });
          }

          next();
        } catch (error) {
          if (reportDependencyFailures && !(
            error instanceof this.jwt.JsonWebTokenError || error.name === 'CastError'
          )) {
            return res.status(503).json({ success: false, message: 'Auth is temporarily unavailable.' });
          }
          console.error('Error in auth middleware:', error);
          return res.status(401).json({ success: false, message: 'Invalid or expired token.' });
        }
      }

      if (!token) {
        return res.status(401).json({ success: false, message: 'Access denied. No token provided.' });
      }
    };
  }
}

const authMiddleware = new AuthMiddleware();

module.exports = {
  protect: authMiddleware.protectRequest(),
  protectSession: authMiddleware.protectRequest(true),
  AuthMiddleware,
  authMiddleware,
};
