const { Profile: BloodProfile } = require('../models/BloodRequest');
const express = require('express');
const { Types } = require('mongoose');
const Preferences = require('../models/AlertPreferences');
const Device = require('../models/AlertDevice');
const action = require('../middleware/accountAction');
const { invalid } = require('../services/announcementRules');
const { ServiceError } = require('../../../../shared/authSession');

const router = express.Router();
const locationLifetimeMs = 24 * 60 * 60 * 1000;
const clearNearby = { nearbyLocation: 1, nearbyExpiresAt: 1 };
const preferenceView = row => ({
  pushEnabled: row?.pushEnabled ?? false,
  locationEnabled: row?.locationEnabled ?? true,
  historyHiddenBefore: row?.historyHiddenBefore ?? null,
  places: row?.places ?? [],
});
const tokenFrom = req => {
  const token = req.body?.token;
  if (typeof token !== 'string' || !/^[A-Za-z0-9_.:-]{20,512}$/.test(token)) {
    throw invalid('A valid device token is required.');
  }
  return token;
};

router.get('/preferences', action(async (_req, account) =>
  ({ data: preferenceView(await Preferences.findById(account.id)) })));
router.patch('/preferences', action(async (req, account) => {
  const { pushEnabled, locationEnabled } = req.body ?? {};
  if ((pushEnabled === undefined && locationEnabled === undefined) ||
      [pushEnabled, locationEnabled].some(value => value !== undefined && typeof value !== 'boolean')) {
    throw invalid('Provide boolean notification or location preferences.');
  }
  const updates = {
    ...(pushEnabled !== undefined && { pushEnabled }),
    ...(locationEnabled !== undefined && { locationEnabled }),
  };
  const row = await Preferences.findByIdAndUpdate(account.id, { $set: updates }, { upsert: true, returnDocument: 'after' });
  if (pushEnabled === false && !await wantsBloodPush(account.id)) await Device.deleteMany({ ownerId: account.id });
  else if (locationEnabled === false) {
    await Device.updateMany({ ownerId: account.id }, { $unset: clearNearby });
  }
  return { data: preferenceView(row) };
}));
router.put('/preferences/history', action(async (req, account) => {
  const hidden = req.body?.hidden;
  if (typeof hidden !== 'boolean') throw invalid('Choose whether to hide earlier activity.');
  const update = hidden ? { $set: { historyHiddenBefore: new Date() } } : { $unset: { historyHiddenBefore: 1 } };
  const row = await Preferences.findByIdAndUpdate(account.id, update, { upsert: true, returnDocument: 'after' });
  return { data: preferenceView(row) };
}));
router.post('/preferences/places', action(async (req, account) => {
  const { label, latitude, longitude } = req.body ?? {};
  if (typeof label !== 'string' || !label.trim() || label.trim().length > 80 ||
      !Number.isFinite(latitude) || Math.abs(latitude) > 90 ||
      !Number.isFinite(longitude) || Math.abs(longitude) > 180) throw invalid('Provide a place name and valid coordinates.');
  await Preferences.updateOne({ _id: account.id }, { $setOnInsert: { places: [] } }, { upsert: true });
  const row = await Preferences.findOneAndUpdate({ _id: account.id, 'places.19': { $exists: false } },
    { $push: { places: { label: label.trim(), latitude, longitude } } }, { returnDocument: 'after' });
  if (!row) throw new ServiceError(409, 'PLACE_LIMIT', 'You can save up to 20 places.');
  return { data: preferenceView(row), created: true };
}));
router.delete('/preferences/places/:id', action(async (req, account) => {
  if (!/^[a-f0-9]{24}$/i.test(req.params.id)) throw invalid('Invalid saved place ID.');
  const row = await Preferences.findByIdAndUpdate(account.id,
    { $pull: { places: { _id: new Types.ObjectId(req.params.id) } } }, { returnDocument: 'after' });
  return { data: preferenceView(row) };
}));
const wantsBloodPush = ownerId => BloodProfile.exists({
  _id: ownerId, $or: [{ donorAlerts: true }, { shareAlerts: true }],
});

router.put('/devices', action(async (req, account) => {
  const token = tokenFrom(req);
  const opts = await Preferences.findById(account.id);
  if (!opts?.pushEnabled && !await wantsBloodPush(account.id)) throw new ServiceError(409, 'PUSH_DISABLED', 'Enable push notifications first.');
  const location = req.body?.location;
  const { latitude, longitude } = location ?? {};
  if (location != null && (!Number.isFinite(latitude) || Math.abs(latitude) > 90 ||
      !Number.isFinite(longitude) || Math.abs(longitude) > 180)) {
    throw invalid('Provide valid coordinates for nearby notifications.');
  }
  const useLocation = location != null && opts?.locationEnabled;
  const update = { $set: { ownerId: account.id } };
  if (useLocation) {
    Object.assign(update.$set, {
      nearbyLocation: { type: 'Point', coordinates: [longitude, latitude] },
      nearbyExpiresAt: new Date(Date.now() + locationLifetimeMs),
    });
  } else {
    update.$unset = clearNearby;
  }
  await Device.updateOne({ _id: token }, update, { upsert: true });
  if (!await Preferences.exists({ _id: account.id, pushEnabled: true }) && !await wantsBloodPush(account.id)) {
    await Device.deleteOne({ _id: token, ownerId: account.id });
    throw new ServiceError(409, 'PUSH_DISABLED', 'Enable push notifications first.');
  }
  if (useLocation && !await Preferences.exists({ _id: account.id, locationEnabled: true })) {
    await Device.updateOne({ _id: token, ownerId: account.id }, { $unset: clearNearby });
  }
  return { data: { registered: true } };
}));
router.delete('/devices', action(async (req, account) => {
  await Device.deleteOne({ _id: tokenFrom(req), ownerId: account.id });
  return { data: { registered: false } };
}));

module.exports = router;
