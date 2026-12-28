const { readSession, sendAccessError } = require('../shared/authSession');

function currentWeather({ apiKey = process.env.WEATHER_API_KEY, verifySession = readSession, request = fetch } = {}) {
  return async (req, res) => {
    res.set('Cache-Control', 'no-store');
    const { latitude, longitude } = req.body ?? {};
    if (!Number.isFinite(latitude) || Math.abs(latitude) > 90 ||
        !Number.isFinite(longitude) || Math.abs(longitude) > 180) {
      return res.status(400).json({ message: 'Provide valid weather coordinates.' });
    }
    if (!apiKey?.trim()) return res.status(503).json({ message: 'Weather is not configured.' });
    try {
      await verifySession(req.get('Authorization'));
    } catch (error) {
      return sendAccessError(res, error);
    }

    const url = new URL('https://api.openweathermap.org/data/2.5/weather');
    url.search = new URLSearchParams({ lat: latitude.toFixed(2), lon: longitude.toFixed(2), units: 'metric', appid: apiKey.trim() });
    try {
      const response = await request(url, { signal: AbortSignal.timeout(8000), redirect: 'error' });
      if (!response.ok) return res.status(502).json({ message: 'Weather is temporarily unavailable.' });
      const data = await response.json();
      if (!Number.isFinite(data.main?.temp)) return res.status(502).json({ message: 'Weather is temporarily unavailable.' });
      return res.json({ city: typeof data.name === 'string' ? data.name : null, temperature: data.main.temp });
    } catch {
      return res.status(502).json({ message: 'Weather is temporarily unavailable.' });
    }
  };
}

module.exports = { currentWeather };
