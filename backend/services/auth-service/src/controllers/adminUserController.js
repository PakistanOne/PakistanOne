const { Types } = require('mongoose');
const User = require('../models/User');

class AdminUserController {
  constructor({ UserModel = User, objectIdType = Types.ObjectId } = {}) {
    this.User = UserModel;
    this.ObjectId = objectIdType;
    this.listUsers = this.listUsers.bind(this);
  }

  async listUsers(req, res) {
    res.set('Cache-Control', 'no-store');
    if (req.user.role !== 'admin') {
      return res.status(403).json({ success: false, code: 'ADMIN_REQUIRED', message: 'Admin access is required.' });
    }
    const { cursor } = req.query;
    const limit = Number(req.query.limit ?? 20);
    if (!Number.isInteger(limit) || limit < 1 || limit > 50 ||
        (cursor !== undefined && (typeof cursor !== 'string' || !/^[a-f0-9]{24}$/i.test(cursor)))) {
      return res.status(400).json({ success: false, message: 'Invalid page size or cursor.' });
    }
    const filter = cursor === undefined ? {} : { _id: { $lt: new this.ObjectId(cursor) } };
    try {
      const users = await this.User.find(filter).select('fullName role createdAt').sort({ _id: -1 }).limit(limit + 1).lean();
      const data = users.slice(0, limit).map(user => ({
        id: String(user._id), fullName: user.fullName, role: user.role, createdAt: user.createdAt,
      }));
      return res.json({ success: true, data, nextCursor: users.length > limit ? data.at(-1).id : null });
    } catch (error) {
      console.error('Admin user directory failed:', error.name);
      return res.status(503).json({ success: false, message: 'User directory is temporarily unavailable.' });
    }
  }
}

const adminUserController = new AdminUserController();

module.exports = {
  listUsers: adminUserController.listUsers,
  AdminUserController,
  adminUserController,
};
