const express = require('express');
const { protect } = require('../middleware/authMiddleware');
const { searchPaymentPlaces } = require('../services/paymentPlacesService');
const PaymentPlaceCache = require('../models/PaymentPlaceCache');

const router = express.Router();
const categories = new Set(['All', 'Electricity', 'Gas', 'Water', 'Internet', 'Mobile', 'Education Fee']);
const requests = new Map();
const placeCache = new Map();
router.use(protect);

router.get('/', async (req, res) => {
  const latitude = Number(req.query.latitude);
  const longitude = Number(req.query.longitude);
  const category = req.query.category || 'All';
  if (typeof req.query.latitude !== 'string' || !req.query.latitude.trim() ||
      typeof req.query.longitude !== 'string' || !req.query.longitude.trim() ||
      !Number.isFinite(latitude) || latitude < -90 || latitude > 90 ||
      !Number.isFinite(longitude) || longitude < -180 || longitude > 180 ||
      !categories.has(category)) {
    return res.status(400).json({ success: false, message: 'Choose a valid location and bill type.' });
  }
  const userId = String(req.user._id);
  const now = Date.now();
  for (const [id, value] of requests) {
    if (now - value.started > 60000) requests.delete(id);
  }
  const previous = requests.get(userId);
  const count = previous && now - previous.started < 60000 ? previous.count + 1 : 1;
  requests.set(userId, { started: previous && count > 1 ? previous.started : now, count });
  if (count > 8) {
    return res.status(429).json({ success: false, message: 'Please wait a moment before refreshing payment locations.' });
  }
  try {
    // Nearby searches share one community API request for five minutes.
    const key = `${latitude.toFixed(2)},${longitude.toFixed(2)}`;
    const cached = placeCache.get(key);
    const query = cached && now - cached.started < 300000
      ? cached.query
      : searchPaymentPlaces({ latitude, longitude }).then(places => ({ places, fetchedAt: new Date() }));
    if (query !== cached?.query) {
      placeCache.set(key, { started: now, query });
      if (placeCache.size > 200) placeCache.delete(placeCache.keys().next().value);
    }
    const { places, fetchedAt } = await query;
    try {
      await PaymentPlaceCache.findOneAndUpdate({ area: key }, { places, fetchedAt }, { upsert: true });
    } catch (_) {
      // Live results can still be shown if saving the cache fails.
    }
    res.set('Cache-Control', 'no-store');
    res.json({ success: true, data: { places, fetchedAt, cached: false } });
  } catch (error) {
    const key = `${latitude.toFixed(2)},${longitude.toFixed(2)}`;
    placeCache.delete(key);
    try {
      const saved = await PaymentPlaceCache.findOne({ area: key, fetchedAt: { $gte: new Date(now - 86400000) } }).lean();
      if (saved) {
        res.set('Cache-Control', 'no-store');
        return res.json({ success: true, data: { places: saved.places, fetchedAt: saved.fetchedAt, cached: true } });
      }
    } catch (_) {
      // Report the same temporary failure if the database is unavailable.
    }
    console.warn('Payment place lookup failed:', error.cause?.code || error.message);
    res.status(502).json({ success: false, message: 'Payment locations are temporarily unavailable.' });
  }
});

module.exports = router;
