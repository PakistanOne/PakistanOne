class PaymentPlacesService {
  constructor({
    overpassUrl = 'https://overpass-api.de/api/interpreter',
    fallbackUrl = 'https://overpass.private.coffee/api/interpreter',
    searchRadiusMeters = 7000,
  } = {}) {
    this.overpassUrl = overpassUrl;
    this.fallbackUrl = fallbackUrl;
    this.searchRadiusMeters = searchRadiusMeters;
    this.searchPaymentPlaces = this.searchPaymentPlaces.bind(this);
    this.buildQuery = this.buildQuery.bind(this);
  }

  buildQuery(latitude, longitude) {
    const latDelta = this.searchRadiusMeters / 110000;
    const lonDelta = Math.min(180, latDelta / Math.max(0.001, Math.cos(latitude * Math.PI / 180)));
    const wrap = value => value < -180 ? value + 360 : value > 180 ? value - 360 : value;
    const south = Math.max(-90, latitude - latDelta);
    const north = Math.min(90, latitude + latDelta);
    const west = lonDelta === 180 ? -180 : wrap(longitude - lonDelta);
    const east = lonDelta === 180 ? 180 : wrap(longitude + lonDelta);
    const area = `(${south},${west},${north},${east})(around:${this.searchRadiusMeters},${latitude},${longitude})`;
    return '[out:json][timeout:18];(' +
      `nwr${area}["amenity"~"^(bank|post_office|payment_centre)$"];` +
      `nwr${area}["brand"~"JazzCash|Easypaisa",i];` +
      `nwr${area}["name"~"JazzCash|Easypaisa",i];` +
      ');out center;';
  }

  kindFor(tags) {
    if (/jazzcash|easypaisa/i.test(`${tags.brand || ''} ${tags.name || ''}`)) return 'wallet';
    if (tags.amenity === 'bank') return 'bank';
    if (tags.amenity === 'post_office') return 'post';
    if (tags.amenity === 'payment_centre') return 'center';
    return null;
  }

  placeAddress(tags) {
    return [tags['addr:street'], tags['addr:suburb'], tags['addr:city']]
      .filter(Boolean).join(', ');
  }

  async load(url, options, fetchImpl) {
    const response = await fetchImpl(url, { ...options, signal: AbortSignal.timeout(20000) });
    if (!response.ok) {
      const error = new Error(`Place search unavailable (HTTP ${response.status})`);
      error.status = response.status;
      throw error;
    }
    const body = await response.json();
    if (!Array.isArray(body.elements) || body.remark) throw new Error('Incomplete place search response');
    return body.elements;
  }

  mapPlaces(elements) {
    const seen = new Set();
    return elements.map(element => {
      const tags = element.tags || {};
      const kind = this.kindFor(tags);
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
        address: this.placeAddress(tags),
        latitude: lat,
        longitude: lon,
        kind,
      };
    }).filter(Boolean).slice(0, 80);
  }

  async searchPaymentPlaces({ latitude, longitude, fetchImpl = fetch }) {
    const options = {
      method: 'POST',
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'User-Agent': 'PakistanOne/1.0 (student project; payment location search)',
      },
      body: new URLSearchParams({ data: this.buildQuery(latitude, longitude) }).toString(),
    };

    let elements;
    try {
      elements = await this.load(this.overpassUrl, options, fetchImpl);
    } catch (error) {
      if (error.status >= 400 && error.status < 500 && error.status !== 429) throw error;
      elements = await this.load(this.fallbackUrl, options, fetchImpl);
    }
    return this.mapPlaces(elements);
  }
}

const paymentPlacesService = new PaymentPlacesService();

module.exports = {
  searchPaymentPlaces: paymentPlacesService.searchPaymentPlaces,
  buildQuery: paymentPlacesService.buildQuery,
  PaymentPlacesService,
  paymentPlacesService,
};
