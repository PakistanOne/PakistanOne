const { readSession, sendAccessError } = require('../shared/authSession');

function currentWeather({ apiKey = process.env.WEATHER_API_KEY, verifySession = readSession, request = fetch } = {}) {
  return async (req, res) => {
    res.set('Cache-Control', 'no-store');
    const { latitude, longitude } = req.body ?? {};
    if (!Number.isFinite(latitude) || Math.abs(latitude) > 90 ||
        !Number.isFinite(longitude) || Math.abs(longitude) > 180) {
      return res.status(400).json({ message: 'Provide valid weather coordinates.' });
    }
    try {
      await verifySession(req.get('Authorization'));
    } catch (error) {
      return sendAccessError(res, error);
    }

    const key = apiKey?.trim();
    const lat = latitude.toFixed(2);
    const lon = longitude.toFixed(2);
    const url = key
      ? new URL('https://api.openweathermap.org/data/2.5/weather')
      : new URL('https://api.open-meteo.com/v1/forecast');
    url.search = new URLSearchParams(key
      ? { lat, lon, units: 'metric', appid: key }
      : { latitude: lat, longitude: lon, current: 'temperature_2m', temperature_unit: 'celsius' });
    try {
      const response = await request(url, { signal: AbortSignal.timeout(8000), redirect: 'error' });
      if (!response.ok) return res.status(502).json({ message: 'Weather is temporarily unavailable.' });
      const data = await response.json();
      const temperature = key ? data.main?.temp : data.current?.temperature_2m;
      if (!Number.isFinite(temperature)) return res.status(502).json({ message: 'Weather is temporarily unavailable.' });
      const city = key && typeof data.name === 'string' ? data.name : null;
      return res.json({ city, temperature, ...(!key && { source: 'open-meteo' }) });
    } catch {
      return res.status(502).json({ message: 'Weather is temporarily unavailable.' });
    }
  };
}

module.exports = { currentWeather };
