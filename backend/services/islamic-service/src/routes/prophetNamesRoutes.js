const express = require("express");

const {
  getAllProphetNames,
  getProphetNameByOrder,
} = require("../controllers/prophetNamesController");

class ProphetNamesRoutes {
  constructor({
    express: providedExpress = express,
    getAllProphetNames: providedGetAllProphetNames = getAllProphetNames,
    getProphetNameByOrder: providedGetProphetNameByOrder = getProphetNameByOrder,
  } = {}) {
    this.express = providedExpress;
    this.getAllProphetNames = providedGetAllProphetNames;
    this.getProphetNameByOrder = providedGetProphetNameByOrder;
    this.router = this.express.Router();
    this.registerRoutes();
  }

  registerRoutes() {
    // ==========================================
    // GET ALL 99 PROPHET NAMES
    // GET /api/islamic/prophet-names
    // ==========================================
    this.router.get("/", this.getAllProphetNames);
    // ==========================================
    // GET ONE PROPHET NAME BY ORDER
    // GET /api/islamic/prophet-names/:order
    // ==========================================
    this.router.get("/:order", this.getProphetNameByOrder);
    return this.router;
  }
}

const instance = new ProphetNamesRoutes();
module.exports = instance.router;
module.exports.ProphetNamesRoutes = ProphetNamesRoutes;
module.exports.instance = instance;
