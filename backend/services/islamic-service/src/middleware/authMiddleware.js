const jwt = require('jsonwebtoken');

class AuthMiddleware {
  constructor({ jwt: providedJwt = jwt } = {}) {
    this.jwt = providedJwt;
  }

  protect(req, res, next) {
    try {
      const authHeader = req.headers.authorization;

      // --------------------------------------------------
      // Authorization header must exist and use Bearer
      // --------------------------------------------------
      if (
        !authHeader ||
        !authHeader.startsWith('Bearer ')
      ) {
        return res.status(401).json({
          success: false,
          message: 'Access denied. No token provided.'
        });
      }

      const token = authHeader.split(' ')[1];

      if (!token) {
        return res.status(401).json({
          success: false,
          message: 'Access denied. No token provided.'
        });
      }

      // --------------------------------------------------
      // JWT_SECRET must be configured in Islamic Service
      // --------------------------------------------------
      if (!process.env.JWT_SECRET) {
        console.error(
          'JWT_SECRET is not configured in islamic-service.'
        );

        return res.status(500).json({
          success: false,
          message: 'Authentication is not configured.'
        });
      }

      // --------------------------------------------------
      // Verify token issued by Auth Service
      // --------------------------------------------------
      const decoded = this.jwt.verify(
        token,
        process.env.JWT_SECRET
      );

      // Auth Service JWT contains:
      // id, email and role.
      if (!decoded?.id) {
        return res.status(401).json({
          success: false,
          message: 'Invalid or expired token.'
        });
      }

      // --------------------------------------------------
      // Attach authenticated identity to request
      //
      // Existing Jamaat controllers can now use:
      // req.user.id
      // --------------------------------------------------
      req.user = {
        id: decoded.id,
        email: decoded.email || null,
        role: decoded.role || null
      };

      next();
    } catch (error) {
      // JWT expired, malformed, wrong signature, etc.
      return res.status(401).json({
        success: false,
        message: 'Invalid or expired token.'
      });
    }
  }
}

const instance = new AuthMiddleware();
module.exports = {
  AuthMiddleware,
  instance,
  protect: instance.protect.bind(instance),
};
