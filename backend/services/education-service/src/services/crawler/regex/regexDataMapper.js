

class RegexDataMapper {
  // REGEX DATA MAPPER
  //
  // PURPOSE:
  //
  // Convert generic regex crawler output into fields
  // that match our Institute MongoDB schema.
  //
  // Example:
  //
  // Generic crawler:
  //
  // {
  //   email: "registrar@aust.edu.pk",
  //   phone: "0992811720",
  //   admissionStatus: "open",
  //   scholarship: "Merit-Based Scholarships Available"
  // }
  //
  // becomes:
  //
  // {
  //   email: "registrar@aust.edu.pk",
  //   admissionsContact: "0992811720",
  //   admissionStatus: "open",
  //   scholarships: [
  //     {
  //       name: "Merit-Based Scholarship",
  //       type: "merit",
  //       description: "Merit-Based Scholarships Available"
  //     }
  //   ]
  // }
  //
  // IMPORTANT:
  //
  // This mapper DOES NOT write anything to MongoDB.
  //
  // It only prepares data.
  // BASIC HELPER
  hasValue(value) {
    return (
      value !== undefined &&
      value !== null &&
      value !== ''
    );
  }

  // DATE HELPER
  //
  // Converts crawler date text such as:
  //
  // "31st July 2026"
  // "20 August 2026"
  // "August 20, 2026"
  //
  // into a real JavaScript Date.
  //
  // Returns null if the value cannot safely be parsed.
  parseCrawlerDate(value) {

    if (!this.hasValue(value)) {
      return null;
    }

    // Already a valid Date
    if (value instanceof Date) {

      if (!Number.isNaN(value.getTime())) {
        return value;
      }

      return null;
    }

    if (typeof value !== 'string') {
      return null;
    }

    let cleaned =
      value.trim();

    // Remove ordinal suffixes:
    // 1st → 1
    // 2nd → 2
    // 3rd → 3
    // 31st → 31

    cleaned =
      cleaned.replace(
        /(\d{1,2})(st|nd|rd|th)/gi,
        '$1'
      );

    const parsedDate =
      new Date(cleaned);

    if (
      Number.isNaN(
        parsedDate.getTime()
      )
    ) {
      return null;
    }

    return parsedDate;
  }

  // MAP SCHOLARSHIP
  mapScholarship(scholarshipText) {
    if (
      typeof scholarshipText !== 'string' ||
      !scholarshipText.trim()
    ) {
      return null;
    }

    const text =
      scholarshipText.trim();

    const lowerText =
      text.toLowerCase();

    let type = 'other';
    let name = 'Scholarship';

    // ----------------------------------------------
    // MERIT SCHOLARSHIP
    // ----------------------------------------------

    if (
      lowerText.includes('merit')
    ) {
      type = 'merit';

      name =
        'Merit-Based Scholarship';
    }

    // ----------------------------------------------
    // NEED-BASED SCHOLARSHIP
    // ----------------------------------------------

    else if (
      lowerText.includes('need')
    ) {
      type = 'need-based';

      name =
        'Need-Based Scholarship';
    }

    // ----------------------------------------------
    // FINANCIAL ASSISTANCE
    // ----------------------------------------------

    else if (
      lowerText.includes(
        'financial assistance'
      ) ||
      lowerText.includes(
        'financial aid'
      )
    ) {
      type = 'need-based';

      name =
        'Financial Assistance';
    }

    return {
      name,
      type,
      description: text
    };
  }

  // MAP GENERIC REGEX DATA
  mapRegexDataToInstitute(extractedData) {
    if (
      !extractedData ||
      typeof extractedData !== 'object' ||
      Array.isArray(extractedData)
    ) {
      return {};
    }

    const mappedData = {};


    // ------------------------------------------------
    // EMAIL
    // ------------------------------------------------

    if (
      this.hasValue(extractedData.email)
    ) {
      mappedData.email =
        extractedData.email;
    }


    // ------------------------------------------------
    // PHONE
    // ------------------------------------------------
    //
    // Generic crawler calls it:
    //
    // phone
    //
    // Institute schema calls it:
    //
    // admissionsContact
    //
    // ------------------------------------------------

    if (
      this.hasValue(extractedData.phone)
    ) {
      mappedData.admissionsContact =
        extractedData.phone;
    }


    // ------------------------------------------------
    // ADMISSION STATUS
    // ------------------------------------------------

    if (
      this.hasValue(
        extractedData.admissionStatus
      )
    ) {
      mappedData.admissionStatus =
        extractedData.admissionStatus;
    }


    // ------------------------------------------------
    // ADMISSION OPEN DATE
    // ------------------------------------------------
    //
    // We only map this if the crawler actually
    // extracted a validated date.
    //
    // ------------------------------------------------

    if (
      this.hasValue(
        extractedData.admissionOpenDate
      )
    ) {
      mappedData.admissionOpenDate =
        extractedData.admissionOpenDate;
    }


    // ------------------------------------------------
    // APPLICATION DEADLINE
    // ------------------------------------------------
    //
    // Generic regex field:
    //
    // admissionDeadline
    //
    // Institute schema:
    //
    // lastDateToApply
    // lastDateToApplyDate
    //
    // ------------------------------------------------

   if (
    this.hasValue(
      extractedData.admissionDeadline
    )
  ) {

    // Keep the original human-readable text.
    mappedData.lastDateToApply =
      extractedData.admissionDeadline;


    // Convert separately for MongoDB Date field.
    const parsedDeadline =
      this.parseCrawlerDate(
        extractedData.admissionDeadline
      );


    // Only add the Date field when parsing succeeded.
    // Never put an invalid date into MongoDB.
    if (parsedDeadline) {

      mappedData.lastDateToApplyDate =
        parsedDeadline;

    }
  }

    // ------------------------------------------------
    // ENTRY TEST DATE
    // ------------------------------------------------

    if (
      this.hasValue(
        extractedData.entryTestDate
      )
    ) {
      mappedData.entryTestDate =
        extractedData.entryTestDate;
    }


    // ------------------------------------------------
    // SCHOLARSHIP
    // ------------------------------------------------

    if (
      this.hasValue(
        extractedData.scholarship
      )
    ) {
      const scholarship =
        this.mapScholarship(
          extractedData.scholarship
        );

      if (scholarship) {
        mappedData.scholarships = [
          scholarship
        ];
      }
    }


    // ------------------------------------------------
    // RETURN ONLY FOUND DATA
    // ------------------------------------------------
    //
    // Notice that we do NOT add:
    //
    // null
    // undefined
    // empty arrays
    // empty strings
    //
    // for missing fields.
    //
    // That is intentional.
    //
    // ------------------------------------------------

    return mappedData;
  }
}

const instance = new RegexDataMapper();

module.exports = {
  hasValue: instance.hasValue.bind(instance),
  mapScholarship: instance.mapScholarship.bind(instance),
  mapRegexDataToInstitute: instance.mapRegexDataToInstitute.bind(instance),
};
