const express = require("express");

const {
  getAllNames,
  getNameByNumber,
} = require("../controllers/asmaUlHusnaController");

class AsmaUlHusnaRoutes {
  constructor({
    express: providedExpress = express,
    getAllNames: providedGetAllNames = getAllNames,
    getNameByNumber: providedGetNameByNumber = getNameByNumber,
  } = {}) {
    this.express = providedExpress;
    this.getAllNames = providedGetAllNames;
    this.getNameByNumber = providedGetNameByNumber;
    this.router = this.express.Router();
    this.registerRoutes();
  }

  registerRoutes() {
    // =============================================
    // GET ALL 99 NAMES
    // =============================================
    // GET /api/islamic/asma-ul-husna
    this.router.get(
      "/asma-ul-husna",
      this.getAllNames
    );
    // =============================================
    // GET ONE NAME BY NUMBER
    // =============================================
    // Example:
    // GET /api/islamic/asma-ul-husna/67
    this.router.get(
      "/asma-ul-husna/:number",
      this.getNameByNumber
    );
    return this.router;
  }
}

const instance = new AsmaUlHusnaRoutes();
module.exports = instance.router;
module.exports.AsmaUlHusnaRoutes = AsmaUlHusnaRoutes;
module.exports.instance = instance;
