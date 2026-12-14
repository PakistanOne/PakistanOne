const express = require('express');
const { protect } = require('../middleware/authMiddleware');
const { searchPaymentPlaces } = require('../services/paymentPlacesService');
const PaymentPlaceCache = require('../models/PaymentPlaceCache');

class PaymentPlacesRoutes {
  constructor({
    expressLibrary = express,
    protectMiddleware = protect,
    searchPlaces = searchPaymentPlaces,
    PaymentPlaceCacheModel = PaymentPlaceCache,
  } = {}) {
    this.express = expressLibrary;
    this.protect = protectMiddleware;
    this.searchPaymentPlaces = searchPlaces;
    this.PaymentPlaceCache = PaymentPlaceCacheModel;
    this.categories = new Set(['All', 'Electricity', 'Gas', 'Water', 'Internet', 'Mobile', 'Education Fee']);
    this.requests = new Map();
    this.placeCache = new Map();
    this.getPaymentPlaces = this.getPaymentPlaces.bind(this);
    this.router = this.createRouter();
  }

  createRouter() {
    const router = this.express.Router();
    router.use(this.protect);
    router.get('/', this.getPaymentPlaces);
    return router;
  }

  validSearch(query, latitude, longitude, category) {
    return typeof query.latitude === 'string' && query.latitude.trim() &&
      typeof query.longitude === 'string' && query.longitude.trim() &&
      Number.isFinite(latitude) && latitude >= -90 && latitude <= 90 &&
      Number.isFinite(longitude) && longitude >= -180 && longitude <= 180 &&
      this.categories.has(category);
  }

  recordRequest(userId, now) {
    for (const [id, value] of this.requests) {
      if (now - value.started > 60000) this.requests.delete(id);
    }
    const previous = this.requests.get(userId);
    const count = previous && now - previous.started < 60000 ? previous.count + 1 : 1;
    this.requests.set(userId, { started: previous && count > 1 ? previous.started : now, count });
    return count;
  }

  getSharedQuery(key, latitude, longitude, now) {
    const cached = this.placeCache.get(key);
    const query = cached && now - cached.started < 300000
      ? cached.query
      : this.searchPaymentPlaces({ latitude, longitude }).then(places => ({ places, fetchedAt: new Date() }));
    if (query !== cached?.query) {
      this.placeCache.set(key, { started: now, query });
      if (this.placeCache.size > 200) this.placeCache.delete(this.placeCache.keys().next().value);
    }
    return query;
  }

  async getPaymentPlaces(req, res) {
    const latitude = Number(req.query.latitude);
    const longitude = Number(req.query.longitude);
    const category = req.query.category || 'All';
    if (!this.validSearch(req.query, latitude, longitude, category)) {
      return res.status(400).json({ success: false, message: 'Choose a valid location and bill type.' });
    }
    const userId = String(req.user._id);
    const now = Date.now();
    if (this.recordRequest(userId, now) > 8) {
      return res.status(429).json({ success: false, message: 'Please wait a moment before refreshing payment locations.' });
    }
    const key = `${latitude.toFixed(2)},${longitude.toFixed(2)}`;
    try {
      const { places, fetchedAt } = await this.getSharedQuery(key, latitude, longitude, now);
      try {
        await this.PaymentPlaceCache.findOneAndUpdate({ area: key }, { places, fetchedAt }, { upsert: true });
      } catch (_) {
        // Live results can still be shown if saving the cache fails.
      }
      res.set('Cache-Control', 'no-store');
      return res.json({ success: true, data: { places, fetchedAt, cached: false } });
    } catch (error) {
      this.placeCache.delete(key);
      try {
        const saved = await this.PaymentPlaceCache.findOne({
          area: key,
          fetchedAt: { $gte: new Date(now - 86400000) },
        }).lean();
        if (saved) {
          res.set('Cache-Control', 'no-store');
          return res.json({ success: true, data: { places: saved.places, fetchedAt: saved.fetchedAt, cached: true } });
        }
      } catch (_) {
        // Report the same temporary failure if the database is unavailable.
      }
      console.warn('Payment place lookup failed:', error.cause?.code || error.message);
      return res.status(502).json({ success: false, message: 'Payment locations are temporarily unavailable.' });
    }
  }
}

const paymentPlacesRoutes = new PaymentPlacesRoutes();

module.exports = paymentPlacesRoutes.router;
module.exports.PaymentPlacesRoutes = PaymentPlacesRoutes;
module.exports.paymentPlacesRoutes = paymentPlacesRoutes;
