const express = require('express');

const router = express.Router();

const {
  enableSilentReminder,
  disableSilentReminder,
  getSilentReminder,
  getMySilentReminders
} = require(
  '../controllers/silentModeSubscriptionController'
);

// IMPORTANT:
// authMiddleware.js exports { protect },
// so we must destructure protect here.
const {
  protect
} = require(
  '../middleware/authMiddleware'
);


// ======================================================
// GET ALL ENABLED SILENT REMINDERS FOR LOGGED-IN USER
//
// GET /api/islamic/silent-reminders
// ======================================================
router.get(
  '/silent-reminders',
  protect,
  getMySilentReminders
);


// ======================================================
// GET SILENT REMINDER STATUS/PREFERENCES FOR ONE MOSQUE
//
// GET /api/islamic/mosques/:mosqueId/silent-reminder
// ======================================================
router.get(
  '/mosques/:mosqueId/silent-reminder',
  protect,
  getSilentReminder
);


// ======================================================
// ENABLE / UPDATE SILENT REMINDER
//
// PUT /api/islamic/mosques/:mosqueId/silent-reminder
// ======================================================
router.put(
  '/mosques/:mosqueId/silent-reminder',
  protect,
  enableSilentReminder
);


// ======================================================
// DISABLE SILENT REMINDER
//
// DELETE /api/islamic/mosques/:mosqueId/silent-reminder
// ======================================================
router.delete(
  '/mosques/:mosqueId/silent-reminder',
  protect,
  disableSilentReminder
);


module.exports = router;