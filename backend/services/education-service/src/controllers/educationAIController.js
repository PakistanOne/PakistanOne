const {
  askEducationAI,
} = require("../services/ai/educationAIService");

class EducationAIController {
  askEducationAI = askEducationAI;

  /**
   * Handles a user's question sent to the Education AI chatbot.
   */
  async askAI(req, res) {
    try {
      // Get the question sent by the frontend
      const { question } = req.body;

      // Check that the question exists
      if (!question || !question.trim()) {
        return res.status(400).json({
          success: false,
          message: "Please enter a question.",
        });
      }

      // Send the question to our Gemini service
      const answer = await this.askEducationAI(question);

      // Send Gemini's answer back to the frontend
      return res.status(200).json({
        success: true,
        answer: answer,
      });
    } catch (error) {
      console.error("Education AI Controller Error:", error.message);

      return res.status(500).json({
        success: false,
        message: "Unable to get an answer from the Education AI.",
      });
    }
  }
}

const instance = new EducationAIController();

module.exports = {
  askAI: instance.askAI.bind(instance),
};
