const express = require("express");
const {
  askAI,
} = require("../controllers/educationAIController");

class EducationAIRoutes {
  router = express.Router();
  askAI = askAI;

  constructor() {
    this.router.post("/ask", this.askAI);
  }
}

const instance = new EducationAIRoutes();

module.exports = instance.router;
