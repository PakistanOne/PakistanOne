const axios = require('axios');
const cheerio = require('cheerio');
const {
  crawlKPHCCClinics,
  toHealthFacilityData,
} = require('../crawlers/KPHCCClinicCrawler');

class TestPortalDiscovery {
  crawlKPHCCClinics = crawlKPHCCClinics;
  toHealthFacilityData = toHealthFacilityData;
  HEADERS = {
    'User-Agent':
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) ' +
      'AppleWebKit/537.36 (KHTML, like Gecko) ' +
      'Chrome/124.0.0.0 Safari/537.36',

    Accept:
      'text/html,application/xhtml+xml',

    'Accept-Language':
      'en-US,en;q=0.9',
  };

  cleanText(value) {
    return String(value || '')
      .replace(/\s+/g, ' ')
      .trim();
  }

  normalize(value) {
    return this.cleanText(value)
      .toLowerCase()
      .replace(/[^a-z0-9\s]/g, ' ')
      .replace(/\s+/g, ' ')
      .trim();
  }

  slugify(value) {
    return this.normalize(value)
      .replace(/\s+/g, '-');
  }

  getImportantWords(name) {
    const ignored = new Set([
      'dr',
      'clinic',
      'hospital',
      'medical',
      'center',
      'centre',
      'health',
      'care',
      'specialist',
      'general',
      'private',
    ]);

    return this.normalize(name)
      .split(' ')
      .filter(
        word =>
          word.length >= 3 &&
          !ignored.has(word)
      );
  }

  resolveUrl(href, baseUrl) {
    if (!href) {
      return null;
    }

    try {
      return new URL(
        href,
        baseUrl
      ).href;
    } catch (_) {
      return null;
    }
  }

  async fetchPortal(url) {
    try {
      const response =
        await axios.get(url, {
          timeout: 20000,
          maxRedirects: 5,
          headers: this.HEADERS,

          validateStatus(status) {
            return (
              status >= 200 &&
              status < 500
            );
          },
        });

      return {
        requestedUrl: url,

        finalUrl:
          response.request?.res
            ?.responseUrl ||
          url,

        status:
          response.status,

        html:
          typeof response.data ===
          'string'
            ? response.data
            : String(
                response.data || ''
              ),
      };
    } catch (error) {
      return {
        requestedUrl: url,
        finalUrl: url,
        status: null,
        html: '',
        error:
          error.message,
      };
    }
  }

  inspectPage(portal, page, clinics) {
    console.log(
      '\n--------------------------------------'
    );

    console.log(
      `PORTAL: ${portal.name}`
    );

    console.log(
      `Requested: ${page.requestedUrl}`
    );

    console.log(
      `Final URL: ${page.finalUrl}`
    );

    console.log(
      `HTTP status: ${
        page.status ?? 'FAILED'
      }`
    );

    console.log(
      `HTML length: ${page.html.length}`
    );

    if (page.error) {
      console.log(
        `Error: ${page.error}`
      );

      return;
    }

    const $ =
      cheerio.load(page.html);

    const title =
      this.cleanText(
        $('title').first().text()
      );

    console.log(
      `Page title: ${
        title || 'Not found'
      }`
    );

    const anchors = [];

    $('a[href]').each(
      (_, element) => {
        const text =
          this.cleanText(
            $(element).text()
          );

        const href =
          this.resolveUrl(
            $(element).attr(
              'href'
            ),
            page.finalUrl
          );

        if (!href) {
          return;
        }

        anchors.push({
          text,
          href,
        });
      }
    );

    console.log(
      `Total <a href> links: ${anchors.length}`
    );

    const uniqueUrls =
      new Set(
        anchors.map(
          item => item.href
        )
      );

    console.log(
      `Unique URLs: ${uniqueUrls.size}`
    );

    // ==========================================
    // CHECK WHETHER KPHCC CLINIC NAMES APPEAR
    // ==========================================

    const bodyText =
      this.normalize(
        $('body').text()
      );

    const matches = [];

    for (
      const clinic of clinics
    ) {
      const words =
        this.getImportantWords(
          clinic.name
        );

      if (
        words.length === 0
      ) {
        continue;
      }

      const matchedWords =
        words.filter(
          word =>
            bodyText.includes(
              word
            )
        );

      const ratio =
        matchedWords.length /
        words.length;

      /*
       * Diagnostic only.
       * This does NOT verify a clinic.
       */
      if (ratio >= 0.6) {
        matches.push({
          clinic:
            clinic.name,

          ratio,

          matchedWords,
        });
      }
    }

    console.log(
      `Possible KPHCC name matches in page text: ${matches.length}`
    );

    matches
      .slice(0, 20)
      .forEach(
        (match, index) => {
          console.log(
            `${index + 1}. ${match.clinic}`
          );

          console.log(
            `   Word match: ${Math.round(
              match.ratio * 100
            )}%`
          );

          console.log(
            `   Matched: ${match.matchedWords.join(
              ', '
            )}`
          );
        }
      );

    // ==========================================
    // SHOW SAMPLE RELEVANT LINKS
    // ==========================================

    const relevantLinks =
      anchors.filter(
        item => {
          const value =
            (
              item.text +
              ' ' +
              item.href
            ).toLowerCase();

          return (
            value.includes(
              'doctor'
            ) ||
            value.includes(
              'hospital'
            ) ||
            value.includes(
              'clinic'
            )
          );
        }
      );

    console.log(
      `Doctor/hospital/clinic-like links: ${relevantLinks.length}`
    );

    relevantLinks
      .slice(0, 15)
      .forEach(
        (item, index) => {
          console.log(
            `${index + 1}. ${
              item.text ||
              '[no anchor text]'
            }`
          );

          console.log(
            `   ${item.href}`
          );
        }
      );
  }

  async testPortalDiscovery() {
    console.log(
      '\n======================================'
    );

    console.log(
      'PORTAL DISCOVERY DIAGNOSTIC'
    );

    console.log(
      '======================================'
    );

    try {
      // ==========================================
      // GET REAL CLINICS AUTOMATICALLY
      // ==========================================

      console.log(
        '\nFetching KPHCC clinics automatically...'
      );

      const rawClinics =
        await this.crawlKPHCCClinics({
          city: 'Abbottabad',
          maxPages: 30,
        });

      const clinics =
        rawClinics.map(
          this.toHealthFacilityData
        );

      console.log(
        `\nKPHCC clinics available for comparison: ${clinics.length}`
      );

      if (
        clinics.length === 0
      ) {
        console.log(
          'No KPHCC clinics found.'
        );

        return;
      }

      /*
       * City is read from crawler data.
       * We are NOT typing a doctor's
       * or clinic's name here.
       */
      const city =
        clinics[0].city;

      const citySlug =
        this.slugify(city);

      console.log(
        `City obtained automatically: ${city}`
      );

      // ==========================================
      // GENERIC PORTAL LISTINGS
      // ==========================================

      const portals = [
        {
          name:
            'Healthwire Doctors',

          url:
            `https://healthwire.pk/doctors/${citySlug}`,
        },

        {
          name:
            'Marham Doctors',

          url:
            `https://www.marham.pk/doctors/${citySlug}`,
        },

        {
          name:
            'Marham Hospitals',

          url:
            `https://www.marham.pk/hospitals/${citySlug}`,
        },

        {
          name:
            'InstaCare Doctors',

          url:
            `https://instacare.pk/doctors/${citySlug}`,
        },

        {
          name:
            'InstaCare Hospitals',

          url:
            `https://instacare.pk/hospitals/${citySlug}`,
        },

        {
          name:
            'Oladoc',

          url:
            `https://oladoc.com/pakistan/${citySlug}`,
        },
      ];

      // ==========================================
      // INSPECT EACH PORTAL
      // ==========================================

      for (
        const portal of portals
      ) {
        console.log(
          `\nFetching ${portal.name}...`
        );

        const page =
          await this.fetchPortal(
            portal.url
          );

        this.inspectPage(
          portal,
          page,
          clinics
        );
      }

      // ==========================================
      // FINISH
      // ==========================================

      console.log(
        '\n======================================'
      );

      console.log(
        'DIAGNOSTIC FINISHED'
      );

      console.log(
        '======================================'
      );

      console.log(
        'MongoDB was NOT changed.'
      );

      console.log(
        'No clinic-specific data was manually entered.'
      );
    } catch (error) {
      console.error(
        '\n❌ PORTAL DIAGNOSTIC FAILED'
      );

      console.error(
        error.stack ||
        error.message
      );

      console.log(
        '\nMongoDB was NOT changed.'
      );
    }
  }
}

const instance = new TestPortalDiscovery();

instance.testPortalDiscovery();
