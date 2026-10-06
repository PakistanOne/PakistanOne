const AsmaUlHusna = require("../models/AsmaUlHusna");

// =============================================
// GET ALL 99 NAMES
// =============================================
const getAllNames = async (req, res) => {
  try {
    const names = await AsmaUlHusna.find()
      .sort({ number: 1 })
      .lean();

    return res.status(200).json({
      success: true,
      count: names.length,
      data: names,
    });
  } catch (error) {
    console.error("Error fetching Asma-ul-Husna:", error);

    return res.status(500).json({
      success: false,
      message: "Server error while fetching Asma-ul-Husna.",
    });
  }
};

// =============================================
// GET ONE NAME BY NUMBER
// =============================================
const getNameByNumber = async (req, res) => {
  try {
    const number = Number(req.params.number);

    if (
      !Number.isInteger(number) ||
      number < 1 ||
      number > 99
    ) {
      return res.status(400).json({
        success: false,
        message: "Name number must be between 1 and 99.",
      });
    }

    const name = await AsmaUlHusna.findOne({
      number,
    }).lean();

    if (!name) {
      return res.status(404).json({
        success: false,
        message: "Name not found.",
      });
    }

    return res.status(200).json({
      success: true,
      data: name,
    });
  } catch (error) {
    console.error("Error fetching Asma-ul-Husna name:", error);

    return res.status(500).json({
      success: false,
      message: "Server error while fetching the name.",
    });
  }
};

module.exports = {
  getAllNames,
  getNameByNumber,
};