const express = require('express');

const {
  registerMosque,
  getNearbyMosques,
  getMosqueById
} = require('../controllers/mosqueController');

const { protect } = require('../middleware/authMiddleware');

class MosqueRoutes {
  constructor({
    express: providedExpress = express,
    registerMosque: providedRegisterMosque = registerMosque,
    getNearbyMosques: providedGetNearbyMosques = getNearbyMosques,
    getMosqueById: providedGetMosqueById = getMosqueById,
    protect: providedProtect = protect,
  } = {}) {
    this.express = providedExpress;
    this.registerMosque = providedRegisterMosque;
    this.getNearbyMosques = providedGetNearbyMosques;
    this.getMosqueById = providedGetMosqueById;
    this.protect = providedProtect;
    this.router = this.express.Router();
    this.registerRoutes();
  }

  registerRoutes() {
    // ======================================================
    // REGISTER A NEW MOSQUE
    //
    // POST /api/islamic/mosques
    //
    // AUTHENTICATION REQUIRED
    //
    // A logged-in user registers a mosque and can then
    // continue with manager registration for that mosque.
    // ======================================================
    this.router.post(
      '/',
      this.protect,
      this.registerMosque
    );
    // ======================================================
    // GET NEARBY MOSQUES
    //
    // Example:
    // GET /api/islamic/mosques/nearby
    // ?latitude=34.1688
    // &longitude=73.2215
    // &radius=5
    //
    // PUBLIC ROUTE
    //
    // Used by the Jamaat Timing map to show mosques
    // near the user's current location.
    //
    // IMPORTANT:
    // This route must stay ABOVE /:mosqueId.
    // Otherwise Express could interpret "nearby"
    // as a mosqueId.
    // ======================================================
    this.router.get(
      '/nearby',
      this.getNearbyMosques
    );
    // ======================================================
    // GET ONE MOSQUE BY ID
    //
    // GET /api/islamic/mosques/:mosqueId
    //
    // PUBLIC ROUTE
    //
    // Used when the user opens a mosque marker or
    // selects "More Details".
    // ======================================================
    this.router.get(
      '/:mosqueId',
      this.getMosqueById
    );
    return this.router;
  }
}

const instance = new MosqueRoutes();
module.exports = instance.router;
module.exports.MosqueRoutes = MosqueRoutes;
module.exports.instance = instance;
