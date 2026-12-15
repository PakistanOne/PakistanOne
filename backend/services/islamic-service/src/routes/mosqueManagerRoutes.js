const express = require('express');

const {
  getMyManagerStatus,
  registerAsManager,
  getMyMosqueManager,
  getMosqueManagers,
  getManagerById, updateMyMosqueManager, withdraw
} = require('../controllers/mosqueManagerController');

const { protect } = require('../middleware/authMiddleware');

class MosqueManagerRoutes {
  constructor({
    express: providedExpress = express,
    getMyManagerStatus: providedGetMyManagerStatus = getMyManagerStatus,
    registerAsManager: providedRegisterAsManager = registerAsManager,
    getMyMosqueManager: providedGetMyMosqueManager = getMyMosqueManager,
    getMosqueManagers: providedGetMosqueManagers = getMosqueManagers,
    getManagerById: providedGetManagerById = getManagerById,
    updateMyMosqueManager: providedUpdateMyMosqueManager = updateMyMosqueManager,
    withdraw: providedWithdraw = withdraw,
    protect: providedProtect = protect,
  } = {}) {
    this.express = providedExpress;
    this.getMyManagerStatus = providedGetMyManagerStatus;
    this.registerAsManager = providedRegisterAsManager;
    this.getMyMosqueManager = providedGetMyMosqueManager;
    this.getMosqueManagers = providedGetMosqueManagers;
    this.getManagerById = providedGetManagerById;
    this.updateMyMosqueManager = providedUpdateMyMosqueManager;
    this.withdraw = providedWithdraw;
    this.protect = providedProtect;
    this.router = this.express.Router();
    this.registerRoutes();
  }

  registerRoutes() {
    this.router.get('/managers/me', this.protect, this.getMyManagerStatus);

    this.router.delete('/managers/:managerId/me', this.protect, this.withdraw);

    this.router.get('/mosques/:mosqueId/managers/me', this.protect, this.getMyMosqueManager);

    this.router.put('/mosques/:mosqueId/managers/me', this.protect, this.updateMyMosqueManager);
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
    this.router.post(
      '/mosques/:mosqueId/managers',
      this.protect,
      this.registerAsManager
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
    this.router.get(
      '/mosques/:mosqueId/managers',
      (req, res, next) => req.headers.authorization ? this.protect(req, res, next) : next(),
      this.getMosqueManagers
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
    this.router.get(
      '/managers/:managerId',
      this.getManagerById
    );
    return this.router;
  }
}

const instance = new MosqueManagerRoutes();
module.exports = instance.router;
module.exports.MosqueManagerRoutes = MosqueManagerRoutes;
module.exports.instance = instance;
