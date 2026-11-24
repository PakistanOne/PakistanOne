const OVERPASS_URL = 'https://overpass-api.de/api/interpreter';
const FALLBACK_URL = 'https://overpass.private.coffee/api/interpreter';
const SEARCH_RADIUS_METERS = 7000;

function buildQuery(latitude, longitude) {
  const latDelta = SEARCH_RADIUS_METERS / 110000;
  const lonDelta = Math.min(180, latDelta / Math.max(0.001, Math.cos(latitude * Math.PI / 180)));
  const wrap = value => value < -180 ? value + 360 : value > 180 ? value - 360 : value;
  const south = Math.max(-90, latitude - latDelta);
  const north = Math.min(90, latitude + latDelta);
  const west = lonDelta === 180 ? -180 : wrap(longitude - lonDelta);
  const east = lonDelta === 180 ? 180 : wrap(longitude + lonDelta);
  const area = `(${south},${west},${north},${east})(around:${SEARCH_RADIUS_METERS},${latitude},${longitude})`;
  return `[out:json][timeout:18];(` +
    `nwr${area}["amenity"~"^(bank|post_office|payment_centre)$"];` +
    `nwr${area}["brand"~"JazzCash|Easypaisa",i];` +
    `nwr${area}["name"~"JazzCash|Easypaisa",i];` +
    `);out center;`;
}

function kindFor(tags) {
  if (/jazzcash|easypaisa/i.test(`${tags.brand || ''} ${tags.name || ''}`)) return 'wallet';
  if (tags.amenity === 'bank') return 'bank';
  if (tags.amenity === 'post_office') return 'post';
  if (tags.amenity === 'payment_centre') return 'center';
  return null;
}

function placeAddress(tags) {
  return [tags['addr:street'], tags['addr:suburb'], tags['addr:city']]
    .filter(Boolean).join(', ');
}

async function searchPaymentPlaces({ latitude, longitude, fetchImpl = fetch }) {
  const options = {
    method: 'POST',
    headers: {
      'Content-Type': 'application/x-www-form-urlencoded',
      'User-Agent': 'PakistanOne/1.0 (student project; payment location search)',
    },
    body: new URLSearchParams({ data: buildQuery(latitude, longitude) }).toString(),
  };
  let response;
  try {
    response = await fetchImpl(OVERPASS_URL, { ...options, signal: AbortSignal.timeout(20000) });
  } catch (_) {
    response = null;
  }
  if (!response || [502, 503, 504].includes(response.status)) {
    response = await fetchImpl(FALLBACK_URL, { ...options, signal: AbortSignal.timeout(20000) });
  }
  if (!response.ok) {
    const error = new Error(`Place search unavailable (HTTP ${response.status})`);
    error.status = response.status;
    throw error;
  }
  const body = await response.json();
  if (!Array.isArray(body.elements)) throw new Error('Invalid place search response');
  const seen = new Set();
  return body.elements.map(element => {
    const tags = element.tags || {};
    const kind = kindFor(tags);
    const lat = element.lat ?? element.center?.lat;
    const lon = element.lon ?? element.center?.lon;
    const id = `${element.type}/${element.id}`;
    if (!kind || !Number.isFinite(lat) || !Number.isFinite(lon) || seen.has(id)) return null;
    seen.add(id);
    return {
      id,
      name: tags.name || tags.brand || {
        bank: 'Bank branch', post: 'Post office', center: 'Payment center', wallet: 'Wallet agent',
      }[kind],
      address: placeAddress(tags),
      latitude: lat,
      longitude: lon,
      kind,
    };
  }).filter(Boolean).slice(0, 80);
}

module.exports = { searchPaymentPlaces, buildQuery };

