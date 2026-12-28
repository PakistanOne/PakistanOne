const express = require('express');
const { Types } = require('mongoose');
const { ServiceError } = require('../../../../shared/authSession');
const action = require('../middleware/accountAction');
const { registerModeration, adminOnly } = require('../../../../shared/adminModeration');
const { Profile, BloodRequest, groups, components } = require('../models/BloodRequest');

const router = express.Router();
const hour = 3600000;
const issue = (status, message) => new ServiceError(status, 'BLOOD_REQUEST', message);
const clean = (value, max, label, optional = false) => {
  const text = typeof value === 'string' ? value.trim() : '';
  if ((!optional && !text) || text.length > max) throw issue(400, 'Check ' + label + '.');
  return text;
};
const cityKey = value => value.toLowerCase().replace(/\s+/g, ' ');
const open = now => ({ status: 'open', deadline: { $gt: now } });
const visible = { adminRemovedAt: { $exists: false } };
const history = now => ({ $or: [{ status: { $ne: 'open' } }, { deadline: { $lte: now } }] });
const cancelPush = { donorAfter: 1, widerAfter: 1, shareAfter: 1 };

// This must be registered before the individual DELETE route.
router.delete('/admin/blood-requests/history', adminOnly(async (_req, account) => {
  const now = new Date();
  const result = await BloodRequest.updateMany({ ...visible, ...history(now) }, {
    $set: { adminRemovedAt: now, adminRemovedBy: account.id },
    $unset: cancelPush,
  });
  return { data: { removed: result.modifiedCount } };
}));

registerModeration(router, '/admin/blood-requests', {
  model: BloodRequest,
  filter: visible,
  listFilter: ({ scope }) => {
    if (scope === 'active') return open(new Date());
    if (scope === 'history') return history(new Date());
    if (scope === undefined) return {};
    throw issue(400, 'Choose active requests or history.');
  },
  fields: 'group hospital city status deadline',
  update: (actorId, at) => ({
    $set: { status: 'cancelled', closedAt: at, adminRemovedAt: at, adminRemovedBy: actorId },
    $unset: cancelPush,
  }),
});

function view(row, user, detail = false) {
  const own = row.owner === user;
  const expired = row.status === 'open' && +row.deadline <= Date.now();
  const response = row.offers?.find(offer => offer.owner === user);
  return {
    id: String(row._id), group: row.group, component: row.component, units: row.units,
    hospital: row.hospital, city: row.city, deadline: row.deadline, note: row.note,
    createdAt: row.createdAt, status: expired ? 'expired' : row.status,
    closedAt: expired ? row.deadline : row.closedAt, own,
    responded: Boolean(response), contacted: Boolean(response?.contacted),
    canEscalate: own && row.status === 'open' && !expired && !row.shareRequestedAt &&
      Date.now() - +row.createdAt >= 15 * 60000,
    ...(own && { offerCount: row.offers.length }),
    ...(!own && response && detail && { requesterContact: row.contact }),
    ...(own && detail && {
      contact: row.contact,
      offers: row.offers.map(offer => ({ id: offer.owner, contact: offer.contact,
        offeredAt: offer.offeredAt, contacted: offer.contacted })),
    }),
  };
}

router.get('/blood/profile', action(async (_req, user) => {
  const row = await Profile.findById(user.id).select('group city available donorAlerts shareAlerts -_id').lean();
  return { data: row || {} };
}));

router.put('/blood/profile', action(async (req, user) => {
  const { group = '', available, donorAlerts, shareAlerts } = req.body || {};
  const city = clean(req.body?.city, 80, 'your city', true);
  if ((group !== '' && !groups.includes(group)) || [available, donorAlerts, shareAlerts].some(x => typeof x !== 'boolean')) {
    throw issue(400, 'Choose a valid blood group and alert preferences.');
  }
  if ((donorAlerts || shareAlerts) && !city) throw issue(400, 'Enter your city to receive blood request alerts.');
  if (donorAlerts && !group) throw issue(400, 'Choose your blood group to receive potential donor alerts.');
  await Profile.updateOne({ _id: user.id }, { $set: { group, city, cityKey: cityKey(city), available, donorAlerts, shareAlerts } }, { upsert: true });
  return { data: { group, city, available, donorAlerts, shareAlerts } };
}));

router.get('/blood/requests', action(async (req, user) => {
  const now = new Date();
  const filter = { ...visible };
  switch (req.query.scope || 'active') {
    case 'active': Object.assign(filter, open(now)); break;
    case 'mine': filter.owner = user.id; break;
    case 'responses': filter['offers.owner'] = user.id; break;
    case 'history': filter.$or = [{ status: { $ne: 'open' } }, { deadline: { $lte: now } }]; break;
    default: throw issue(400, 'Choose a valid request list.');
  }
  if (req.query.group) {
    if (!groups.includes(req.query.group)) throw issue(400, 'Choose a valid blood group.');
    filter.group = req.query.group;
  }
  if (req.query.city) filter.cityKey = cityKey(clean(req.query.city, 80, 'city'));
  if (req.query.before) {
    if (!Types.ObjectId.isValid(req.query.before)) throw issue(400, 'Invalid page.');
    filter._id = { $lt: new Types.ObjectId(req.query.before) };
  }
  const rows = await BloodRequest.find(filter).sort({ _id: -1 }).limit(31).lean();
  return { data: rows.slice(0, 30).map(row => view(row, user.id)),
    next: rows.length > 30 ? String(rows[29]._id) : null };
}));

