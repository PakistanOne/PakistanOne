const axios = require('axios');

class ClinicLocationResolver {
  NOMINATIM_URL = 'https://nominatim.openstreetmap.org/search';

  cleanText(value) {
    return String(value || '')
      .replace(/\s+/g, ' ')
      .trim();
  }

  sleep(ms) {
    return new Promise(resolve =>
      setTimeout(resolve, ms)
    );
  }

  isValidLatitude(value) {
    if (value == null || String(value).trim() === '') return false;
    const number = Number(value);

    return (
      Number.isFinite(number) &&
      number >= -90 &&
      number <= 90
    );
  }

  isValidLongitude(value) {
    const number = Number(value);

    return (
      Number.isFinite(number) &&
      number >= -180 &&
      number <= 180
    );
  }

  async searchLocation(query) {
    const cleanedQuery =
      this.cleanText(query);

    if (!cleanedQuery) {
      return [];
    }

    const response =
      await axios.get(
        this.NOMINATIM_URL,
        {
          timeout: 20000,

          params: {
            q: cleanedQuery,
            format: 'jsonv2',
            addressdetails: 1,
            limit: 5,
            countrycodes: 'pk',
          },

          headers: {
            'User-Agent':
              'PakistanOne-FYP-HealthService/1.0',
            'Accept-Language': 'en',
          },
        }
      );

    return Array.isArray(response.data)
      ? response.data
      : [];
  }

  scoreResult(result, clinic) {
    const displayName =
      this.cleanText(
        result.display_name
      ).toLowerCase();

    const clinicName =
      this.cleanText(
        clinic.name
      ).toLowerCase();

    const city =
      this.cleanText(
        clinic.city
      ).toLowerCase();

    const address =
      this.cleanText(
        clinic.address
      ).toLowerCase();

    let score = 0;

    if (
      city &&
      displayName.includes(city)
    ) {
      score += 4;
    }

    const nameWords =
      clinicName
        .split(/\s+/)
        .filter(word =>
          word.length >= 4
        );

    for (const word of nameWords) {
      if (
        displayName.includes(word)
      ) {
        score += 1;
      }
    }

    const addressWords =
      address
        .split(/[\s,]+/)
        .filter(word =>
          word.length >= 5
        );

    for (const word of addressWords) {
      if (
        displayName.includes(word)
      ) {
        score += 0.5;
      }
    }

    return score;
  }

  matchesFacilityIdentity(result, clinic) {
    const normalize = value => this.cleanText(value).toLowerCase().replace(/[^a-z0-9 ]/g, ' ').replace(/\s+/g, ' ').trim();
    const city = normalize(clinic.city);
    if (!city || !normalize(result.display_name).includes(city)) return false;
    const target = normalize(String(clinic.name || '').split('(')[0]);
    const actual = normalize(result.name || String(result.display_name || '').split(',')[0]);
    if (actual === target && actual !== city) return true;
    const generic = new Set(['clinic','hospital','medical','center','centre','dental','general','teaching','international','dr','doctor','and', ...city.split(' ')]);
    const tokens = target.split(' ').filter(word => word.length > 2 && !generic.has(word));
    if (!tokens.length || !tokens.every(word => actual.split(' ').includes(word))) return false;
    // A city, street or neighbourhood match is never a facility pin.
    return /clinic|hospital|healthcare|doctors|dentist/.test(String(result.type || result.addresstype || ''));
  }

  chooseBestResult(results, clinic) {
    const valid =
      results
        .filter(result =>
          this.matchesFacilityIdentity(result, clinic) &&
          this.isValidLatitude(
            result.lat
          ) &&
          this.isValidLongitude(
            result.lon
          )
        )
        .map(result => ({
          result,
          score:
            this.scoreResult(
              result,
              clinic
            ),
        }))
        .sort(
          (a, b) =>
            b.score - a.score
        );

    if (
      valid.length === 0
    ) {
      return null;
    }

    /*
     * Require some meaningful match.
     * This prevents a random Abbottabad
     * result from being accepted.
     */
    if (valid[0].score < 4) {
      return null;
    }

    return valid[0].result;
  }

  async resolveClinicLocation(clinic) {
    if (!clinic) {
      throw new Error(
        'Clinic data is required.'
      );
    }

    const queries = [
      [
        clinic.name,
        clinic.address,
        clinic.city,
        'Pakistan',
      ],

      [
        clinic.name,
        clinic.city,
        'Pakistan',
      ],

      [
        clinic.address,
        clinic.city,
        'Pakistan',
      ],
    ]
      .map(parts =>
        parts
          .map(this.cleanText.bind(this))
          .filter(Boolean)
          .join(', ')
      )
      .filter(Boolean);

    for (
      let index = 0;
      index < queries.length;
      index++
    ) {
      const query =
        queries[index];

      console.log(
        `Location search: ${query}`
      );

      try {
        const results =
          await this.searchLocation(
            query
          );

        const best =
          this.chooseBestResult(
            results,
            clinic
          );

        if (best) {
          return {
            latitude:
              Number(best.lat),

            longitude:
              Number(best.lon),

            displayName:
              this.cleanText(
                best.display_name
              ),

            locationSourceUrl:
              best.osm_type && best.osm_id ? `https://www.openstreetmap.org/${best.osm_type}/${best.osm_id}` : `${this.NOMINATIM_URL}?q=${encodeURIComponent(query)}&format=jsonv2`,

            locationProvider:
              'OpenStreetMap Nominatim',

            locationQuery:
              query,
          };
        }
      } catch (error) {
        console.error(
          `Location lookup failed: ${error.message}`
        );
      }

      /*
       * Public Nominatim must not receive
       * rapid repeated requests.
       */
      if (
        index <
        queries.length - 1
      ) {
        await this.sleep(1100);
      }
    }

    return {
      latitude: null,
      longitude: null,
      displayName: null,
      locationSourceUrl: null,
      locationProvider:
        'OpenStreetMap Nominatim',
      locationQuery: null,
    };
  }
}

const instance = new ClinicLocationResolver();

module.exports = {
  chooseBestResult: instance.chooseBestResult.bind(instance),
  matchesFacilityIdentity: instance.matchesFacilityIdentity.bind(instance),
  resolveClinicLocation: instance.resolveClinicLocation.bind(instance),
};
