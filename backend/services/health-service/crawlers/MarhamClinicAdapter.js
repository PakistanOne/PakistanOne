const axios = require('axios');
const cheerio = require('cheerio');

function cleanText(value) {
  return String(value || '')
    .replace(/\s+/g, ' ')
    .trim();
}

function unique(values = []) {
  return [
    ...new Set(
      values
        .map(cleanText)
        .filter(Boolean)
    ),
  ];
}

function isMarhamUrl(url) {
  try {
    const hostname = new URL(url)
      .hostname
      .toLowerCase()
      .replace(/^www\./, '');

    return (
      hostname === 'marham.pk' ||
      hostname.endsWith('.marham.pk')
    );
  } catch (_) {
    return false;
  }
}

// ==================================================
// JSON-LD
// ==================================================

function getJsonLdObjects($) {
  const objects = [];

  $('script[type="application/ld+json"]').each(
    (_, element) => {
      try {
        const raw = $(element).html();

        if (!raw) {
          return;
        }

        const parsed = JSON.parse(raw);

        if (Array.isArray(parsed)) {
          objects.push(...parsed);
        } else {
          objects.push(parsed);
        }
      } catch (_) {
        // Ignore malformed JSON-LD.
      }
    }
  );

  return objects;
}

function flattenJsonLd(items = []) {
  const output = [];

  function visit(value) {
    if (!value) {
      return;
    }

    if (Array.isArray(value)) {
      value.forEach(visit);
      return;
    }

    if (typeof value !== 'object') {
      return;
    }

    output.push(value);

    if (value['@graph']) {
      visit(value['@graph']);
    }
  }

  visit(items);

  return output;
}

// ==================================================
// SERVICES
// ==================================================

function extractServices($) {
  const services = [];

  $('h1, h2, h3, h4, h5').each(
    (_, heading) => {
      const headingText = cleanText(
        $(heading).text()
      ).toLowerCase();

      if (headingText !== 'services') {
        return;
      }

      let current = $(heading).next();

      while (current.length) {
        if (
          current.is(
            'h1, h2, h3, h4, h5'
          )
        ) {
          break;
        }

        current
          .find('li')
          .addBack('li')
          .each((_, element) => {
            const text = cleanText(
              $(element).text()
            );

            if (
              text &&
              text.length >= 3 &&
              text.length <= 150 &&
              !/show more|show less/i.test(text)
            ) {
              services.push(text);
            }
          });

        current = current.next();
      }
    }
  );

  return unique(services);
}

// ==================================================
// PRACTICE SECTION
// ==================================================

function getPracticeText($) {
  let result = '';

  $('h1, h2, h3, h4, h5').each(
    (_, heading) => {
      if (result) {
        return;
      }

      const headingText = cleanText(
        $(heading).text()
      ).toLowerCase();

      if (
        !headingText.includes(
          'practice address and timings'
        )
      ) {
        return;
      }

      const pieces = [
        cleanText($(heading).text()),
      ];

      let current = $(heading).next();

      for (
        let i = 0;
        i < 15 && current.length;
        i++
      ) {
        if (
          current.is(
            'h1, h2, h3, h4, h5'
          )
        ) {
          break;
        }

        const text = cleanText(
          current.text()
        );

        if (text) {
          pieces.push(text);
        }

        current = current.next();
      }

      result = cleanText(
        pieces.join(' ')
      );
    }
  );

  /*
   * Fallback only for the practice section
   * marker. We stop before unrelated sections.
   */
  if (!result) {
    const bodyText = cleanText(
      $('body').text()
    );

    const match = bodyText.match(
      /Practice Address and Timings\s+(.+?)(?=Services|About|Reviews|FAQs|Frequently Asked|$)/i
    );

    if (match) {
      result = cleanText(match[1]);
    }
  }

  return result;
}

// ==================================================
// CLINIC NAME
// ==================================================

function extractClinicName($) {
  const practiceText =
    getPracticeText($);

  if (!practiceText) {
    return null;
  }

  const match = practiceText.match(
    /(?:Practice Address and Timings\s*)?(.+?)\s+Area:/i
  );

  return match
    ? cleanText(match[1])
    : null;
}

// ==================================================
// PRACTICE AREA / ADDRESS
// ==================================================

function extractPracticeArea($) {
  const practiceText =
    getPracticeText($);

  if (!practiceText) {
    return null;
  }

  /*
   * Extract only the value following Area:
   * and stop before fee/timing labels.
   */
  const match = practiceText.match(
    /Area:\s*(.+?)(?=\s+(?:Rs\.?|PKR|Fee|Available Timings|Mon\b|Tue\b|Wed\b|Thu\b|Fri\b|Sat\b|Sun\b)|$)/i
  );

  if (!match) {
    return null;
  }

  const area = cleanText(match[1]);

  return area || null;
}

// ==================================================
// OPENING / PRACTICE HOURS
// ==================================================

