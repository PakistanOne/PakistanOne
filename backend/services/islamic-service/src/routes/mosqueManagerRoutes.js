const express = require('express');

const {
  getMyManagerStatus,
  registerAsManager,
  getMyMosqueManager,
  getMosqueManagers,
  getManagerById, updateMyMosqueManager, withdraw
} = require('../controllers/mosqueManagerController');

const { protect } = require('../middleware/authMiddleware');
const MosqueManager = require('../models/MosqueManager');
const Mosque = require('../models/Mosque');
const { ServiceError } = require('../../../../shared/authSession');
const { registerModeration, adminOnly, adminPage, recordId } = require('../../../../shared/adminModeration');

const router = express.Router();
const pendingMosque = { verificationStatus: 'pending', isActive: false };
router.get('/admin/mosques', adminOnly(req => adminPage({
  model: Mosque,
  filter: pendingMosque,
  fields: 'name address location verificationStatus createdAt',
}, req.query.cursor)));
router.patch('/admin/mosques/:mosqueId', adminOnly(async (req, account) => {
  const id = recordId(req.params.mosqueId);
  const status = req.body?.status;
  if (status !== 'verified' && status !== 'rejected') {
    throw new ServiceError(400, 'INVALID_DECISION', 'Choose Verify or Reject.');
  }
  const mosque = await Mosque.findOneAndUpdate(
    { _id: id, ...pendingMosque },
    { $set: { verificationStatus: status, isActive: status === 'verified',
      reviewedAt: new Date(), reviewedBy: account.id } },
    { returnDocument: 'after', projection: { _id: 1 } },
  );
  if (!mosque) throw new ServiceError(404, 'RECORD_UNAVAILABLE', 'This mosque is no longer awaiting review.');
  return { data: { id, status } };
}));
registerModeration(router, '/admin/mosque-managers', {
  model: MosqueManager,
  filter: { isActive: true },
  fields: 'name affiliation mosque status',
  populate: ['mosque', 'name'],
  update: (actorId, at) => ({
    $set: { isActive: false, adminRemovedAt: at, adminRemovedBy: actorId },
  }),
});

router.get('/managers/me', protect, getMyManagerStatus);
router.delete('/managers/:managerId/me', protect, withdraw);

router.get('/mosques/:mosqueId/managers/me', protect, getMyMosqueManager);
router.put('/mosques/:mosqueId/managers/me', protect, updateMyMosqueManager);


// ======================================================
// REGISTER / APPLY AS MANAGER OF A MOSQUE
//
// POST /api/islamic/mosques/:mosqueId/managers
//
// AUTHENTICATION REQUIRED
//
// The logged-in user applies to become a manager
// of the selected mosque.
//
// req.user.id will come from the verified JWT.
// ======================================================
router.post(
  '/mosques/:mosqueId/managers',
  protect,
  registerAsManager
);


// ======================================================
// GET ALL MANAGERS OF A MOSQUE
//
// GET /api/islamic/mosques/:mosqueId/managers
//
// PUBLIC ROUTE
//
// Used to retrieve managers associated with a mosque.
// ======================================================
router.get(
  '/mosques/:mosqueId/managers',
  (req, res, next) => req.headers.authorization ? protect(req, res, next) : next(),
  getMosqueManagers
);


// ======================================================
// GET ONE MANAGER
//
// GET /api/islamic/managers/:managerId
//
// PUBLIC ROUTE
//
// Used to retrieve information about a particular
// mosque manager.
// ======================================================
router.get(
  '/managers/:managerId',
  getManagerById
);


module.exports = router;
