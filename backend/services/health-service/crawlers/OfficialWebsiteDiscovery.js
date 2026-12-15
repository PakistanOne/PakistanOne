const axios = require('axios');
const cheerio = require('cheerio');

class OfficialWebsiteDiscovery {
  // SETTINGS
  REQUEST_TIMEOUT = 15000;
  PORTAL_DOMAINS = [
    'marham.pk',
    'oladoc.com',
    'instacare.pk',
    'instacare.com.pk',
    'healthwire.pk',
  ];
  IGNORE_DOMAINS = [
    'facebook.com',
    'instagram.com',
    'twitter.com',
    'x.com',
    'linkedin.com',
    'youtube.com',
    'youtu.be',
    'tiktok.com',

    'google.com',
    'googleapis.com',
    'googleusercontent.com',

    'apple.com',
    'apps.apple.com',

    'play.google.com',

    'pmdc.pk',
    'pmc.gov.pk',

    'whatsapp.com',
    'wa.me',
  ];

  // BASIC HELPERS
  normalizeText(value = '') {
    return String(value)
      .toLowerCase()
      .replace(/&/g, ' and ')
      .replace(/[^a-z0-9\s]/g, ' ')
      .replace(/\s+/g, ' ')
      .trim();
  }

  normalizeDomain(hostname = '') {
    return hostname
      .toLowerCase()
      .replace(/^www\./, '');
  }

  isHttpUrl(value) {
    return (
      typeof value === 'string' &&
      (
        value.startsWith('http://') ||
        value.startsWith('https://')
      )
    );
  }

  getDomain(url) {
    try {
      return this.normalizeDomain(
        new URL(url).hostname
      );
    } catch {
      return '';
    }
  }

  domainMatches(domain, blockedDomain) {
    return (
      domain === blockedDomain ||
      domain.endsWith(`.${blockedDomain}`)
    );
  }

  shouldIgnoreUrl(url) {
    const domain = this.getDomain(url);

    if (!domain) {
      return true;
    }

    for (const blocked of this.PORTAL_DOMAINS) {
      if (this.domainMatches(domain, blocked)) {
        return true;
      }
    }

    for (const blocked of this.IGNORE_DOMAINS) {
      if (this.domainMatches(domain, blocked)) {
        return true;
      }
    }

    return false;
  }

  // HOSPITAL NAME WORDS
  getImportantNameWords(name = '') {
    const stopWords = new Set([
      'hospital',
      'hospitals',
      'medical',
      'center',
      'centre',
      'clinic',
      'international',
      'teaching',
      'general',
      'health',
      'healthcare',
      'and',
      'the',
      'of',
      'project',
    ]);

    return this.normalizeText(name)
      .split(' ')
      .filter(word => {
        return (
          word.length >= 3 &&
          !stopWords.has(word)
        );
      });
  }

  // DOWNLOAD PAGE
  async fetchPage(url) {
    try {
      const response = await axios.get(url, {
        timeout: this.REQUEST_TIMEOUT,

        maxRedirects: 5,

        responseType: 'text',

        maxContentLength:
          5 * 1024 * 1024,

        headers: {
          'User-Agent':
            'Mozilla/5.0 PakistanOneHealthCrawler/1.0',

          Accept:
            'text/html,application/xhtml+xml',
        },

        validateStatus(status) {
          return status >= 200 && status < 400;
        },
      });

      return {
        ok: true,
        url:
          response.request?.res?.responseUrl ||
          url,
        html: response.data,
      };

    } catch (error) {

      return {
        ok: false,
        url,
        error:
          error.message,
      };
    }
  }

