const { readSession } = require('../../../../shared/authSession');

class FinanceAuthMiddleware {
  constructor({ sessionReader = readSession } = {}) {
    this.readSession = sessionReader;
    this.protect = this.protect.bind(this);
  }

  async protect(req, res, next) {
    const authorization = req.get('Authorization');
    if (!/^Bearer \S+$/.test(authorization || '')) {
      return res.status(401).json({
        success: false,
        message: 'Access denied. No token provided.',
      });
    }
    try {
      const account = await this.readSession(authorization);
      req.user = { _id: account.id, role: account.role };
      return next();
    } catch (error) {
      if (error.status === 401) {
        return res.status(401).json({
          success: false,
          message: 'Invalid or expired token.',
        });
      }
      return res.status(503).json({
        success: false,
        message: 'Auth is temporarily unavailable.',
      });
    }
  }
}

const financeAuthMiddleware = new FinanceAuthMiddleware();

module.exports = {
  protect: financeAuthMiddleware.protect,
  FinanceAuthMiddleware,
  financeAuthMiddleware,
};
