// --------------------------------------------------
// GENERIC REGEX EXTRACTOR
// --------------------------------------------------
//
// This file receives website text and tries the
// reusable patterns from regexTemplates.js.
//
// It does NOT:
// - visit websites
// - connect to MongoDB
// - update MongoDB
//
// Its only job is:
// WEBSITE TEXT -> REGEX -> EXTRACTED DATA
// --------------------------------------------------

const {
  regexTemplates
} = require('./regexTemplates');

// --------------------------------------------------
// CLEAN EXTRACTED TEXT
// --------------------------------------------------

const cleanExtractedValue = (value) => {
  if (!value || typeof value !== 'string') {
    return null;
  }

  const cleanedValue = value
    .replace(/\s+/g, ' ')
    .trim();

  return cleanedValue || null;
};

// --------------------------------------------------
// FIND FIRST MATCH FOR ONE FIELD
// --------------------------------------------------

const findFirstMatch = (text, patterns) => {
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
        cleanExtractedValue(value);

      if (cleanedValue) {
        return cleanedValue;
      }
    }
  }

  return null;
};

// --------------------------------------------------
// EXTRACT DATA USING ALL REGEX TEMPLATES
// --------------------------------------------------

const extractEducationData = (websiteText) => {
  if (
    !websiteText ||
    typeof websiteText !== 'string'
  ) {
    return {};
  }

  const extractedData = {};

  Object.entries(regexTemplates).forEach(
    ([fieldName, patterns]) => {
      const value = findFirstMatch(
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
};

module.exports = {
  cleanExtractedValue,
  findFirstMatch,
  extractEducationData
};