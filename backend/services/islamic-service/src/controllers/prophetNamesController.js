const ProphetName = require("../models/ProphetName");

// ==========================================
// GET ALL 99 PROPHET NAMES
// GET /api/islamic/prophet-names
// ==========================================
const getAllProphetNames = async (req, res) => {
  try {
    const names = await ProphetName.find({})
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
};

// ==========================================
// GET ONE PROPHET NAME BY ORDER
// GET /api/islamic/prophet-names/:order
// ==========================================
const getProphetNameByOrder = async (req, res) => {
  try {
    const order = Number(req.params.order);

    if (!Number.isInteger(order) || order < 1 || order > 99) {
      return res.status(400).json({
        success: false,
        message: "Order must be a number between 1 and 99",
      });
    }

    const prophetName = await ProphetName.findOne({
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
};

module.exports = {
  getAllProphetNames,
  getProphetNameByOrder,
};