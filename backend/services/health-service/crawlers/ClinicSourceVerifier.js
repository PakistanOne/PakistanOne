function cleanText(value) {
  return String(value || '')
    .replace(/\s+/g, ' ')
    .trim();
}

function normalize(value) {
  return cleanText(value).toLowerCase();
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

// ==========================================
// PLATFORM CONTACTS
// ==========================================

const PLATFORM_DOMAINS = [
  'instacare.pk',
  'marham.pk',
  'healthwire.pk',
];

function isPlatformContact(contact = {}) {
  const source =
    normalize(contact.source);

  return PLATFORM_DOMAINS.some(
    domain => source.includes(domain)
  );
}

// ==========================================
// SOURCE RESULT
// ==========================================

function createSourceResult({
  source,
  clinicName,
  address,
  phones = [],
  services = [],
  openingHours = null,
}) {
  return {
    source: cleanText(source),
    clinicName: cleanText(clinicName),
    address: cleanText(address),

    phones: unique(phones),

    services: unique(services),

    openingHours:
      cleanText(openingHours) || null,
  };
}

// ==========================================
// TIMING VERIFICATION
// ==========================================

function verifyOpeningHours(
  sourceResults = []
) {
  const available =
    sourceResults
      .filter(
        result =>
          cleanText(
            result.openingHours
          )
      )
      .map(result => ({
        source: result.source,
        value:
          cleanText(
            result.openingHours
          ),
      }));

  if (available.length === 0) {
    return {
      status: 'missing',
      value: null,
      sources: [],
    };
  }

  const grouped = new Map();

  for (const item of available) {
    const key =
      normalize(item.value);

    if (!grouped.has(key)) {
      grouped.set(key, []);
    }

    grouped.get(key).push(
      item.source
    );
  }

  /*
   * If every source that provides timings
   * gives the same value, timing is verified.
   */
  if (grouped.size === 1) {
    return {
      status: 'verified',

      value:
        available[0].value,

      sources:
        available.map(
          item => item.source
        ),
    };
  }

  /*
   * IMPORTANT:
   * Do not silently select one timing when
   * different verified sources disagree.
   */
  return {
    status: 'conflict',
    value: null,
    candidates:
      available,
  };
}

// ==========================================
// PHONE VERIFICATION
// ==========================================

function verifyPhones(
  sourceResults = []
) {
  const candidates = [];

  for (const result of sourceResults) {
    for (
      const phone
      of result.phones || []
    ) {
      candidates.push({
        phone: cleanText(phone),
        source: result.source,
      });
    }
  }

  if (candidates.length === 0) {
    return {
      status: 'missing',
      phones: [],
      evidence: [],
    };
  }

  /*
   * For now platform-directory contacts are
   * NOT automatically treated as clinic
   * direct numbers.
   *
   * A later adapter may explicitly mark a
   * number as a verified direct clinic phone.
   */
  const directCandidates =
    candidates.filter(
      item =>
        !isPlatformContact({
          source: item.source,
        })
    );

  if (
    directCandidates.length === 0
  ) {
    return {
      status: 'unverified',
      phones: [],
      evidence: candidates,
    };
  }

  return {
    status: 'verified',

    phones: unique(
      directCandidates.map(
        item => item.phone
      )
    ),

    evidence:
      directCandidates,
  };
}

// ==========================================
// SERVICES
// ==========================================

function verifyServices(
  sourceResults = []
) {
  const services =
    unique(
      sourceResults.flatMap(
        result =>
          result.services || []
      )
    );

  return {
    status:
      services.length > 0
        ? 'available'
        : 'missing',

    services,
  };
}

// ==========================================
// MAIN VERIFIER
// ==========================================

function verifyClinicSources(
  sourceResults = []
) {
  if (
    !Array.isArray(
      sourceResults
    ) ||
    sourceResults.length === 0
  ) {
    return {
      valid: false,
      reason:
        'No source results supplied.',
    };
  }

  const openingHours =
    verifyOpeningHours(
      sourceResults
    );

  const phones =
    verifyPhones(
      sourceResults
    );

  const services =
    verifyServices(
      sourceResults
    );

  const conflicts = [];

  if (
    openingHours.status ===
    'conflict'
  ) {
    conflicts.push(
      'openingHours'
    );
  }

  return {
    valid:
      conflicts.length === 0,

    openingHours,

    phones,

    services,

    conflicts,

    sources:
      sourceResults.map(
        result => result.source
      ),
  };
}

module.exports = {
  createSourceResult,
  verifyOpeningHours,
  verifyPhones,
  verifyServices,
  verifyClinicSources,
};