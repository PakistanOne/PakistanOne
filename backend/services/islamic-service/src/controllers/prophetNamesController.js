const ProphetName = require("../models/ProphetName");

class ProphetNamesController {
  constructor({ ProphetName: providedProphetName = ProphetName } = {}) {
    this.ProphetName = providedProphetName;
  }

  async getAllProphetNames(req, res) {
    try {
      const names = await this.ProphetName.find({})
        .sort({ order: 1 })
        .lean();

      return res.status(200).json({
        success: true,
        count: names.length,
        data: names,
      });
    } catch (error) {
      console.error("Error fetching Prophet Names:", error);

      return res.status(500).json({
        success: false,
        message: "Failed to fetch Prophet Names",
      });
    }
  }

  async getProphetNameByOrder(req, res) {
    try {
      const order = Number(req.params.order);

      if (!Number.isInteger(order) || order < 1 || order > 99) {
        return res.status(400).json({
          success: false,
          message: "Order must be a number between 1 and 99",
        });
      }

      const prophetName = await this.ProphetName.findOne({
        order: order,
      }).lean();

      if (!prophetName) {
        return res.status(404).json({
          success: false,
          message: "Prophet Name not found",
        });
      }

      return res.status(200).json({
        success: true,
        data: prophetName,
      });
    } catch (error) {
      console.error("Error fetching Prophet Name:", error);

      return res.status(500).json({
        success: false,
        message: "Failed to fetch Prophet Name",
      });
    }
  }
}

const instance = new ProphetNamesController();
module.exports = {
  ProphetNamesController,
  instance,
  getAllProphetNames: instance.getAllProphetNames.bind(instance),
  getProphetNameByOrder: instance.getProphetNameByOrder.bind(instance),
};
