const express = require('express');
const { Types } = require('mongoose');
const Preferences = require('../models/AlertPreferences');
const Device = require('../models/AlertDevice');
const action = require('../middleware/accountAction');
const { invalid } = require('../services/announcementRules');
const { ServiceError } = require('../../../../shared/authSession');

class PreferencesRoutes {
  Preferences = Preferences;
  Device = Device;
  action = action;
  router = express.Router();
  locationLifetimeMs = 24 * 60 * 60 * 1000;
  clearNearby = { nearbyLocation: 1, nearbyExpiresAt: 1 };

  constructor() {
    this.router.get('/preferences', this.action(this.getPreferences.bind(this)));
    this.router.patch('/preferences', this.action(this.updatePreferences.bind(this)));
    this.router.put('/preferences/history', this.action(this.setHistoryPreference.bind(this)));
    this.router.post('/preferences/places', this.action(this.savePlace.bind(this)));
    this.router.delete('/preferences/places/:id', this.action(this.removePlace.bind(this)));
    this.router.put('/devices', this.action(this.registerDevice.bind(this)));
    this.router.delete('/devices', this.action(this.removeDevice.bind(this)));
  }

  preferenceView(row) {
    return ({
      pushEnabled: row?.pushEnabled ?? false,
      locationEnabled: row?.locationEnabled ?? true,
      historyHiddenBefore: row?.historyHiddenBefore ?? null,
      places: row?.places ?? [],
    });
  }

  tokenFrom(req) {
    const token = req.body?.token;
    if (typeof token !== 'string' || !/^[A-Za-z0-9_.:-]{20,512}$/.test(token)) {
      throw invalid('A valid device token is required.');
    }
    return token;
  }

  async getPreferences(_req, account) {
    return ({ data: this.preferenceView(await this.Preferences.findById(account.id)) });
  }

  async updatePreferences(req, account) {
    const { pushEnabled, locationEnabled } = req.body ?? {};
    if ((pushEnabled === undefined && locationEnabled === undefined) ||
        [pushEnabled, locationEnabled].some(value => value !== undefined && typeof value !== 'boolean')) {
      throw invalid('Provide boolean notification or location preferences.');
    }
    const updates = {
      ...(pushEnabled !== undefined && { pushEnabled }),
      ...(locationEnabled !== undefined && { locationEnabled }),
    };
    const row = await this.Preferences.findByIdAndUpdate(account.id, { $set: updates }, { upsert: true, returnDocument: 'after' });
    if (pushEnabled === false || locationEnabled === false) {
      await this.Device.updateMany({ ownerId: account.id }, { $unset: this.clearNearby });
    }
    return { data: this.preferenceView(row) };
  }

  async setHistoryPreference(req, account) {
    const hidden = req.body?.hidden;
    if (typeof hidden !== 'boolean') throw invalid('Choose whether to hide earlier activity.');
    const update = hidden ? { $set: { historyHiddenBefore: new Date() } } : { $unset: { historyHiddenBefore: 1 } };
    const row = await this.Preferences.findByIdAndUpdate(account.id, update, { upsert: true, returnDocument: 'after' });
    return { data: this.preferenceView(row) };
  }

  async savePlace(req, account) {
    const { label, latitude, longitude } = req.body ?? {};
    if (typeof label !== 'string' || !label.trim() || label.trim().length > 80 ||
        !Number.isFinite(latitude) || Math.abs(latitude) > 90 ||
        !Number.isFinite(longitude) || Math.abs(longitude) > 180) throw invalid('Provide a place name and valid coordinates.');
    await this.Preferences.updateOne({ _id: account.id }, { $setOnInsert: { places: [] } }, { upsert: true });
    const row = await this.Preferences.findOneAndUpdate({ _id: account.id, 'places.19': { $exists: false } },
      { $push: { places: { label: label.trim(), latitude, longitude } } }, { returnDocument: 'after' });
    if (!row) throw new ServiceError(409, 'PLACE_LIMIT', 'You can save up to 20 places.');
    return { data: this.preferenceView(row), created: true };
  }

  async removePlace(req, account) {
    if (!/^[a-f0-9]{24}$/i.test(req.params.id)) throw invalid('Invalid saved place ID.');
    const row = await this.Preferences.findByIdAndUpdate(account.id,
      { $pull: { places: { _id: new Types.ObjectId(req.params.id) } } }, { returnDocument: 'after' });
    return { data: this.preferenceView(row) };
  }

  async registerDevice(req, account) {
    const token = this.tokenFrom(req);
    const opts = await this.Preferences.findById(account.id);
    const location = req.body?.location;
    const { latitude, longitude } = location ?? {};
    if (location != null && (!Number.isFinite(latitude) || Math.abs(latitude) > 90 ||
        !Number.isFinite(longitude) || Math.abs(longitude) > 180)) {
      throw invalid('Provide valid coordinates for nearby notifications.');
    }
    const useLocation = location != null && opts?.pushEnabled && opts.locationEnabled;
    const update = { $set: { ownerId: account.id } };
    if (useLocation) {
      Object.assign(update.$set, {
        nearbyLocation: { type: 'Point', coordinates: [longitude, latitude] },
        nearbyExpiresAt: new Date(Date.now() + this.locationLifetimeMs),
      });
    } else {
      update.$unset = this.clearNearby;
    }
    await this.Device.updateOne({ _id: token }, update, { upsert: true });
    if (useLocation && !await this.Preferences.exists({ _id: account.id, locationEnabled: true })) {
      await this.Device.updateOne({ _id: token, ownerId: account.id }, { $unset: this.clearNearby });
    }
    return { data: { registered: true } };
  }

  async removeDevice(req, account) {
    await this.Device.deleteOne({ _id: this.tokenFrom(req), ownerId: account.id });
    return { data: { registered: false } };
  }
}

const instance = new PreferencesRoutes();

module.exports = instance.router;
