const express = require("express");
const router = express.Router();

const {
  askAI,
} = require("../controllers/educationAIController");

// POST /ask
// Receives an education-related question and returns the AI answer
router.post("/ask", askAI);

module.exports = router;