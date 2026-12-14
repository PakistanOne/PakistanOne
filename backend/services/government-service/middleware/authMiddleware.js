const jwt = require('jsonwebtoken');

class AuthMiddleware {
  constructor(tokenLibrary = jwt, environment = process.env) {
    this.jwt = tokenLibrary;
    this.environment = environment;
  }

  protect(req, res, next) {
    const match = /^Bearer\s+(\S+)$/i.exec(req.headers.authorization || '');
    if (!match) return res.status(401).json({ success: false, message: 'A Bearer token is required.' });
    if (!this.environment.JWT_SECRET) {
      return res.status(500).json({ success: false, message: 'Authentication is not configured.' });
    }
    try {
      const decoded = this.jwt.verify(match[1], this.environment.JWT_SECRET, { algorithms: ['HS256'] });
      if (typeof decoded.id !== 'string' || !decoded.id.trim()) throw new Error('Missing user ID');
      req.user = { userId: decoded.id };
    } catch {
      return res.status(401).json({ success: false, message: 'Invalid or expired token.' });
    }
    return next();
  }
}

const authMiddleware = new AuthMiddleware();
module.exports = {
  AuthMiddleware,
  authMiddleware,
  protect: authMiddleware.protect.bind(authMiddleware),
};
