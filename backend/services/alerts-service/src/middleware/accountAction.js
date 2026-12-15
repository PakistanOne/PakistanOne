const { readSession, sendAccessError } = require('../../../../shared/authSession');

class AccountMiddleware {
  action(handler, admin = false) {
    return async (req, res) => {
      res.set('Cache-Control', 'no-store');
      try {
        const account = await readSession(req.get('Authorization'));
        if (admin && account.role !== 'admin') {
          return res.status(403).json({ success: false, code: 'ADMIN_REQUIRED', message: 'Admin access is required.' });
        }
        const { created, ...result } = await handler(req, account);
        return res.status(created ? 201 : 200).json({ success: true, ...result });
      } catch (error) {
        return sendAccessError(res, error);
      }
    };
  }
}

const instance = new AccountMiddleware();

module.exports = instance.action.bind(instance);