function extractOpeningHours($) {
  const practiceText =
    getPracticeText($);

  if (!practiceText) {
    return null;
  }

  const dayMap = {
    Mon: 'Monday',
    Tue: 'Tuesday',
    Wed: 'Wednesday',
    Thu: 'Thursday',
    Fri: 'Friday',
    Sat: 'Saturday',
    Sun: 'Sunday',
  };

  const results = [];

  for (
    const [shortDay, fullDay]
    of Object.entries(dayMap)
  ) {
    const regex = new RegExp(
      `\\b${shortDay}\\s+(\\d{1,2}:\\d{2}\\s*(?:AM|PM))\\s*-\\s*(\\d{1,2}:\\d{2}\\s*(?:AM|PM))`,
      'i'
    );

    const match =
      practiceText.match(regex);

    if (match) {
      results.push(
        `${fullDay}: ${cleanText(
          match[1]
        ).toUpperCase()} - ${cleanText(
          match[2]
        ).toUpperCase()}`
      );
    }
  }

  const cleaned = unique(results);

  return cleaned.length
    ? cleaned.join(' | ')
    : null;
}

// ==================================================
// SPECIALTY
// ==================================================

function extractSpecialty(
  $,
  sourceUrl
) {
  /*
   * First preference:
   * Doctor specialty encoded in Marham's
   * doctor-profile URL.
   *
   * Example:
   * /doctors/abbottabad/general-physician/...
   */

  try {
    const pathname =
      new URL(sourceUrl).pathname;

    const match = pathname.match(
      /\/doctors\/[^/]+\/([^/]+)\//i
    );

    if (match) {
      const value = cleanText(
        match[1]
          .replace(/-/g, ' ')
          .replace(/\b\w/g, char =>
            char.toUpperCase()
          )
      );

      if (value) {
        return value;
      }
    }
  } catch (_) {
    // Continue to structured-data fallback.
  }

  /*
   * Second preference:
   * JSON-LD medicalSpecialty.
   */

  const jsonObjects =
    flattenJsonLd(
      getJsonLdObjects($)
    );

  for (const object of jsonObjects) {
    const specialty =
      object.medicalSpecialty;

    if (typeof specialty === 'string') {
      const cleaned =
        cleanText(specialty);

      if (cleaned) {
        return cleaned;
      }
    }

    if (
      Array.isArray(specialty) &&
      specialty.length
    ) {
      const cleaned =
        cleanText(specialty[0]);

      if (cleaned) {
        return cleaned;
      }
    }
  }

  return null;
}

// ==================================================
// QUALIFICATIONS
// ==================================================

function extractQualifications($) {
  /*
   * Do NOT use an unlimited MBBS regex.
   * Search small visible elements near the
   * doctor's profile instead.
   */

  const qualificationPattern =
    /\b(MBBS|BDS|MCPS|FCPS|FRCS|MRCP|MRCGP|MD|MS|DCH|DGO|Diploma|Dip\s*\([^)]+\))\b/i;

  const values = [];

  $('p, li, span, div').each(
    (_, element) => {
      const $element = $(element);

      /*
       * Ignore large containers. We want
       * leaf/small elements only.
       */
      if (
        $element.children().length > 3
      ) {
        return;
      }

      const text = cleanText(
        $element.text()
      );

      if (
        !text ||
        text.length > 150 ||
        !qualificationPattern.test(text)
      ) {
        return;
      }

      /*
       * Pull individual qualification tokens,
       * not the entire surrounding sentence.
       */
      const matches = text.match(
        /\b(?:MBBS|BDS|MCPS|FCPS|FRCS|MRCP|MRCGP|MD|MS|DCH|DGO|Dip\s*\([^)]+\)|Diploma(?:\s+in\s+[A-Za-z ]+)?)\b/gi
      );

      if (matches) {
        values.push(...matches);
      }
    }
  );

  return unique(values);
}

// ==================================================
// CONSULTATION FEE
// ==================================================

function extractConsultationFee($) {
  /*
   * Fee belongs to the practice section,
   * therefore don't scan the whole website.
   */

  const practiceText =
    getPracticeText($);

  if (!practiceText) {
    return null;
  }

  const match =
    practiceText.match(
      /\b(?:Rs\.?|PKR)\s*([\d,]+)\b/i
    );

  if (!match) {
    return null;
  }

  return Number(
    match[1].replace(/,/g, '')
  );
}

// ==================================================
// MAIN ADAPTER
// ==================================================

async function crawlMarhamClinic(
  sourceUrl
) {
  if (!isMarhamUrl(sourceUrl)) {
    throw new Error(
      'MarhamClinicAdapter only accepts marham.pk URLs.'
    );
  }

  const response =
    await axios.get(
      sourceUrl,
      {
        timeout: 20000,
        maxRedirects: 5,

        headers: {
          'User-Agent':
            'Mozilla/5.0 (compatible; PakistanOneHealthCrawler/1.0)',

          Accept:
            'text/html,application/xhtml+xml',

          'Accept-Language':
            'en-US,en;q=0.9',
        },
      }
    );

  const $ =
    cheerio.load(response.data);

  const clinicName =
    extractClinicName($);

  const address =
    extractPracticeArea($);

  const openingHours =
    extractOpeningHours($);

  const services =
    extractServices($);

  const specialty =
    extractSpecialty(
      $,
      sourceUrl
    );

  const qualifications =
    extractQualifications($);

  const consultationFee =
    extractConsultationFee($);

  return {
    sourceType: 'marham',

    sourceUrl,

    clinicName,

    address,

    openingHours,

    services,

    specialty,

    qualifications,

    consultationFee,

    /*
     * Do not convert Marham's platform
     * helpline into a clinic phone.
     */
    phones: [],

    emails: [],

    website: null,
  };
}

module.exports = {
  crawlMarhamClinic,
};