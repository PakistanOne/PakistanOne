const axios = require('axios');
const cheerio = require('cheerio');

class JinnahLocationCrawler {
  SOURCE_URL = 'https://jinnahhosp.com/our-location/';

  findCoordinates(value) {
    if (!value || typeof value !== 'object') {
      return null;
    }

    const geo = value.geo;

    if (
      geo &&
      geo.latitude != null &&
      geo.longitude != null &&
      String(geo.latitude).trim() !== '' &&
      String(geo.longitude).trim() !== ''
    ) {
      const latitude = Number(geo.latitude);
      const longitude = Number(geo.longitude);

      if (
        Number.isFinite(latitude) &&
        Number.isFinite(longitude) &&
        latitude >= -90 &&
        latitude <= 90 &&
        longitude >= -180 &&
        longitude <= 180
      ) {
        return { latitude, longitude };
      }
    }

    for (const child of Object.values(value)) {
      const result = this.findCoordinates(child);

      if (result) {
        return result;
      }
    }

    return null;
  }

  async crawlJinnahLocation() {
    const response = await axios.get(this.SOURCE_URL, {
      timeout: 30000,
      responseType: 'text',
      maxContentLength: 5 * 1024 * 1024,
      headers: {
        'User-Agent': 'PakistanOneHealthCrawler/1.0 (student project)',
      },
    });

    const $ = cheerio.load(response.data);
    let coordinates = null;

    $('script[type="application/ld+json"]').each((_, element) => {
      if (coordinates) return;

      try {
        const data = JSON.parse($(element).html());
        coordinates = this.findCoordinates(data);
      } catch {
        // Skip malformed structured-data blocks.
      }
    });

    if (!coordinates) {
      throw new Error('No valid coordinates found on the location page.');
    }

    return {
      ...coordinates,
      sourceUrl: this.SOURCE_URL,
    };
  }
}

const instance = new JinnahLocationCrawler();

module.exports = {
  crawlJinnahLocation: instance.crawlJinnahLocation.bind(instance),
};

if (require.main === module) {
  instance.crawlJinnahLocation()
    .then(result => {
      console.log(JSON.stringify(result, null, 2));
    })
    .catch(error => {
      console.error('Location extraction failed:', error.message);
      process.exitCode = 1;
    });
}
