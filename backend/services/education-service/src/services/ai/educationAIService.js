const axios = require("axios");

class EducationAIService {
  // Gemini model that worked successfully in our test
  GEMINI_MODEL = "gemini-3.5-flash-lite";

  /**
   * Sends an education-related question to Gemini
   * and returns Gemini's response as plain text.
   *
   * @param {string} question - Question entered by the user
   * @returns {Promise<string>} Gemini's answer
   */
  async askEducationAI(question) {
    // Make sure a question was actually provided
    if (!question || !question.trim()) {
      throw new Error("Question is required.");
    }

    // Read the secret Gemini API key from the environment
    const apiKey = process.env.GEMINI_API_KEY;

    if (!apiKey) {
      throw new Error("GEMINI_API_KEY is not configured.");
    }

    // Gemini REST API endpoint
    const url =
      `https://generativelanguage.googleapis.com/v1beta/models/` +
      `${this.GEMINI_MODEL}:generateContent?key=${apiKey}`;

    // Instructions given to our AI assistant
    const prompt = `
  You are the PakistanOne Education Assistant.

  Your purpose is to help users with education-related questions.

  Rules:
  - Answer education-related questions clearly and politely.
  - Keep answers useful and easy to understand.
  - If a question is unrelated to education, politely explain that you are an education assistant.
  - Do not invent specific university admission dates, fees, scholarships,
    programs, or other institution-specific information.
  - If verified institution data is not provided to you, say that the
    information should be checked from the institution's official source.

  User question:
  ${question}
  `;

    try {
      const response = await axios.post(
        url,
        {
          contents: [
            {
              role: "user",
              parts: [
                {
                  text: prompt,
                },
              ],
            },
          ],
        },
        {
          headers: {
            "Content-Type": "application/json",
          },
          timeout: 30000,
        }
      );

      // Safely extract Gemini's generated text
      const answer =
        response.data?.candidates?.[0]?.content?.parts?.[0]?.text;

      if (!answer) {
        throw new Error("Gemini returned an empty response.");
      }

      return answer.trim();
    } catch (error) {
      // If Gemini returned an API error
      if (error.response) {
        const status = error.response.status;
        const message =
          error.response.data?.error?.message ||
          "Unknown Gemini API error.";

        console.error(`Gemini API error (${status}): ${message}`);

        throw new Error(
          "The Education AI service is temporarily unavailable."
        );
      }

      // Other errors, such as network problems
      console.error("Education AI error:", error.message);

      throw new Error(
        "The Education AI service is temporarily unavailable."
      );
    }
  }
}

const instance = new EducationAIService();

module.exports = {
  askEducationAI: instance.askEducationAI.bind(instance),
};
