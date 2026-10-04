const express = require("express");

const {
  getQiblaDirection,
} = require("../controllers/qiblaController");

const router = express.Router();

// GET /api/islamic/qibla?latitude=...&longitude=...
router.get("/", getQiblaDirection);

module.exports = router;