const {
  regexTemplates
} = require('./regexTemplates');

class RegexExtractor {
  regexTemplates = regexTemplates;

  // CLEAN EXTRACTED TEXT
  cleanExtractedValue(value) {
    if (!value || typeof value !== 'string') {
      return null;
    }

    const cleanedValue = value
      .replace(/\s+/g, ' ')
      .trim();

    return cleanedValue || null;
  }

  // FIND FIRST MATCH FOR ONE FIELD
  findFirstMatch(text, patterns) {
    if (
      !text ||
      typeof text !== 'string' ||
      !Array.isArray(patterns)
    ) {
      return null;
    }

    for (const pattern of patterns) {
      // Reset lastIndex just in case a global regex
      // is added to our templates in the future.
      pattern.lastIndex = 0;

      const match = text.match(pattern);

      if (match) {
        // If the regex contains a capture group,
        // use that captured value.
        //
        // Otherwise use the complete match.
        const value =
          match[1] !== undefined
            ? match[1]
            : match[0];

        const cleanedValue =
          this.cleanExtractedValue(value);

        if (cleanedValue) {
          return cleanedValue;
        }
      }
    }

    return null;
  }

  // EXTRACT DATA USING ALL REGEX TEMPLATES
  extractEducationData(websiteText) {
    if (
      !websiteText ||
      typeof websiteText !== 'string'
    ) {
      return {};
    }

    const extractedData = {};

    Object.entries(this.regexTemplates).forEach(
      ([fieldName, patterns]) => {
        const value = this.findFirstMatch(
          websiteText,
          patterns
        );

        // IMPORTANT:
        // We only add the field when something
        // was actually found.
        //
        // Missing information is NOT returned as null.
        // This helps protect existing MongoDB data.
        if (value) {
          extractedData[fieldName] = value;
        }
      }
    );

    return extractedData;
  }
}

const instance = new RegexExtractor();

module.exports = {
  cleanExtractedValue: instance.cleanExtractedValue.bind(instance),
  findFirstMatch: instance.findFirstMatch.bind(instance),
  extractEducationData: instance.extractEducationData.bind(instance),
};
