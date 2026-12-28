const mongoose = require('mongoose');
const Mosque = require('../models/Mosque');
const MosqueManager = require('../models/MosqueManager');

const approved = { status: 'approved', isActive: true };
const ranking = { averageRating: -1, ratingCount: -1, createdAt: 1, _id: 1 };
const publicFields = 'name affiliation reason livesNearby averageRating ratingCount mosque';
const userId = req => req.user.id || req.user._id;

function route(handler) {
  return async (req, res) => {
    try {
      for (const id of Object.values(req.params)) {
        if (!mongoose.isValidObjectId(id)) {
          return res.status(400).json({ success: false, message: 'Invalid mosque or manager ID.' });
        }
      }
      await handler(req, res);
    } catch (error) {
      if (error instanceof RangeError) {
        return res.status(400).json({ success: false, message: error.message });
      }
      if (error.code === 11000) {
        return res.status(409).json({ success: false, message: 'You are already registered as a manager for this mosque.' });
      }
      console.error('Mosque manager request failed:', error.name);
      res.status(500).json({ success: false, message: 'Unable to complete the manager request.' });
    }
  };
}

function send(res, data, status = 200) {
  res.set('Cache-Control', 'no-store');
  return res.status(status).json({ success: true, data });
}

function missing(res) {
  return res.status(404).json({ success: false, message: 'Mosque or manager application not found.' });
}

function managerProfile(body) {
  const profile = {};
  for (const [field, limit] of Object.entries({ name: 80, affiliation: 150, reason: 500 })) {
    const value = body[field];
    if (typeof value !== 'string' || !value.trim() || value.trim().length > limit) {
      throw new RangeError(`Enter a valid ${field} (up to ${limit} characters).`);
    }
    profile[field] = value.trim();
  }
  if (typeof body.livesNearby !== 'boolean') {
    throw new RangeError('Indicate whether you live near the mosque.');
  }
  profile.livesNearby = body.livesNearby;
  return profile;
}

const registerAsManager = route(async (req, res) => {
  const { mosqueId } = req.params;
  const profile = managerProfile(req.body);
  if (!await Mosque.exists({ _id: mosqueId, isActive: true })) return missing(res);
  const identity = { mosque: mosqueId, user: userId(req) };
  const application = await MosqueManager.findOneAndUpdate({
    ...identity,
    adminRemovedAt: { $exists: false },
    $or: [{ isActive: false }, { status: { $ne: 'approved' } }, { name: { $exists: false } }]
  }, {
    $set: { ...profile, status: 'approved', isActive: true },
    $unset: { withdrawnAt: 1 }
  }, { new: true });
  if (application) return send(res, application);
  const existing = await MosqueManager.findOne(identity).lean();
  if (existing?.adminRemovedAt) {
    return res.status(403).json({ success: false, message: 'An administrator removed this manager registration.' });
  }
  if (existing?.isActive && existing.status === 'approved') return send(res, existing);
  try {
    return send(res, await MosqueManager.create({ ...identity, ...profile, status: 'approved' }), 201);
  } catch (error) {
    if (error.code !== 11000) throw error;
    const registered = await MosqueManager.findOne(identity).lean();
    if (registered?.adminRemovedAt) {
      return res.status(403).json({ success: false, message: 'An administrator removed this manager registration.' });
    }
    if (!registered?.isActive || registered.status !== 'approved') throw error;
    return send(res, registered);
  }
});

const getMosqueManagers = route(async (req, res) => {
  const mosque = await Mosque.findOne({ _id: req.params.mosqueId, isActive: true }).select('name').lean();
  if (!mosque) return missing(res);
  const managers = await MosqueManager.find({ mosque: mosque._id, ...approved })
    .select(`${publicFields}${req.user ? ' user' : ''}`).sort(ranking).lean();
  const directory = managers.map(({ user, ...manager }) => ({
    ...manager, isMe: Boolean(req.user && String(user) === String(userId(req)))
  }));
  return send(res, [
    ...directory.filter(manager => manager.isMe),
    ...directory.filter(manager => !manager.isMe),
  ]);
});

const getManagerById = route(async (req, res) => {
  const manager = await MosqueManager.findOne({ _id: req.params.managerId, ...approved })
    .select(publicFields).populate('mosque', 'name').lean();
  return manager ? send(res, manager) : missing(res);
});

const getMyMosqueManager = route(async (req, res) => {
  if (!await Mosque.exists({ _id: req.params.mosqueId, isActive: true })) return missing(res);
  const manager = await MosqueManager.findOne({
    mosque: req.params.mosqueId, user: userId(req), isActive: true
  }).lean();
  return send(res, manager);
});

const updateMyMosqueManager = route(async (req, res) => {
  const profile = managerProfile(req.body);
  const manager = await MosqueManager.findOneAndUpdate({
    mosque: req.params.mosqueId, user: userId(req), ...approved
  }, { $set: profile }, { new: true, runValidators: true });
  return manager ? send(res, manager) : missing(res);
});

const getMyManagerStatus = route(async (req, res) => {
  const registrations = await MosqueManager.find({ user: userId(req), isActive: true })
    .populate('mosque', 'name').sort({ updatedAt: -1 }).lean();
  return send(res, {
    registrations,
    isManager: registrations.some(item => item.status === 'approved')
  });
});

const withdraw = route(async (req, res) => {
  const manager = await MosqueManager.findOneAndUpdate({
    _id: req.params.managerId, user: userId(req), isActive: true
  }, { isActive: false, withdrawnAt: new Date() }, { new: true });
  return manager ? send(res, manager) : missing(res);
});

module.exports = {
  getMyManagerStatus, registerAsManager, getMyMosqueManager, getMosqueManagers,
  getManagerById, updateMyMosqueManager, withdraw, approved, ranking
};
