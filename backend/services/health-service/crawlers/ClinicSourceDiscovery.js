const axios = require('axios');
const cheerio = require('cheerio');

class ClinicSourceDiscovery {
  // CONFIG
  REQUEST_TIMEOUT = 20000;
  REQUEST_HEADERS = {
    'User-Agent':
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) ' +
      'AppleWebKit/537.36 (KHTML, like Gecko) ' +
      'Chrome/124.0.0.0 Safari/537.36',
    Accept: 'text/html,application/xhtml+xml',
    'Accept-Language': 'en-US,en;q=0.9',
  };
  PORTALS = [
    {
      name: 'healthwire',
      domain: 'healthwire.pk',
      buildListingUrls(citySlug) {
        return [
          `https://healthwire.pk/doctors/${citySlug}`,
        ];
      },
    },
    {
      name: 'marham',
      domain: 'marham.pk',
      buildListingUrls(citySlug) {
        return [
          `https://www.marham.pk/doctors/${citySlug}`,
          `https://www.marham.pk/hospitals/${citySlug}`,
        ];
      },
    },
    {
      name: 'instacare',
      domain: 'instacare.pk',
      buildListingUrls(citySlug) {
        return [
          `https://instacare.pk/doctors/${citySlug}`,
          `https://instacare.pk/hospitals/${citySlug}`,
        ];
      },
    },
    {
      name: 'oladoc',
      domain: 'oladoc.com',
      buildListingUrls(citySlug) {
        return [
          `https://oladoc.com/pakistan/${citySlug}`,
        ];
      },
    },
  ];
  // MATCHING HELPERS
  GENERIC_WORDS = new Set([
    'clinic',
    'hospital',
    'medical',
    'center',
    'centre',
    'health',
    'care',
    'doctor',
    'doctors',
    'dr',
    'specialist',
    'specialists',
    'private',
    'general',
    'practice',
    'practitioner',
    'district',
    'pakistan',
    'gp',
  ]);
  // HTTP
  pageCache = new Map();

  // TEXT HELPERS
  cleanText(value) {
    return String(value || '')
      .replace(/\s+/g, ' ')
      .trim();
  }

  normalizeText(value) {
    return this.cleanText(value)
      .toLowerCase()
      .replace(/&amp;/g, ' and ')
      .replace(/&/g, ' and ')
      .replace(/[^a-z0-9\s]/g, ' ')
      .replace(/\s+/g, ' ')
      .trim();
  }

  slugify(value) {
    return this.normalizeText(value).replace(/\s+/g, '-');
  }

  unique(values = []) {
    return [
      ...new Set(
        values
          .map(this.cleanText.bind(this))
          .filter(Boolean)
      ),
    ];
  }

  normalizeUrl(href, baseUrl = null) {
    if (!href) {
      return null;
    }

    try {
      const url = baseUrl
        ? new URL(href, baseUrl)
        : new URL(href);

      if (
        url.protocol !== 'http:' &&
        url.protocol !== 'https:'
      ) {
        return null;
      }

      url.hash = '';

      [
        'utm_source',
        'utm_medium',
        'utm_campaign',
        'utm_term',
        'utm_content',
        'fbclid',
        'gclid',
      ].forEach(key => {
        url.searchParams.delete(key);
      });

      return url.href;
    } catch (_) {
      return null;
    }
  }

  getHostname(value) {
    try {
      return new URL(value)
        .hostname
        .toLowerCase()
        .replace(/^www\./, '');
    } catch (_) {
      return '';
    }
  }

  meaningfulWords(value) {
    return this.normalizeText(value)
      .split(' ')
      .filter(
        word =>
          word.length >= 3 &&
          !this.GENERIC_WORDS.has(word)
      );
  }

  overlapScore(expected, actual) {
    const expectedWords =
      this.meaningfulWords(expected);

    if (!expectedWords.length) {
      return 0;
    }

    const actualWords =
      new Set(this.meaningfulWords(actual));

    let matched = 0;

    for (const word of expectedWords) {
      if (actualWords.has(word)) {
        matched++;
      }
    }

    return matched / expectedWords.length;
  }

  /*
   * Strict identity comparison.
   *
   * Important:
   * "Syed Aaqib Shah"
   * must NOT become a strong match for
   * "Syed Javaid Hussain Shah"
   * just because Syed + Shah are shared.
   */
  strictIdentityScore(expected, actual) {
    const expectedWords =
      this.meaningfulWords(expected);

    const actualWords =
      this.meaningfulWords(actual);

    if (
      expectedWords.length === 0 ||
      actualWords.length === 0
    ) {
      return 0;
    }

    const actualSet =
      new Set(actualWords);

    const matchedWords =
      expectedWords.filter(
        word => actualSet.has(word)
      );

    const coverage =
      matchedWords.length /
      expectedWords.length;

    /*
     * For identities containing 2+ meaningful
     * words, all meaningful words are normally
     * expected to be present.
     */
    if (expectedWords.length >= 2) {
      if (
        matchedWords.length !==
        expectedWords.length
      ) {
        return coverage;
      }
    }

    return coverage;
  }

  // NAME VARIANTS
  getNameVariants(name) {
    const original = this.cleanText(name);

    if (!original) {
      return [];
    }

    const variants = [original];

    /*
     * Example:
     *
     * Asia Dental Clinic (Dr. Syed Aaqib Shah)
     *
     * becomes:
     * - complete facility name
     * - Dr. Syed Aaqib Shah
     * - Asia Dental Clinic
     */
    const bracketMatches =
      original.match(/\(([^)]+)\)/g) || [];

    for (const match of bracketMatches) {
      const inside = this.cleanText(
        match
          .replace(/^\(/, '')
          .replace(/\)$/, '')
      );

      if (inside) {
        variants.push(inside);
      }
    }

    const withoutBrackets =
      this.cleanText(
        original.replace(
          /\([^)]*\)/g,
          ' '
        )
      );

    if (withoutBrackets) {
      variants.push(withoutBrackets);
    }

    /*
     * Example:
     *
     * Dr. Rohi Gul Clinic
     * -> Dr. Rohi Gul
     * -> Rohi Gul
     */
    const withoutFacilityWords =
      this.cleanText(
        original.replace(
          /\b(clinic|hospital|medical center|medical centre)\b/gi,
          ' '
        )
      );

    if (withoutFacilityWords) {
      variants.push(
        withoutFacilityWords
      );
    }

    const withoutDoctorPrefix =
      this.cleanText(
        withoutFacilityWords.replace(
          /^dr\.?\s+/i,
          ''
        )
      );

    if (withoutDoctorPrefix) {
      variants.push(
        withoutDoctorPrefix
      );
    }

    return this.unique(variants);
  }

  getBestIdentityScore(clinicName, actualText) {
    const variants =
      this.getNameVariants(clinicName);

    let bestScore = 0;
    let bestVariant = null;

    for (const variant of variants) {
      const words =
        this.meaningfulWords(variant);

      /*
       * Ignore variants which have become
       * meaningless after generic words
       * were removed.
       */
      if (!words.length) {
        continue;
      }

      const score =
        this.strictIdentityScore(
          variant,
          actualText
        );

      if (score > bestScore) {
        bestScore = score;
        bestVariant = variant;
      }
    }

    return {
      score: bestScore,
      variant: bestVariant,
    };
  }

  async fetchPage(url) {
    const cached = this.pageCache.get(url);
    if (cached && Date.now() - cached.at < 5 * 60 * 1000) return cached.result;
    const result = this.fetchUncachedPage(url);
    this.pageCache.set(url, { at: Date.now(), result });
    return result;
  }

  async fetchUncachedPage(url) {
    try {
      const response =
        await axios.get(url, {
          timeout: this.REQUEST_TIMEOUT,
          maxRedirects: 5,
          headers: this.REQUEST_HEADERS,

          validateStatus(status) {
            return (
              status >= 200 &&
              status < 400
            );
          },
        });

      const finalUrl =
        response.request?.res
          ?.responseUrl || url;

      return {
        url:
          this.normalizeUrl(finalUrl) ||
          finalUrl,

        html:
          typeof response.data ===
          'string'
            ? response.data
            : String(
                response.data || ''
              ),
      };
    } catch (error) {
      console.warn(
        `Could not fetch ${url}: ${error.message}`
      );

      return null;
    }
  }

  // PORTAL DOMAIN CHECK
  belongsToPortal(url, portal) {
    const hostname =
      this.getHostname(url);

    return (
      hostname === portal.domain ||
      hostname.endsWith(
        `.${portal.domain}`
      )
    );
  }

  // CITY CHECK
  urlContainsWrongCity(url, expectedCity) {
    const normalizedCity =
      this.slugify(expectedCity);

    if (!normalizedCity) {
      return false;
    }

    let pathname = '';

    try {
      pathname =
        new URL(url)
          .pathname
          .toLowerCase();
    } catch (_) {
      return true;
    }

    /*
     * This is location protection only.
     * These are NOT clinic records.
     */
    const citySlugs = [
      'lahore',
      'karachi',
      'islamabad',
      'rawalpindi',
      'peshawar',
      'quetta',
      'multan',
      'faisalabad',
      'sialkot',
      'gujranwala',
      'hyderabad',
      'bahawalpur',
      'sargodha',
      'abbottabad',
    ];

    for (const city of citySlugs) {
      if (
        city !== normalizedCity &&
        (
          pathname.includes(
            `/${city}/`
          ) ||
          pathname.endsWith(
            `/${city}`
          )
        )
      ) {
        return true;
      }
    }

    return false;
  }

  // GENERIC / LISTING PAGE PROTECTION
  isLikelyGenericPage(url, clinic) {
    let pathname = '';

    try {
      pathname =
        new URL(url)
          .pathname
          .toLowerCase()
          .replace(/\/+$/, '');
    } catch (_) {
      return true;
    }

    const citySlug =
      this.slugify(clinic.city);

    const genericPaths = [
      `/doctors/${citySlug}`,
      `/hospitals/${citySlug}`,
      `/pakistan/${citySlug}`,
    ];

    if (
      genericPaths.includes(pathname)
    ) {
      return true;
    }

    return false;
  }

  // EXTRACT LINKS FROM LISTING
  extractCandidateLinks(html, baseUrl, portal, clinic) {
    const $ =
      cheerio.load(html);

    const results = [];

    $('a[href]').each(
      (_, element) => {
        const href =
          $(element).attr('href');

        const url =
          this.normalizeUrl(
            href,
            baseUrl
          );

        if (!url) {
          return;
        }

        if (
          !this.belongsToPortal(
            url,
            portal
          )
        ) {
          return;
        }

        if (
          this.urlContainsWrongCity(
            url,
            clinic.city
          )
        ) {
          return;
        }

        if (
          this.isLikelyGenericPage(
            url,
            clinic
          )
        ) {
          return;
        }

        const anchorText =
          this.cleanText(
            $(element).text()
          );

        const containerText =
          this.cleanText(
            $(element)
              .closest(
                'article, li, section, div'
              )
              .text()
          ).slice(0, 1500);

        const candidateText =
          [
            anchorText,
            containerText,
            url,
          ]
            .filter(Boolean)
            .join(' ');

        const identity =
          this.getBestIdentityScore(
            clinic.name,
            candidateText
          );

        /*
         * STRICT LISTING RULE:
         *
         * Do not open candidates where less
         * than 80% of the selected identity
         * is represented.
         */
        if (
          identity.score < 0.8
        ) {
          return;
        }

        results.push({
          url,

          portal:
            portal.name,

          anchorText,

          context:
            containerText,

          listingScore:
            Math.round(
              identity.score * 100
            ),

          matchedVariant:
            identity.variant,
        });
      }
    );

    const bestByUrl =
      new Map();

    for (const result of results) {
      const existing =
        bestByUrl.get(
          result.url
        );

      if (
        !existing ||
        result.listingScore >
          existing.listingScore
      ) {
        bestByUrl.set(
          result.url,
          result
        );
      }
    }

    return [
      ...bestByUrl.values(),
    ];
  }

  // PROFILE IDENTITY
  extractPageIdentity(html) {
    const $ =
      cheerio.load(html);

    const title =
      this.cleanText(
        $('title')
          .first()
          .text()
      );

    const h1 =
      this.cleanText(
        $('h1')
          .first()
          .text()
      );

    const description =
      this.cleanText(
        $('meta[name="description"]')
          .attr('content')
      );

    const canonical =
      this.cleanText(
        $('link[rel="canonical"]')
          .attr('href')
      );

    const bodyText =
      this.cleanText(
        $('body').text()
      ).slice(0, 60000);

    return {
      title,
      h1,
      description,
      canonical,
      bodyText,
    };
  }

  // VERIFY PROFILE
  scoreCandidate(clinic, page) {
    if (
      !clinic ||
      !page
    ) {
      return {
        score: 0,
        reasons: [],
        identityScore: 0,
        cityConfirmed: false,
        addressScore: 0,
      };
    }

    /*
     * Identity is deliberately checked
     * against title/H1/description/canonical
     * rather than the whole body.
     *
     * A doctor's name appearing somewhere in
     * recommendations must not prove identity.
     */
    const identityText =
      [
        page.title,
        page.h1,
        page.description,
        page.canonical,
      ]
        .filter(Boolean)
        .join(' ');

    const allText =
      [
        identityText,
        page.bodyText,
      ]
        .filter(Boolean)
        .join(' ');

    const identity =
      this.getBestIdentityScore(
        clinic.name,
        identityText
      );

    const bestNameScore =
      identity.score;

    const city =
      this.normalizeText(
        clinic.city
      );

    const normalizedPage =
      this.normalizeText(
        allText
      );

    const cityConfirmed =
      Boolean(
        city &&
        normalizedPage.includes(city)
      );

    const addressScore =
      this.overlapScore(
        clinic.address,
        allText
      );

    const reasons = [];

    /*
     * Name points.
     *
     * Partial identity is intentionally
     * not enough for final verification.
     */
    let score = 0;

    if (bestNameScore === 1) {
      score += 70;

      reasons.push(
        'exact-identity-word-match'
      );
    } else if (
      bestNameScore >= 0.8
    ) {
      score += 55;

      reasons.push(
        'strong-identity-match'
      );
    } else {
      reasons.push(
        'identity-match-too-weak'
      );
    }

    if (cityConfirmed) {
      score += 20;

      reasons.push(
        'city-match'
      );
    }

    if (
      addressScore >= 0.6
    ) {
      score += 10;

      reasons.push(
        'strong-address-match'
      );
    } else if (
      addressScore >= 0.35
    ) {
      score += 5;

      reasons.push(
        'partial-address-match'
      );
    }

    return {
      score,
      reasons,

      identityScore:
        Math.round(
          bestNameScore * 100
        ),

      matchedVariant:
        identity.variant,

      cityConfirmed,

      addressScore:
        Math.round(
          addressScore * 100
        ),
    };
  }

  // FINAL ACCEPTANCE RULE
  canVerifyCandidate(clinic, page, responseUrl) {
    const verification =
      this.scoreCandidate(
        clinic,
        page
      );

    // ==========================================
    // BASIC PAGE PROTECTION
    // ==========================================

    if (
      this.isLikelyGenericPage(
        responseUrl,
        clinic
      )
    ) {
      return {
        accepted: false,
        reason: 'generic-listing-page',
        verification,
      };
    }

    let pathname = '';

    try {
      pathname =
        new URL(responseUrl)
          .pathname
          .toLowerCase();
    } catch (_) {
      return {
        accepted: false,
        reason: 'invalid-profile-url',
        verification,
      };
    }

    /*
     * Reject category/service/condition pages.
     *
     * These pages can contain the clinic name
     * somewhere in their body but they are NOT
     * clinic/doctor profile pages.
     */
    const nonProfileSegments = [
      '/condition/',
      '/conditions/',
      '/all-services/',
      '/services/',
      '/service/',
      '/specialities/',
      '/specialties/',
      '/speciality/',
      '/specialty/',
      '/treatment/',
      '/treatments/',
      '/disease/',
      '/diseases/',
    ];

    if (
      nonProfileSegments.some(
        segment =>
          pathname.includes(segment)
      )
    ) {
      return {
        accepted: false,
        reason: 'not-a-profile-page',
        verification,
      };
    }

    // ==========================================
    // CITY IS ALWAYS REQUIRED
    // ==========================================

    if (
      !verification.cityConfirmed
    ) {
      return {
        accepted: false,
        reason:
          'city-not-confirmed-on-profile',
        verification,
      };
    }

    // ==========================================
    // DETERMINE RECORD TYPE
    // ==========================================

    const clinicName =
      this.cleanText(
        clinic.name
      );

    /*
     * If KPHCC gives us an explicit doctor
     * identity, we can safely verify against
     * a doctor profile.
     *
     * Examples are detected GENERICALLY:
     *
     * Dr. X Clinic
     * Something Clinic (Dr. X)
     *
     * No doctor's actual name is hard-coded.
     */
    const bracketDoctorMatch =
      clinicName.match(
        /\((dr\.?\s+[^)]+)\)/i
      );

    const leadingDoctorMatch =
      clinicName.match(
        /^(dr\.?\s+.+?)(?:\s+(?:clinic|specialist clinic|gp clinic))?$/i
      );

    let expectedDoctorName = null;

    if (bracketDoctorMatch) {
      expectedDoctorName =
        this.cleanText(
          bracketDoctorMatch[1]
        );
    } else if (
      /^dr\.?\s+/i.test(clinicName)
    ) {
      expectedDoctorName =
        this.cleanText(
          clinicName
            .replace(
              /\b(?:specialist\s+clinic|gp\s+clinic|clinic)\b.*$/i,
              ''
            )
        );
    }

    // ==========================================
    // DOCTOR-BASED RECORD
    // ==========================================

    if (expectedDoctorName) {
      const identityText =
        [
          page.title,
          page.h1,
          page.description,
          page.canonical,
        ]
          .filter(Boolean)
          .join(' ');

      const doctorScore =
        this.strictIdentityScore(
          expectedDoctorName,
          identityText
        );

      /*
       * For a doctor match, ALL meaningful
       * words in the KPHCC doctor name must
       * appear in the external page identity.
       *
       * This prevents:
       *
       * Syed Aaqib Shah
       *        ≠
       * Syed Javaid Hussain Shah
       */
      if (doctorScore < 1) {
        return {
          accepted: false,
          reason:
            'doctor-identity-not-exact',
          verification: {
            ...verification,

            doctorIdentityScore:
              Math.round(
                doctorScore * 100
              ),
          },
        };
      }

      return {
        accepted: true,
        reason:
          'verified-doctor-profile',

        verification: {
          ...verification,

          doctorIdentityScore:
            100,
        },
      };
    }

    // ==========================================
    // FACILITY-BASED RECORD
    // ==========================================

    /*
     * If there is NO explicit doctor identity,
     * this is a facility/clinic match.
     *
     * Facility names can be very generic:
     *
     * Al Shifa Clinic
     * Family Dental Clinic
     * Riaz Clinic
     *
     * Therefore name + city alone is NOT enough.
     */

    const identityText =
      [
        page.title,
        page.h1,
        page.description,
        page.canonical,
      ]
        .filter(Boolean)
        .join(' ');

    const facilityIdentity =
      this.getBestIdentityScore(
        clinic.name,
        identityText
      );

    // Facility name must be strong.
    if (
      facilityIdentity.score < 0.8
    ) {
      return {
        accepted: false,
        reason:
          'facility-name-match-too-weak',
        verification,
      };
    }

    /*
     * MOST IMPORTANT CHANGE:
     *
     * A facility record MUST also have
     * meaningful address evidence.
     *
     * Therefore:
     *
     * Al Shifa Clinic
     * Rais Khana Bazar
     *
     * cannot match:
     *
     * Shifa Physiotherapy Center
     * at some other location.
     */
    if (
      verification.addressScore < 35
    ) {
      return {
        accepted: false,
        reason:
          'facility-address-not-confirmed',
        verification,
      };
    }

    return {
      accepted: true,
      reason:
        'verified-facility-profile',
      verification,
    };
  }

  // DISCOVER FROM PORTAL
  async discoverFromPortal(clinic, portal) {
    const citySlug =
      this.slugify(
        clinic.city
      );

    if (!citySlug) {
      return [];
    }

    const listingUrls =
      portal.buildListingUrls(
        citySlug
      );

    const allCandidates = [];

    for (
      const listingUrl
      of listingUrls
    ) {
      console.log(
        `Checking ${portal.name}: ${listingUrl}`
      );

      const page =
        await this.fetchPage(
          listingUrl
        );

      if (!page) {
        continue;
      }

      const candidates =
        this.extractCandidateLinks(
          page.html,
          page.url,
          portal,
          clinic
        );

      allCandidates.push(
        ...candidates
      );
    }

    const bestByUrl =
      new Map();

    for (
      const candidate
      of allCandidates
    ) {
      const existing =
        bestByUrl.get(
          candidate.url
        );

      if (
        !existing ||
        candidate.listingScore >
          existing.listingScore
      ) {
        bestByUrl.set(
          candidate.url,
          candidate
        );
      }
    }

    return [
      ...bestByUrl.values(),
    ]
      .sort(
        (a, b) =>
          b.listingScore -
          a.listingScore
      )
      .slice(0, 12);
  }

  // MAIN DISCOVERY
  async discoverClinicSources(clinic) {
    if (
      !clinic ||
      !this.cleanText(clinic.name)
    ) {
      throw new Error(
        'Clinic with a valid name is required for source discovery.'
      );
    }

    if (
      !this.cleanText(clinic.city)
    ) {
      throw new Error(
        'Clinic city is required for source discovery.'
      );
    }

    console.log('');
    console.log(
      '======================================'
    );

    console.log(
      `SOURCE DISCOVERY: ${clinic.name}`
    );

    console.log(
      `Required city: ${clinic.city}`
    );

    console.log(
      '======================================'
    );

    const candidateMap =
      new Map();

    // ------------------------------
    // FIND CANDIDATES
    // ------------------------------

    for (const portal of this.PORTALS) {
      const candidates =
        await this.discoverFromPortal(
          clinic,
          portal
        );

      for (
        const candidate
        of candidates
      ) {
        const existing =
          candidateMap.get(
            candidate.url
          );

        if (
          !existing ||
          candidate.listingScore >
            existing.listingScore
        ) {
          candidateMap.set(
            candidate.url,
            candidate
          );
        }
      }
    }

    const candidates =
      [
        ...candidateMap.values(),
      ].sort(
        (a, b) =>
          b.listingScore -
          a.listingScore
      );

    console.log(
      `Candidate URLs found: ${candidates.length}`
    );

    // ------------------------------
    // VERIFY CANDIDATES
    // ------------------------------

    const verified = [];
    const rejected = [];

    for (
      const candidate
      of candidates
    ) {
      if (
        this.urlContainsWrongCity(
          candidate.url,
          clinic.city
        )
      ) {
        rejected.push({
          url:
            candidate.url,

          portal:
            candidate.portal,

          reason:
            'wrong-city-url',
        });

        continue;
      }

      if (
        this.isLikelyGenericPage(
          candidate.url,
          clinic
        )
      ) {
        rejected.push({
          url:
            candidate.url,

          portal:
            candidate.portal,

          reason:
            'generic-listing-page',
        });

        continue;
      }

      console.log(
        `Verifying: ${candidate.url}`
      );

      const response =
        await this.fetchPage(
          candidate.url
        );

      if (!response) {
        rejected.push({
          url:
            candidate.url,

          portal:
            candidate.portal,

          reason:
            'page-fetch-failed',
        });

        continue;
      }

      /*
       * Make sure redirect did not leave
       * the portal.
       */
      const portal =
        this.PORTALS.find(
          item =>
            item.name ===
            candidate.portal
        );

      if (
        portal &&
        !this.belongsToPortal(
          response.url,
          portal
        )
      ) {
        rejected.push({
          url:
            response.url,

          portal:
            candidate.portal,

          reason:
            'redirected-outside-portal',
        });

        console.log(
          '  REJECTED: redirected outside portal'
        );

        continue;
      }

      if (
        this.urlContainsWrongCity(
          response.url,
          clinic.city
        )
      ) {
        rejected.push({
          url:
            response.url,

          portal:
            candidate.portal,

          reason:
            'redirected-to-wrong-city',
        });

        console.log(
          '  REJECTED: wrong city'
        );

        continue;
      }

      const page =
        this.extractPageIdentity(
          response.html
        );

      const result =
        this.canVerifyCandidate(
          clinic,
          page,
          response.url
        );

      const verification =
        result.verification;

      if (result.accepted) {
        verified.push({
          url:
            response.url,

          domain:
            this.getHostname(
              response.url
            ),

          portal:
            candidate.portal,

          score:
            verification.score,

          identityScore:
            verification.identityScore,

          addressScore:
            verification.addressScore,

          matchedVariant:
            verification.matchedVariant,

          reasons:
            verification.reasons,
        });

        console.log(
          `  VERIFIED (${verification.score})`
        );

        console.log(
          `  Identity: ${verification.identityScore}%`
        );

        console.log(
          `  City confirmed: ${verification.cityConfirmed}`
        );
      } else {
        rejected.push({
          url:
            response.url,

          portal:
            candidate.portal,

          score:
            verification.score,

          identityScore:
            verification.identityScore,

          addressScore:
            verification.addressScore,

          matchedVariant:
            verification.matchedVariant,

          reasons:
            verification.reasons,

          reason:
            result.reason,
        });

        console.log(
          `  REJECTED: ${result.reason}`
        );

        console.log(
          `  Identity: ${verification.identityScore}%`
        );

        console.log(
          `  City confirmed: ${verification.cityConfirmed}`
        );
      }
    }

    // ------------------------------
    // BEST SOURCE PER DOMAIN
    // ------------------------------

    const bestByDomain =
      new Map();

    for (
      const result
      of verified
    ) {
      const existing =
        bestByDomain.get(
          result.domain
        );

      if (
        !existing ||
        result.score >
          existing.score
      ) {
        bestByDomain.set(
          result.domain,
          result
        );
      }
    }

    const finalVerified =
      [
        ...bestByDomain.values(),
      ].sort(
        (a, b) =>
          b.score -
          a.score
      );

    const verifiedSourceUrls =
      finalVerified.map(
        result => result.url
      );

    console.log('');

    console.log(
      `Verified sources: ${verifiedSourceUrls.length}`
    );

    verifiedSourceUrls.forEach(
      url =>
        console.log(
          `  ${url}`
        )
    );

    return {
      clinicId:
        clinic.facilityId ||
        null,

      clinicName:
        clinic.name,

      city:
        clinic.city,

      verifiedSourceUrls,

      verifiedSources:
        finalVerified,

      rejectedSources:
        rejected,
    };
  }

  // MULTIPLE CLINICS
  async discoverSourcesForClinics(clinics = []) {
    if (
      !Array.isArray(clinics)
    ) {
      throw new Error(
        'clinics must be an array.'
      );
    }

    const results = [];

    for (
      const clinic
      of clinics
    ) {
      try {
        const result =
          await this.discoverClinicSources(
            clinic
          );

        results.push(result);
      } catch (error) {
        console.error(
          `Source discovery failed for ${
            clinic?.name ||
            'unknown clinic'
          }: ${error.message}`
        );

        results.push({
          clinicId:
            clinic?.facilityId ||
            null,

          clinicName:
            clinic?.name ||
            null,

          city:
            clinic?.city ||
            null,

          verifiedSourceUrls:
            [],

          verifiedSources:
            [],

          rejectedSources:
            [],

          error:
            error.message,
        });
      }
    }

    return results;
  }

  // COMPATIBILITY HELPER
  buildSearchQueries(clinic) {
    if (
      !clinic ||
      !clinic.city
    ) {
      return [];
    }

    const citySlug =
      this.slugify(
        clinic.city
      );

    return this.PORTALS.flatMap(
      portal =>
        portal.buildListingUrls(
          citySlug
        )
    );
  }
}

const instance = new ClinicSourceDiscovery();

module.exports = {
  discoverClinicSources: instance.discoverClinicSources.bind(instance),
  discoverSourcesForClinics: instance.discoverSourcesForClinics.bind(instance),
  buildSearchQueries: instance.buildSearchQueries.bind(instance),
  scoreCandidate: instance.scoreCandidate.bind(instance),
};
