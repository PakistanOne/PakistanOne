const UserPersonalization = require('../models/UserPersonalization');
const ServiceRequest = require('../models/ServiceRequest');

const text = (value, max) =>
  typeof value === 'string' ? value.trim().slice(0, max) : '';

const shortcutFrom = (body, { saved = false } = {}) => {
  const shortcut = {
    key: text(body.key, 160),
    module: text(body.module, 80),
    title: text(body.title, 120),
    subtitle: text(body.subtitle, 160),
    kind: text(body.kind, 60),
    targetId: text(body.targetId, 180),
    iconKey: text(body.iconKey, 40) || 'service',
    lastOpenedAt: new Date(),
  };
  if (saved) shortcut.savedAt = new Date();
  return shortcut;
};

const validShortcut = (shortcut) =>
  shortcut.key &&
  shortcut.module &&
  shortcut.title &&
  shortcut.kind &&
  shortcut.targetId;

const getOrCreate = async (userId) =>
  UserPersonalization.findOneAndUpdate(
    { userId },
    { $setOnInsert: { userId, recentServices: [], savedServices: [] } },
    { new: true, upsert: true, setDefaultsOnInsert: true }
  );

const getPersonalization = async (req, res) => {
  try {
    const record = await getOrCreate(req.user._id);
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
};

const addRecentService = async (req, res) => {
  const shortcut = shortcutFrom(req.body);
  if (!validShortcut(shortcut)) {
    return res.status(400).json({ success: false, message: 'Service shortcut details are incomplete.' });
  }
  try {
    const record = await getOrCreate(req.user._id);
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
};

const saveService = async (req, res) => {
  const shortcut = shortcutFrom(req.body, { saved: true });
  if (!validShortcut(shortcut)) {
    return res.status(400).json({ success: false, message: 'Service shortcut details are incomplete.' });
  }
  try {
    const record = await getOrCreate(req.user._id);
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
};

const removeShortcut = (field) => async (req, res) => {
  const key = text(req.params.key, 160);
  if (!key) return res.status(400).json({ success: false, message: 'Service key is required.' });
  try {
    const record = await getOrCreate(req.user._id);
    record[field] = record[field].filter((item) => item.key !== key);
    await record.save();
    return res.json({ success: true, data: record[field] });
  } catch (error) {
    console.error('Remove shortcut failed:', error.message);
    return res.status(500).json({ success: false, message: 'Could not remove this service.' });
  }
};

const submitServiceRequest = async (req, res) => {
  const title = text(req.body.title, 120);
  const category = text(req.body.category, 60);
  const description = text(req.body.description, 1500);
  if (!title || !category || description.length < 10) {
    return res.status(400).json({
      success: false,
      message: 'Add a service name, category and a short description.',
    });
  }
  const allowedPriorities = ['Nice to have', 'Important', 'Urgent'];
  const features = Array.isArray(req.body.features)
    ? req.body.features.map((item) => text(item, 80)).filter(Boolean).slice(0, 12)
    : [];
  try {
    const request = await ServiceRequest.create({
      userId: req.user._id,
      title,
      category,
      description,
      audience: text(req.body.audience, 80) || 'Everyone',
      features,
      priority: allowedPriorities.includes(req.body.priority) ? req.body.priority : 'Important',
      location: text(req.body.location, 120),
      notes: text(req.body.notes, 1000),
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
};

module.exports = {
  getPersonalization,
  addRecentService,
  saveService,
  removeRecentService: removeShortcut('recentServices'),
  removeSavedService: removeShortcut('savedServices'),
  submitServiceRequest,
};