router.post('/blood/requests', action(async (req, user) => {
  const { group, component, units, deadline: due, clientId } = req.body || {};
  if (typeof clientId !== 'string' || !/^\d{10,20}$/.test(clientId)) throw issue(400, 'Invalid request reference.');
  const existing = await BloodRequest.findOne({ owner: user.id, clientId }).lean();
  if (existing?.adminRemovedAt) throw issue(409, 'This request was removed by an administrator.');
  if (existing) return { data: view(existing, user.id) };
  const deadline = new Date(due);
  const remaining = +deadline - Date.now();
  if (!groups.includes(group) || !components.includes(component) || !Number.isInteger(units) || units < 1 || units > 30 ||
      !Number.isFinite(remaining) || remaining < 5 * 60000 || remaining > 7 * 24 * hour) {
    throw issue(400, 'Choose a blood group, 1–30 units, and a deadline from five minutes to seven days ahead.');
  }
  const hospital = clean(req.body.hospital, 150, 'hospital or blood bank');
  const city = clean(req.body.city, 80, 'city');
  const contact = clean(req.body.contact, 120, 'contact method', true);
  const note = clean(req.body.note, 250, 'the coordination note', true);
  if (await BloodRequest.countDocuments({ owner: user.id, createdAt: { $gte: new Date(Date.now() - hour) } }) >= 3) {
    throw issue(429, 'You can publish up to three requests per hour.');
  }
  const values = { group, component, units, hospital, city, cityKey: cityKey(city), contact, note, deadline,
    donorAfter: new Date() };
  const row = await BloodRequest.findOneAndUpdate({ owner: user.id, clientId },
    { $setOnInsert: values }, { upsert: true, returnDocument: 'after' });
  if (row.adminRemovedAt) throw issue(409, 'This request was removed by an administrator.');
  return { created: true, data: view(row, user.id) };
}));

router.param('id', (req, res, next, id) => {
  if (!Types.ObjectId.isValid(id)) return res.status(404).json({ success: false, message: 'Request not found.' });
  next();
});
router.get('/blood/requests/:id/share', action(async (req) => {
  const row = await BloodRequest.findOne({ _id: req.params.id, ...open(new Date()) }).lean();
  if (!row) throw issue(409, 'This request is closed or unavailable.');
  const base = process.env.BLOOD_PUBLIC_BASE_URL?.trim();
  let link;
  if (base) {
    try {
      const url = new URL('/api/alerts/blood/public/' + row._id, base);
      if (url.protocol === 'https:') link = url.href;
    } catch { /* A deployment without a public URL still supports reference sharing. */ }
  }
  return { data: { link, reference: String(row._id) } };
}));

router.get('/blood/public/:id', async (req, res, next) => {
  res.set('Cache-Control', 'no-store');
  try {
    const row = await BloodRequest.findOne({ _id: req.params.id, ...open(new Date()) })
      .select('hospital city group units component deadline').lean();
    if (!row) return res.status(410).type('text').send('This blood request is closed or unavailable.');
    const when = new Intl.DateTimeFormat('en-PK', { timeZone: 'Asia/Karachi', dateStyle: 'medium', timeStyle: 'short' }).format(row.deadline);
    return res.type('text').send([
      'PakistanOne Blood Request', row.hospital + ', ' + row.city,
      row.group + ' · ' + row.units + ' unit(s)' + (row.component === 'Unknown' ? '' : ' · ' + row.component),
      'Needed by ' + when + ' (Pakistan time)',
      'Open Donate Blood in PakistanOne and select Open shared request.',
      'Reference: ' + row._id,
    ].join('\n'));
  } catch (error) { return next(error); }
});

router.get('/blood/requests/:id', action(async (req, user) => {
  const row = await BloodRequest.findById(req.params.id).lean();
  if (!row || row.adminRemovedAt) throw issue(404, 'Request not found.');
  return { data: view(row, user.id, true) };
}));

router.post('/blood/requests/:id/offer', action(async (req, user) => {
  const contact = clean(req.body?.contact, 120, 'your contact method');
  const row = await BloodRequest.findOneAndUpdate({
    _id: req.params.id, owner: { $ne: user.id }, ...open(new Date()),
    'offers.owner': { $ne: user.id }, 'offers.99': { $exists: false },
  }, { $push: { offers: { owner: user.id, contact, offeredAt: new Date(), contacted: false } } }, { returnDocument: 'after' });
  if (!row) throw issue(409, 'This request is closed, full, yours, or you already offered to help.');
  return { data: view(row, user.id) };
}));

router.patch('/blood/requests/:id', action(async (req, user) => {
  const { operation, responder } = req.body || {};
  const now = new Date();
  const filter = { _id: req.params.id, owner: user.id, ...open(now) };
  let updates;
  switch (operation) {
    case 'fulfilled':
    case 'cancelled':
      updates = { $set: { status: operation, closedAt: now }, $unset: { donorAfter: 1, widerAfter: 1, shareAfter: 1 } };
      break;
    case 'contacted':
      if (typeof responder !== 'string' || !responder) throw issue(400, 'Choose a donor response.');
      filter['offers.owner'] = responder;
      updates = { $set: { 'offers.$.contacted': true } };
      break;
    case 'escalate':
      filter.shareRequestedAt = { $exists: false };
      filter.createdAt = { $lte: new Date(+now - 15 * 60000) };
      updates = { $set: { shareRequestedAt: now, shareAfter: now } };
      break;
    default: throw issue(400, 'Choose a valid request action.');
  }
  const row = await BloodRequest.findOneAndUpdate(filter, updates, { returnDocument: 'after' });
  if (!row) throw issue(409, 'This action is no longer available.');
  return { data: view(row, user.id, true) };
}));

module.exports = router;
