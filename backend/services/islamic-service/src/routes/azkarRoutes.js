const express = require("express");

const {
  getAllAzkar,
  getAzkarCategories,
  getAzkarByCategory,
  getSingleAzkar,
} = require("../controllers/azkarController");

class AzkarRoutes {
  constructor({
    express: providedExpress = express,
    getAllAzkar: providedGetAllAzkar = getAllAzkar,
    getAzkarCategories: providedGetAzkarCategories = getAzkarCategories,
    getAzkarByCategory: providedGetAzkarByCategory = getAzkarByCategory,
    getSingleAzkar: providedGetSingleAzkar = getSingleAzkar,
  } = {}) {
    this.express = providedExpress;
    this.getAllAzkar = providedGetAllAzkar;
    this.getAzkarCategories = providedGetAzkarCategories;
    this.getAzkarByCategory = providedGetAzkarByCategory;
    this.getSingleAzkar = providedGetSingleAzkar;
    this.router = this.express.Router();
    this.registerRoutes();
  }

  registerRoutes() {
    this.router.get("/", this.getAllAzkar);

    this.router.get("/categories", this.getAzkarCategories);

    this.router.get(
      "/category/:category",
      this.getAzkarByCategory
    );

    this.router.get(
      "/category/:category/:order",
      this.getSingleAzkar
    );
    return this.router;
  }
}

const instance = new AzkarRoutes();
module.exports = instance.router;
module.exports.AzkarRoutes = AzkarRoutes;
module.exports.instance = instance;
