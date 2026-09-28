const jwt = require('jsonwebtoken');

const protect = (req, res, next) => {
  const match = /^Bearer\s+(\S+)$/i.exec(req.headers.authorization || '');
  if (!match) return res.status(401).json({ success: false, message: 'A Bearer token is required.' });
  if (!process.env.JWT_SECRET) {
    return res.status(500).json({ success: false, message: 'Authentication is not configured.' });
  }
  try {
    const decoded = jwt.verify(match[1], process.env.JWT_SECRET, { algorithms: ['HS256'] });
    if (typeof decoded.id !== 'string' || !decoded.id.trim()) throw new Error('Missing user ID');
    // Matches auth-service tokens; never trust a caller-supplied userId.
    req.user = { userId: decoded.id };
  } catch {
    return res.status(401).json({ success: false, message: 'Invalid or expired token.' });
  }
  return next();
};

module.exports = { protect };
