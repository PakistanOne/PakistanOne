const jwt = require('jsonwebtoken');

class AuthMiddleware {
  protect(req, res, next) {
    let token;

    // 1. Read the Authorization header. Expected format: Bearer <JWT_TOKEN>
    if (req.headers.authorization && req.headers.authorization.startsWith('Bearer')) {
      try {
        // Get token from header
        token = req.headers.authorization.split(' ')[1];

        // 2. Verify the JWT
        const decoded = jwt.verify(token, process.env.JWT_SECRET);

        // 3. Attach decoded payload to req.user
        // In auth-service, it queries the DB, but here we just need the userId from the token
        req.user = {
          ...decoded,
          userId: decoded.id // mapping 'id' from auth-service to 'userId' for clarity
        };

        return next();
      } catch (error) {
        console.error('Error in identity auth middleware:', error);
        // 4. Invalid or expired token
        return res.status(401).json({
          success: false,
          message: 'Invalid or expired token.',
        });
      }
    }

    // 5. If the token is missing
    if (!token) {
      return res.status(401).json({
        success: false,
        message: 'Access denied. No token provided.',
      });
    }
  }
}

const instance = new AuthMiddleware();

module.exports = {
  protect: instance.protect.bind(instance),
};
