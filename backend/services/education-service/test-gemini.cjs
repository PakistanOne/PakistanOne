// Temporary standalone test; does not start the Education service.
const path = require('node:path');
require('dotenv').config({ path: path.join(__dirname, '.env'), quiet: true });
const axios = require('axios');

async function main() {
  const apiKey = process.env.GEMINI_API_KEY?.trim();
  if (!apiKey) {
    console.error('Missing GEMINI_API_KEY. Add it to education-service/.env.');
    process.exitCode = 1;
    return;
  }

  try {
    // Official Gemini REST generateContent API; model has a free tier.
    const { data } = await axios.post(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent',
      {
        contents: [{
          role: 'user',
          parts: [{ text: 'Say hello from the PakistanOne Education Assistant in one sentence.' }],
        }],
      },
      {
        headers: { 'x-goog-api-key': apiKey, 'Content-Type': 'application/json' },
        timeout: 60000,
        maxRedirects: 0,
      },
    );

    const text = data.candidates?.[0]?.content?.parts
      ?.filter((part) => !part.thought && typeof part.text === 'string')
      .map((part) => part.text).join('').trim();

    if (!text) {
      console.error('Gemini returned no text response. Check model access or prompt filtering.');
      process.exitCode = 1;
      return;
    }

    console.log(text.split(apiKey).join('[REDACTED]'));
  } catch (error) {
    // Only print selected scalar fields, never Axios config, headers, or request.
    const redact = (value, fallback) => {
      if (typeof value !== 'string' && typeof value !== 'number') return fallback;
      return String(value)
        .split(apiKey).join('[REDACTED]')
        .split(encodeURIComponent(apiKey)).join('[REDACTED]')
        .replace(/AIza[\w-]+/g, '[REDACTED]');
    };
    let responseBody = error.response?.data;
    if (typeof responseBody === 'string') {
      try { responseBody = JSON.parse(responseBody); } catch { responseBody = null; }
    }
    const apiError = responseBody?.error;
    console.error('Gemini request failed:');
    console.error(JSON.stringify({
      status: redact(error.response?.status, 'No HTTP response'),
      error: {
        message: redact(apiError?.message,
          error.response
            ? 'No structured Gemini error message returned.'
            : 'Network connection failed or request timed out.'),
        status: redact(apiError?.status, 'Not provided'),
      },
    }, null, 2));
    process.exitCode = 1;
  }
}

main();
