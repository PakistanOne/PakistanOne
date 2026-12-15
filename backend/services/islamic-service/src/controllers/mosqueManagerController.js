const MosqueManagerRepository = require('../repositories/MosqueManagerRepository');
const MosqueRepository = require('../repositories/MosqueRepository');
const { MosqueManager: Manager } = require('../domain/MosqueManager');
const mongoose = require('mongoose');

const Mosque = require('../models/Mosque');

const MosqueManager = require('../models/MosqueManager');

const approved = { status: 'approved', isActive: true };

const ranking = { averageRating: -1, ratingCount: -1, createdAt: 1, _id: 1 };

const publicFields = 'name affiliation reason livesNearby averageRating ratingCount mosque';

class MosqueManagerController {
  constructor({
    mongoose: providedMongoose = mongoose,
    Mosque: providedMosque = new MosqueRepository(Mosque),
    MosqueManager: providedMosqueManager = new MosqueManagerRepository(MosqueManager),
    approved: providedApproved = approved,
    ranking: providedRanking = ranking,
    publicFields: providedPublicFields = publicFields,
  } = {}) {
    this.mongoose = providedMongoose;
    this.Mosque = providedMosque;
    this.MosqueManager = providedMosqueManager;
    this.approved = providedApproved;
    this.ranking = providedRanking;
    this.publicFields = providedPublicFields;
    this.registerAsManager = this.route(this.registerAsManager.bind(this));
    this.getMosqueManagers = this.route(this.getMosqueManagers.bind(this));
    this.getManagerById = this.route(this.getManagerById.bind(this));
    this.getMyMosqueManager = this.route(this.getMyMosqueManager.bind(this));
    this.updateMyMosqueManager = this.route(this.updateMyMosqueManager.bind(this));
    this.getMyManagerStatus = this.route(this.getMyManagerStatus.bind(this));
    this.withdraw = this.route(this.withdraw.bind(this));
  }

  userId(req) {
    return req.user.id || req.user._id;
  }

  route(handler) {
    return async (req, res) => {
      try {
        for (const id of Object.values(req.params)) {
          if (!this.mongoose.isValidObjectId(id)) {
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

  send(res, data, status = 200) {
    res.set('Cache-Control', 'no-store');
    return res.status(status).json({ success: true, data });
  }

  missing(res) {
    return res.status(404).json({ success: false, message: 'Mosque or manager application not found.' });
  }

  async registerAsManager(req, res) {
    const { mosqueId } = req.params;
    const profile = Manager.readProfile(req.body);
    if (!await this.Mosque.exists({ _id: mosqueId, isActive: true })) return this.missing(res);
    const identity = { mosque: mosqueId, user: this.userId(req) };
    const application = await this.MosqueManager.findOneAndUpdate({
      ...identity,
      $or: [{ isActive: false }, { status: { $ne: 'approved' } }, { name: { $exists: false } }]
    }, {
      $set: { ...profile, status: 'approved', isActive: true },
      $unset: { withdrawnAt: 1 }
    }, { new: true });
    if (application) return this.send(res, application);
    const existing = await this.MosqueManager.findOne({ ...identity, ...this.approved }).lean();
    if (existing) return this.send(res, existing);
    try {
      return this.send(res, await this.MosqueManager.create({ ...identity, ...profile, status: 'approved' }), 201);
    } catch (error) {
      if (error.code !== 11000) throw error;
      const registered = await this.MosqueManager.findOne({ ...identity, ...this.approved }).lean();
      if (!registered) throw error;
      return this.send(res, registered);
    }
  }

  async getMosqueManagers(req, res) {
    const mosque = await this.Mosque.findOne({ _id: req.params.mosqueId, isActive: true }).select('name').lean();
    if (!mosque) return this.missing(res);
    const managers = await this.MosqueManager.find({ mosque: mosque._id, ...this.approved })
      .select(`${this.publicFields}${req.user ? ' user' : ''}`).sort(this.ranking).lean();
    const directory = managers.map(({ user, ...manager }) => ({
      ...manager, isMe: Boolean(req.user && String(user) === String(this.userId(req)))
    }));
    return this.send(res, [
      ...directory.filter(manager => manager.isMe),
      ...directory.filter(manager => !manager.isMe),
    ]);
  }

  async getManagerById(req, res) {
    const manager = await this.MosqueManager.findOne({ _id: req.params.managerId, ...this.approved })
      .select(this.publicFields).populate('mosque', 'name').lean();
    return manager ? this.send(res, manager) : this.missing(res);
  }

  async getMyMosqueManager(req, res) {
    if (!await this.Mosque.exists({ _id: req.params.mosqueId, isActive: true })) return this.missing(res);
    const manager = await this.MosqueManager.findOne({
      mosque: req.params.mosqueId, user: this.userId(req), isActive: true
    }).lean();
    return this.send(res, manager);
  }

  async updateMyMosqueManager(req, res) {
    const profile = Manager.readProfile(req.body);
    const manager = await this.MosqueManager.findOneAndUpdate({
      mosque: req.params.mosqueId, user: this.userId(req), ...this.approved
    }, { $set: { ...profile } }, { new: true, runValidators: true });
    return manager ? this.send(res, manager) : this.missing(res);
  }

  async getMyManagerStatus(req, res) {
    const registrations = await this.MosqueManager.find({ user: this.userId(req), isActive: true })
      .populate('mosque', 'name').sort({ updatedAt: -1 }).lean();
    return this.send(res, {
      registrations,
      isManager: registrations.some(item => item.status === 'approved')
    });
  }

  async withdraw(req, res) {
    const manager = await this.MosqueManager.findOneAndUpdate({
      _id: req.params.managerId, user: this.userId(req), isActive: true
    }, { isActive: false, withdrawnAt: new Date() }, { new: true });
    return manager ? this.send(res, manager) : this.missing(res);
  }
}

const instance = new MosqueManagerController();
module.exports = {
  MosqueManagerController,
  instance,
  getMyManagerStatus: instance.getMyManagerStatus.bind(instance),
  registerAsManager: instance.registerAsManager.bind(instance),
  getMyMosqueManager: instance.getMyMosqueManager.bind(instance),
  getMosqueManagers: instance.getMosqueManagers.bind(instance),
  getManagerById: instance.getManagerById.bind(instance),
  updateMyMosqueManager: instance.updateMyMosqueManager.bind(instance),
  withdraw: instance.withdraw.bind(instance),
  approved: instance.approved,
  ranking: instance.ranking,
};
