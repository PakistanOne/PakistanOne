const express = require("express");
const router = express.Router();

const {
  getAllNames,
  getNameByNumber,
} = require("../controllers/asmaUlHusnaController");

// =============================================
// GET ALL 99 NAMES
// =============================================
// GET /api/islamic/asma-ul-husna
router.get(
  "/asma-ul-husna",
  getAllNames
);

// =============================================
// GET ONE NAME BY NUMBER
// =============================================
// Example:
// GET /api/islamic/asma-ul-husna/67
router.get(
  "/asma-ul-husna/:number",
  getNameByNumber
);

module.exports = router;