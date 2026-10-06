const express = require('express');

const {
  getMyManagerStatus,
  registerAsManager,
  getMyMosqueManager,
  getMosqueManagers,
  getManagerById
} = require('../controllers/mosqueManagerController');

const { protect } = require('../middleware/authMiddleware');

const router = express.Router();

router.get('/managers/me', protect, getMyManagerStatus);

router.get('/mosques/:mosqueId/managers/me', protect, getMyMosqueManager);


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