  // EXTRACT EXTERNAL LINKS FROM VERIFIED PORTAL
  async extractExternalCandidates(sourceUrl) {
    const page =
      await this.fetchPage(sourceUrl);

    if (!page.ok) {
      console.log(
        `   Could not read source: ${sourceUrl}`
      );

      return [];
    }

    const $ =
      cheerio.load(page.html);

    const sourceDomain =
      this.getDomain(sourceUrl);

    const candidates = [];


    $('a[href]').each(
      (_, element) => {

        const href =
          $(element).attr('href');

        const anchorText =
          $(element)
            .text()
            .replace(/\s+/g, ' ')
            .trim();


        if (!href) {
          return;
        }


        try {

          const absoluteUrl =
            new URL(
              href,
              sourceUrl
            );


          if (
            ![
              'http:',
              'https:',
            ].includes(
              absoluteUrl.protocol
            )
          ) {
            return;
          }


          absoluteUrl.hash = '';


          const candidateUrl =
            absoluteUrl.href;


          const candidateDomain =
            this.getDomain(candidateUrl);


          // Same portal domain
          if (
            candidateDomain ===
            sourceDomain
          ) {
            return;
          }


          // Ignore social/app/search/etc.
          if (
            this.shouldIgnoreUrl(
              candidateUrl
            )
          ) {
            return;
          }


          candidates.push({
            url:
              candidateUrl,

            domain:
              candidateDomain,

            anchorText,
          });

        } catch {
          // Invalid URL - ignore
        }
      }
    );


    // Remove duplicate domains.
    // Homepage/domain is enough for verification.

    const unique =
      new Map();


    for (const candidate of candidates) {

      if (
        !unique.has(
          candidate.domain
        )
      ) {

        unique.set(
          candidate.domain,
          candidate
        );
      }
    }


    return [
      ...unique.values(),
    ];
  }

  // VERIFY POSSIBLE OFFICIAL WEBSITE
  async verifyCandidate(candidate, hospital) {
    const candidateUrl =
      candidate.url;


    const page =
      await this.fetchPage(
        candidateUrl
      );


    if (!page.ok) {

      return {
        verified: false,
        score: 0,
        url:
          candidateUrl,
        reason:
          'website-not-accessible',
      };
    }


    const $ =
      cheerio.load(page.html);


    $('script, style, noscript, svg')
      .remove();


    const title =
      $('title')
        .first()
        .text()
        .replace(/\s+/g, ' ')
        .trim();


    const pageText =
      $('body')
        .text()
        .replace(/\s+/g, ' ')
        .trim()
        .slice(0, 120000);


    const combinedText =
      this.normalizeText(
        `${title} ${pageText}`
      );


    const hospitalName =
      this.normalizeText(
        hospital.name
      );


    const city =
      this.normalizeText(
        hospital.city ||
        hospital.district ||
        'Abbottabad'
      );


    const address =
      this.normalizeText(
        hospital.address || ''
      );


    const importantWords =
      this.getImportantNameWords(
        hospital.name
      );


    let score = 0;

    const evidence = [];


    // =================================================
    // 1. Full hospital name
    // =================================================

    if (
      hospitalName &&
      combinedText.includes(
        hospitalName
      )
    ) {
      score += 55;

      evidence.push(
        'full-hospital-name'
      );
    }


    // =================================================
    // 2. Important hospital name words
    // =================================================

    let matchedWords = 0;


    for (
      const word of importantWords
    ) {

      if (
        combinedText.includes(
          word
        )
      ) {
        matchedWords++;
      }
    }


    if (
      importantWords.length > 0
    ) {

      const ratio =
        matchedWords /
        importantWords.length;


      if (ratio >= 0.8) {

        score += 35;

        evidence.push(
          'strong-name-match'
        );

      } else if (ratio >= 0.5) {

        score += 20;

        evidence.push(
          'partial-name-match'
        );
      }
    }


    // =================================================
    // 3. City
    // =================================================

    const cityConfirmed =
      city &&
      combinedText.includes(
        city
      );


    if (cityConfirmed) {

      score += 20;

      evidence.push(
        'city-match'
      );
    }


    // =================================================
    // 4. Address words
    // =================================================

    if (address) {

      const addressWords =
        address
          .split(' ')
          .filter(
            word =>
              word.length >= 5
          );


      let addressMatches = 0;


      for (
        const word of addressWords
      ) {

        if (
          combinedText.includes(
            word
          )
        ) {
          addressMatches++;
        }
      }


      if (
        addressWords.length > 0
      ) {

        const ratio =
          addressMatches /
          addressWords.length;


        if (ratio >= 0.5) {

          score += 20;

          evidence.push(
            'address-match'
          );

        } else if (
          ratio >= 0.25
        ) {

          score += 10;

          evidence.push(
            'partial-address-match'
          );
        }
      }
    }


    // =================================================
    // 5. Hospital-type evidence
    // =================================================

    const medicalWords = [
      'hospital',
      'doctor',
      'doctors',
      'patient',
      'department',
      'departments',
      'emergency',
      'medical',
      'health',
      'appointment',
    ];


    let medicalMatches = 0;


    for (
      const word of medicalWords
    ) {

      if (
        combinedText.includes(
          word
        )
      ) {
        medicalMatches++;
      }
    }


    if (
      medicalMatches >= 3
    ) {

      score += 10;

      evidence.push(
        'hospital-content'
      );
    }


    // =================================================
    // FINAL VERIFICATION
    // =================================================

    const nameEvidence =
      evidence.includes(
        'full-hospital-name'
      ) ||
      evidence.includes(
        'strong-name-match'
      );


    const verified =
      score >= 65 &&
      nameEvidence &&
      cityConfirmed;


    return {
      verified,

      score,

      url:
        page.url,

      domain:
        this.getDomain(
          page.url
        ),

      title,

      evidence,
    };
  }

