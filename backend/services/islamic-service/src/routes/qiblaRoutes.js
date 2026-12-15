const express = require("express");

const {
  getQiblaDirection,
} = require("../controllers/qiblaController");

class QiblaRoutes {
  constructor({
    express: providedExpress = express,
    getQiblaDirection: providedGetQiblaDirection = getQiblaDirection,
  } = {}) {
    this.express = providedExpress;
    this.getQiblaDirection = providedGetQiblaDirection;
    this.router = this.express.Router();
    this.registerRoutes();
  }

  registerRoutes() {
    // GET /api/islamic/qibla?latitude=...&longitude=...
    this.router.get("/", this.getQiblaDirection);
    return this.router;
  }
}

const instance = new QiblaRoutes();
module.exports = instance.router;
module.exports.QiblaRoutes = QiblaRoutes;
module.exports.instance = instance;
