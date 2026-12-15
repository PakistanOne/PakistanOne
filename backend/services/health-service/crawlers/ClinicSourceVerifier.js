class ClinicSourceVerifier {
  // PLATFORM CONTACTS
  PLATFORM_DOMAINS = [
    'instacare.pk',
    'marham.pk',
    'healthwire.pk',
  ];

  cleanText(value) {
    return String(value || '')
      .replace(/\s+/g, ' ')
      .trim();
  }

  normalize(value) {
    return this.cleanText(value).toLowerCase();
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

  isPlatformContact(contact = {}) {
    const source =
      this.normalize(contact.source);

    return this.PLATFORM_DOMAINS.some(
      domain => source.includes(domain)
    );
  }

  // SOURCE RESULT
  createSourceResult({
    source,
    clinicName,
    address,
    phones = [],
    services = [],
    openingHours = null,
  }) {
    return {
      source: this.cleanText(source),
      clinicName: this.cleanText(clinicName),
      address: this.cleanText(address),

      phones: this.unique(phones),

      services: this.unique(services),

      openingHours:
        this.cleanText(openingHours) || null,
    };
  }

  // TIMING VERIFICATION
  verifyOpeningHours(sourceResults = []) {
    const available =
      sourceResults
        .filter(
          result =>
            this.cleanText(
              result.openingHours
            )
        )
        .map(result => ({
          source: result.source,
          value:
            this.cleanText(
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
        this.normalize(item.value);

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

  // PHONE VERIFICATION
  verifyPhones(sourceResults = []) {
    const candidates = [];

    for (const result of sourceResults) {
      for (
        const phone
        of result.phones || []
      ) {
        candidates.push({
          phone: this.cleanText(phone),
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
          !this.isPlatformContact({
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

      phones: this.unique(
        directCandidates.map(
          item => item.phone
        )
      ),

      evidence:
        directCandidates,
    };
  }

  // SERVICES
  verifyServices(sourceResults = []) {
    const services =
      this.unique(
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

  // MAIN VERIFIER
  verifyClinicSources(sourceResults = []) {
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
      this.verifyOpeningHours(
        sourceResults
      );

    const phones =
      this.verifyPhones(
        sourceResults
      );

    const services =
      this.verifyServices(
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
}

const instance = new ClinicSourceVerifier();

module.exports = {
  createSourceResult: instance.createSourceResult.bind(instance),
  verifyOpeningHours: instance.verifyOpeningHours.bind(instance),
  verifyPhones: instance.verifyPhones.bind(instance),
  verifyServices: instance.verifyServices.bind(instance),
  verifyClinicSources: instance.verifyClinicSources.bind(instance),
};
