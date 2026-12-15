const express = require('express');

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

class SilentModeSubscriptionRoutes {
  constructor({
    express: providedExpress = express,
    enableSilentReminder: providedEnableSilentReminder = enableSilentReminder,
    disableSilentReminder: providedDisableSilentReminder = disableSilentReminder,
    getSilentReminder: providedGetSilentReminder = getSilentReminder,
    getMySilentReminders: providedGetMySilentReminders = getMySilentReminders,
    protect: providedProtect = protect,
  } = {}) {
    this.express = providedExpress;
    this.enableSilentReminder = providedEnableSilentReminder;
    this.disableSilentReminder = providedDisableSilentReminder;
    this.getSilentReminder = providedGetSilentReminder;
    this.getMySilentReminders = providedGetMySilentReminders;
    this.protect = providedProtect;
    this.router = this.express.Router();
    this.registerRoutes();
  }

  registerRoutes() {
    // ======================================================
    // GET ALL ENABLED SILENT REMINDERS FOR LOGGED-IN USER
    //
    // GET /api/islamic/silent-reminders
    // ======================================================
    this.router.get(
      '/silent-reminders',
      this.protect,
      this.getMySilentReminders
    );
    // ======================================================
    // GET SILENT REMINDER STATUS/PREFERENCES FOR ONE MOSQUE
    //
    // GET /api/islamic/mosques/:mosqueId/silent-reminder
    // ======================================================
    this.router.get(
      '/mosques/:mosqueId/silent-reminder',
      this.protect,
      this.getSilentReminder
    );
    // ======================================================
    // ENABLE / UPDATE SILENT REMINDER
    //
    // PUT /api/islamic/mosques/:mosqueId/silent-reminder
    // ======================================================
    this.router.put(
      '/mosques/:mosqueId/silent-reminder',
      this.protect,
      this.enableSilentReminder
    );
    // ======================================================
    // DISABLE SILENT REMINDER
    //
    // DELETE /api/islamic/mosques/:mosqueId/silent-reminder
    // ======================================================
    this.router.delete(
      '/mosques/:mosqueId/silent-reminder',
      this.protect,
      this.disableSilentReminder
    );
    return this.router;
  }
}

const instance = new SilentModeSubscriptionRoutes();
module.exports = instance.router;
module.exports.SilentModeSubscriptionRoutes = SilentModeSubscriptionRoutes;
module.exports.instance = instance;
