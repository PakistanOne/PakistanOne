

class ComsatsMapper {
  // COMSATS DATA MAPPER
  //
  // Converts data returned by comsatsScraper.js
  // into fields used by our Institute MongoDB schema.
  //
  // This file:
  // - DOES NOT scrape websites
  // - DOES NOT connect to MongoDB
  // - DOES NOT update MongoDB
  mapComsatsData(scrapedData) {
    if (
      !scrapedData ||
      typeof scrapedData !== 'object' ||
      Array.isArray(scrapedData)
    ) {
      return {};
    }

    // ------------------------------------------------
    // ADMISSION OPEN DATE
    // ------------------------------------------------

    const admissionOpenDate =
      scrapedData.admissionOpenDate
        ? new Date(scrapedData.admissionOpenDate)
        : null;

    // ------------------------------------------------
    // APPLICATION DEADLINE
    // ------------------------------------------------

    const applicationDeadline =
      scrapedData.applicationDeadline
        ? new Date(scrapedData.applicationDeadline)
        : null;

    // ------------------------------------------------
    // FIND NEXT UPCOMING NAT TEST
    // ------------------------------------------------
    //
    // COMSATS may publish several NAT tests.
    //
    // We do NOT simply take the first NAT test.
    //
    // Instead:
    // 1. Keep NAT tests only.
    // 2. Ignore tests without a valid date.
    // 3. Ignore tests that have already passed.
    // 4. Sort upcoming tests by date.
    // 5. Use the nearest upcoming NAT test.
    //
    // If every NAT test has already passed,
    // entryTestDate stays null.
    //
    // Our safe updater will then preserve the
    // existing MongoDB entryTestDate.
    // ------------------------------------------------

    let entryTestDate = null;

    if (Array.isArray(scrapedData.entryTests)) {
      const now = new Date();

      const upcomingNatTests = scrapedData.entryTests
        .filter((test) => {
          if (
            !test ||
            !test.testType ||
            !test.testType.startsWith('NAT') ||
            !test.testDate
          ) {
            return false;
          }

          const testDate = new Date(test.testDate);

          if (Number.isNaN(testDate.getTime())) {
            return false;
          }

          return testDate >= now;
        })
        .sort(
          (a, b) =>
            new Date(a.testDate) -
            new Date(b.testDate)
        );

      if (upcomingNatTests.length > 0) {
        entryTestDate = new Date(
          upcomingNatTests[0].testDate
        );
      }
    }

    // ------------------------------------------------
    // ADMISSION STATUS
    // ------------------------------------------------

    let admissionStatus = null;

    if (
      applicationDeadline &&
      !Number.isNaN(applicationDeadline.getTime())
    ) {
      admissionStatus =
        new Date() <= applicationDeadline
          ? 'open'
          : 'closed';
    }

    // ------------------------------------------------
    // RETURN DATA USING INSTITUTE FIELD NAMES
    // ------------------------------------------------

    return {
      admissionOpenDate,

      lastDateToApplyDate:
        applicationDeadline,

      lastDateToApply:
        applicationDeadline &&
        !Number.isNaN(applicationDeadline.getTime())
          ? applicationDeadline.toISOString()
          : null,

      entryTestDate,

      admissionStatus
    };
  }
}

const instance = new ComsatsMapper();

module.exports = {
  mapComsatsData: instance.mapComsatsData.bind(instance),
};
