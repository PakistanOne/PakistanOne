const Azkar = require("../models/Azkar");

class AzkarController {
  constructor({ Azkar: providedAzkar = Azkar } = {}) {
    this.Azkar = providedAzkar;
  }

  async getAllAzkar(req, res) {
    try {
      const data = await this.Azkar.find()
        .sort({ category: 1, order: 1 })
        .lean();

      return res.status(200).json({
        success: true,
        count: data.length,
        data,
      });
    } catch (error) {
      console.error("getAllAzkar error:", error);

      return res.status(500).json({
        success: false,
        message: "Failed to retrieve Azkar.",
      });
    }
  }

  async getAzkarCategories(req, res) {
    try {
      const categories = await this.Azkar.distinct("category");

      categories.sort();

      return res.status(200).json({
        success: true,
        count: categories.length,
        data: categories,
      });
    } catch (error) {
      console.error("getAzkarCategories error:", error);

      return res.status(500).json({
        success: false,
        message: "Failed to retrieve Azkar categories.",
      });
    }
  }

  async getAzkarByCategory(req, res) {
    try {
      const category = req.params.category
        .trim()
        .toLowerCase();

      const data = await this.Azkar.find({ category })
        .sort({ order: 1 })
        .lean();

      if (data.length === 0) {
        return res.status(404).json({
          success: false,
          message: "No Azkar found for this category.",
        });
      }

      return res.status(200).json({
        success: true,
        category,
        count: data.length,
        data,
      });
    } catch (error) {
      console.error("getAzkarByCategory error:", error);

      return res.status(500).json({
        success: false,
        message: "Failed to retrieve Azkar.",
      });
    }
  }

  async getSingleAzkar(req, res) {
    try {
      const category = req.params.category
        .trim()
        .toLowerCase();

      const order = Number(req.params.order);

      if (!Number.isInteger(order) || order < 1) {
        return res.status(400).json({
          success: false,
          message: "Order must be a positive integer.",
        });
      }

      const data = await this.Azkar.findOne({
        category,
        order,
      }).lean();

      if (!data) {
        return res.status(404).json({
          success: false,
          message: "Azkar record not found.",
        });
      }

      return res.status(200).json({
        success: true,
        data,
      });
    } catch (error) {
      console.error("getSingleAzkar error:", error);

      return res.status(500).json({
        success: false,
        message: "Failed to retrieve Azkar.",
      });
    }
  }
}

const instance = new AzkarController();
module.exports = {
  AzkarController,
  instance,
  getAllAzkar: instance.getAllAzkar.bind(instance),
  getAzkarCategories: instance.getAzkarCategories.bind(instance),
  getAzkarByCategory: instance.getAzkarByCategory.bind(instance),
  getSingleAzkar: instance.getSingleAzkar.bind(instance),
};