  // MAIN FUNCTION
  async discoverOfficialWebsite({
    hospital,
    sourceUrls = [],
  }) {

    console.log('');
    console.log(
      '======================================'
    );

    console.log(
      'OFFICIAL WEBSITE DISCOVERY'
    );

    console.log(
      '======================================'
    );

    console.log(
      `Hospital: ${hospital.name}`
    );

    console.log(
      `City: ${
        hospital.city ||
        hospital.district ||
        'Abbottabad'
      }`
    );

    console.log(
      `Verified source pages supplied: ${sourceUrls.length}`
    );


    if (
      !Array.isArray(sourceUrls) ||
      sourceUrls.length === 0
    ) {

      console.log(
        '⚠️ No verified source pages available.'
      );

      return {
        website: null,
        verified: false,
        candidatesChecked: 0,
        reason:
          'no-verified-source-pages',
      };
    }


    // =================================================
    // COLLECT CANDIDATES FROM ALL VERIFIED SOURCES
    // =================================================

    const candidateMap =
      new Map();


    for (
      const sourceUrl of sourceUrls
    ) {

      if (
        !this.isHttpUrl(sourceUrl)
      ) {
        continue;
      }


      console.log('');
      console.log(
        `Checking verified source: ${sourceUrl}`
      );


      const candidates =
        await this.extractExternalCandidates(
          sourceUrl
        );


      console.log(
        `External candidate domains: ${candidates.length}`
      );


      for (
        const candidate of candidates
      ) {

        if (
          !candidateMap.has(
            candidate.domain
          )
        ) {

          candidateMap.set(
            candidate.domain,
            candidate
          );
        }
      }
    }


    const candidates =
      [...candidateMap.values()];


    console.log('');
    console.log(
      `Unique candidate websites: ${candidates.length}`
    );


    if (
      candidates.length === 0
    ) {

      console.log(
        '⚠️ No external website candidate found.'
      );

      return {
        website: null,
        verified: false,
        candidatesChecked: 0,
        reason:
          'no-external-candidates',
      };
    }


    // =================================================
    // VERIFY CANDIDATES
    // =================================================

    const verificationResults =
      [];


    for (
      const candidate of candidates
    ) {

      console.log('');
      console.log(
        `Testing candidate: ${candidate.url}`
      );


      const result =
        await this.verifyCandidate(
          candidate,
          hospital
        );


      verificationResults.push(
        result
      );


      console.log(
        `   Score: ${result.score}`
      );

      console.log(
        `   Verified: ${result.verified}`
      );


      if (
        result.evidence &&
        result.evidence.length
      ) {

        console.log(
          `   Evidence: ${result.evidence.join(', ')}`
        );
      }
    }


    // Highest score first

    verificationResults.sort(
      (a, b) =>
        b.score - a.score
    );


    const winner =
      verificationResults.find(
        result =>
          result.verified
      );


    console.log('');
    console.log(
      '--------------------------------------'
    );

    console.log(
      'OFFICIAL WEBSITE DISCOVERY RESULT'
    );

    console.log(
      '--------------------------------------'
    );


    if (winner) {

      console.log(
        `✅ Official website verified: ${winner.url}`
      );

      console.log(
        `Verification score: ${winner.score}`
      );

      return {
        website:
          winner.url,

        verified:
          true,

        score:
          winner.score,

        evidence:
          winner.evidence,

        candidatesChecked:
          verificationResults.length,

        candidates:
          verificationResults,
      };
    }


    console.log(
      '⚠️ No official website could be verified from available sources.'
    );


    return {
      website: null,

      verified: false,

      candidatesChecked:
        verificationResults.length,

      candidates:
        verificationResults,

      reason:
        'no-candidate-passed-verification',
    };
  }
}

const instance = new OfficialWebsiteDiscovery();

module.exports = {
  discoverOfficialWebsite: instance.discoverOfficialWebsite.bind(instance),
  extractExternalCandidates: instance.extractExternalCandidates.bind(instance),
  verifyCandidate: instance.verifyCandidate.bind(instance),
};
