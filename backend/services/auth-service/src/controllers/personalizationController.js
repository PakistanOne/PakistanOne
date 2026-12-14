const UserPersonalization = require('../models/UserPersonalization');
const ServiceRequest = require('../models/ServiceRequest');

class PersonalizationController {
  constructor({
    UserPersonalizationModel = UserPersonalization,
    ServiceRequestModel = ServiceRequest,
  } = {}) {
    this.UserPersonalization = UserPersonalizationModel;
    this.ServiceRequest = ServiceRequestModel;
    this.getPersonalization = this.getPersonalization.bind(this);
    this.addRecentService = this.addRecentService.bind(this);
    this.saveService = this.saveService.bind(this);
    this.submitServiceRequest = this.submitServiceRequest.bind(this);
  }

  text(value, max) {
    return typeof value === 'string' ? value.trim().slice(0, max) : '';
  }

  shortcutFrom(body, { saved = false } = {}) {
    const shortcut = {
      key: this.text(body.key, 160),
      module: this.text(body.module, 80),
      title: this.text(body.title, 120),
      subtitle: this.text(body.subtitle, 160),
      kind: this.text(body.kind, 60),
      targetId: this.text(body.targetId, 180),
      iconKey: this.text(body.iconKey, 40) || 'service',
      lastOpenedAt: new Date(),
    };
    if (saved) shortcut.savedAt = new Date();
    return shortcut;
  }

  validShortcut(shortcut) {
    return shortcut.key &&
      shortcut.module &&
      shortcut.title &&
      shortcut.kind &&
      shortcut.targetId;
  }

  async getOrCreate(userId) {
    return this.UserPersonalization.findOneAndUpdate(
      { userId },
      { $setOnInsert: { userId, recentServices: [], savedServices: [] } },
      { new: true, upsert: true, setDefaultsOnInsert: true }
    );
  }

  async getPersonalization(req, res) {
    try {
      const record = await this.getOrCreate(req.user._id);
      return res.json({
        success: true,
        data: {
          recentServices: record.recentServices,
          savedServices: record.savedServices,
        },
      });
    } catch (error) {
      console.error('Get personalization failed:', error.message);
      return res.status(500).json({ success: false, message: 'Could not load your shortcuts.' });
    }
  }

  async addRecentService(req, res) {
    const shortcut = this.shortcutFrom(req.body);
    if (!this.validShortcut(shortcut)) {
      return res.status(400).json({ success: false, message: 'Service shortcut details are incomplete.' });
    }
    try {
      const record = await this.getOrCreate(req.user._id);
      record.recentServices = [
        shortcut,
        ...record.recentServices.filter((item) => item.key !== shortcut.key),
      ].slice(0, 12);
      await record.save();
      return res.json({ success: true, data: record.recentServices });
    } catch (error) {
      console.error('Add recent service failed:', error.message);
      return res.status(500).json({ success: false, message: 'Could not update Quick Access.' });
    }
  }

  async saveService(req, res) {
    const shortcut = this.shortcutFrom(req.body, { saved: true });
    if (!this.validShortcut(shortcut)) {
      return res.status(400).json({ success: false, message: 'Service shortcut details are incomplete.' });
    }
    try {
      const record = await this.getOrCreate(req.user._id);
      record.savedServices = [
        shortcut,
        ...record.savedServices.filter((item) => item.key !== shortcut.key),
      ].slice(0, 100);
      await record.save();
      return res.json({ success: true, data: record.savedServices });
    } catch (error) {
      console.error('Save service failed:', error.message);
      return res.status(500).json({ success: false, message: 'Could not save this service.' });
    }
  }

  removeShortcut(field) {
    return async (req, res) => {
      const key = this.text(req.params.key, 160);
      if (!key) return res.status(400).json({ success: false, message: 'Service key is required.' });
      try {
        const record = await this.getOrCreate(req.user._id);
        record[field] = record[field].filter((item) => item.key !== key);
        await record.save();
        return res.json({ success: true, data: record[field] });
      } catch (error) {
        console.error('Remove shortcut failed:', error.message);
        return res.status(500).json({ success: false, message: 'Could not remove this service.' });
      }
    };
  }

  async submitServiceRequest(req, res) {
    const title = this.text(req.body.title, 120);
    const category = this.text(req.body.category, 60);
    const description = this.text(req.body.description, 1500);
    if (!title || !category || description.length < 10) {
      return res.status(400).json({
        success: false,
        message: 'Add a service name, category and a short description.',
      });
    }
    const allowedPriorities = ['Nice to have', 'Important', 'Urgent'];
    const features = Array.isArray(req.body.features)
      ? req.body.features.map((item) => this.text(item, 80)).filter(Boolean).slice(0, 12)
      : [];
    try {
      const request = await this.ServiceRequest.create({
        userId: req.user._id,
        title,
        category,
        description,
        audience: this.text(req.body.audience, 80) || 'Everyone',
        features,
        priority: allowedPriorities.includes(req.body.priority) ? req.body.priority : 'Important',
        location: this.text(req.body.location, 120),
        notes: this.text(req.body.notes, 1000),
        mayContact: req.body.mayContact === true,
      });
      return res.status(201).json({
        success: true,
        message: 'Thank you. Your service idea has been submitted.',
        data: { id: request._id, status: request.status, createdAt: request.createdAt },
      });
    } catch (error) {
      console.error('Submit service request failed:', error.message);
      return res.status(500).json({ success: false, message: 'Could not submit your idea right now.' });
    }
  }
}

const personalizationController = new PersonalizationController();

module.exports = {
  getPersonalization: personalizationController.getPersonalization,
  addRecentService: personalizationController.addRecentService,
  saveService: personalizationController.saveService,
  removeRecentService: personalizationController.removeShortcut('recentServices'),
  removeSavedService: personalizationController.removeShortcut('savedServices'),
  submitServiceRequest: personalizationController.submitServiceRequest,
  PersonalizationController,
  personalizationController,
};
