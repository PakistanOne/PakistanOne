const express = require("express");
const router = express.Router();

const {
  getAllProphetNames,
  getProphetNameByOrder,
} = require("../controllers/prophetNamesController");

// ==========================================
// GET ALL 99 PROPHET NAMES
// GET /api/islamic/prophet-names
// ==========================================
router.get("/", getAllProphetNames);

// ==========================================
// GET ONE PROPHET NAME BY ORDER
// GET /api/islamic/prophet-names/:order
// ==========================================
router.get("/:order", getProphetNameByOrder);

module.exports = router;