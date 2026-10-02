// --------------------------------------------------
// REGEX EXTRACTION VALIDATOR
// --------------------------------------------------
//
// Regex gives us POSSIBLE information.
// This file decides whether that information
// is trustworthy enough to keep.
//
// IMPORTANT:
//
// If a value fails validation, we simply remove it.
// We do NOT replace it with null.
//
// This protects existing MongoDB data.
// --------------------------------------------------


// --------------------------------------------------
// BASIC HELPERS
// --------------------------------------------------

const hasText = (value) => {
  return (
    typeof value === 'string' &&
    value.trim().length > 0
  );
};


const cleanValue = (value) => {
  if (!hasText(value)) {
    return null;
  }

  return value
    .replace(/\s+/g, ' ')
    .trim();
};


// --------------------------------------------------
// EMAIL VALIDATION
// --------------------------------------------------

const isValidEmail = (value) => {
  if (!hasText(value)) {
    return false;
  }

  const emailRegex =
    /^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$/i;

  return emailRegex.test(
    value.trim()
  );
};


// --------------------------------------------------
// PHONE VALIDATION
// --------------------------------------------------

const isValidPhone = (value) => {
  if (!hasText(value)) {
    return false;
  }

  const cleanedPhone =
    value.replace(
      /[\s\-()]/g,
      ''
    );

  const phoneRegex =
    /^(?:\+92|0092|0)?\d{9,11}$/;

  return phoneRegex.test(
    cleanedPhone
  );
};


// --------------------------------------------------
// ADMISSION STATUS VALIDATION
// --------------------------------------------------
//
// For now our database should receive only:
//
// open
// closed
//
// Nothing else.
//
// Examples rejected:
//
// "Fall 2026"
// "Admissions"
// "Available"
// "Yes"
//
// --------------------------------------------------

const isValidAdmissionStatus = (
  value
) => {
  if (!hasText(value)) {
    return false;
  }

  const normalized =
    value
      .trim()
      .toLowerCase();

  return (
    normalized === 'open' ||
    normalized === 'closed'
  );
};


// --------------------------------------------------
// DATE-LIKE VALUE VALIDATION
// --------------------------------------------------
//
// This does NOT convert the value into a Date.
//
// It only checks whether the text actually
// contains something that looks like a date.
//
// Supported examples:
//
// 15 October 2026
// 31st July 2026
// 1st August 2026
// 2nd September 2026
// 3rd October 2026
// October 15, 2026
// July 31st, 2026
// 15-10-2026
// 15/10/2026
// 15.10.2026
// 2026-10-15
//
// --------------------------------------------------

const looksLikeDate = (value) => {
  if (!hasText(value)) {
    return false;
  }

  const text =
    value.trim();

  const monthNames =
    '(?:Jan(?:uary)?|Feb(?:ruary)?|Mar(?:ch)?|' +
    'Apr(?:il)?|May|Jun(?:e)?|Jul(?:y)?|' +
    'Aug(?:ust)?|Sep(?:tember)?|Sept(?:ember)?|' +
    'Oct(?:ober)?|Nov(?:ember)?|Dec(?:ember)?)';

  const datePatterns = [

    // ------------------------------------------------
    // DAY MONTH YEAR
    // ------------------------------------------------
    //
    // Examples:
    //
    // 15 October 2026
    // 31st July 2026
    // 1st August 2026
    // 2nd September 2026
    // 3rd October 2026
    // 14th November 2026
    //
    // ------------------------------------------------

    new RegExp(
      `\\b\\d{1,2}(?:st|nd|rd|th)?\\s+${monthNames}\\s+\\d{4}\\b`,
      'i'
    ),


    // ------------------------------------------------
    // MONTH DAY YEAR
    // ------------------------------------------------
    //
    // Examples:
    //
    // October 15, 2026
    // July 31st, 2026
    // August 1st 2026
    //
    // ------------------------------------------------

    new RegExp(
      `\\b${monthNames}\\s+\\d{1,2}(?:st|nd|rd|th)?,?\\s+\\d{4}\\b`,
      'i'
    ),


    // ------------------------------------------------
    // NUMERIC DAY-MONTH-YEAR
    // ------------------------------------------------
    //
    // Examples:
    //
    // 15-10-2026
    // 15/10/2026
    // 15.10.2026
    //
    // ------------------------------------------------

    /\b\d{1,2}[\/.-]\d{1,2}[\/.-]\d{4}\b/,


    // ------------------------------------------------
    // ISO YEAR-MONTH-DAY
    // ------------------------------------------------
    //
    // Example:
    //
    // 2026-10-15
    //
    // ------------------------------------------------

    /\b\d{4}-\d{1,2}-\d{1,2}\b/
  ];

// --------------------------------------------------
// FIRST: CHECK WHETHER IT LOOKS LIKE A DATE
// --------------------------------------------------

const matchesDatePattern =
  datePatterns.some(
    (pattern) =>
      pattern.test(text)
  );


// If it does not even look like a date,
// reject it immediately.

if (!matchesDatePattern) {
  return false;
}


// --------------------------------------------------
// SECOND: CHECK WHETHER THE YEAR IS STALE
// --------------------------------------------------
//
// Example:
//
// Current year = 2026
//
// ACCEPT:
// 31st July 2026
// 15 October 2026
//
// REJECT:
// 1st Feb 2024
// 20 August 2025
//
// Future years are allowed because universities
// may publish upcoming admission schedules.
//
// --------------------------------------------------

const currentYear =
  new Date().getFullYear();


const yearMatch =
  text.match(
    /\b(20\d{2})\b/
  );


if (yearMatch) {

  const extractedYear =
    Number(
      yearMatch[1]
    );


  if (
    extractedYear <
    currentYear
  ) {
    return false;
  }
}


// Date format is valid
// and year is not stale.

return true;
};


// --------------------------------------------------
// FEE VALIDATION
// --------------------------------------------------
//
// We only trust fee information when an
// actual money-like amount is present.
//
// --------------------------------------------------

const looksLikeFee = (value) => {
  if (!hasText(value)) {
    return false;
  }

  const text =
    value.trim();

  const currencyAmount =
    /(?:PKR|Rs\.?|Rupees?)\s*[\d,]+/i;

  const commaAmount =
    /\b\d{1,3}(?:,\d{3})+\b/;

  return (
    currencyAmount.test(text) ||
    commaAmount.test(text)
  );
};


// --------------------------------------------------
// SCHOLARSHIP VALIDATION
// --------------------------------------------------

const looksLikeScholarship = (
  value
) => {
  if (!hasText(value)) {
    return false;
  }

  const text =
    value.trim();

  if (text.length < 8) {
    return false;
  }

  const words =
    text
      .split(/\s+/)
      .filter(Boolean);

  return words.length >= 2;
};


// --------------------------------------------------
// VALIDATE ONE FIELD
// --------------------------------------------------

const isValidExtractedField = (
  fieldName,
  value
) => {
  switch (fieldName) {

    case 'email':
      return isValidEmail(value);

    case 'phone':
      return isValidPhone(value);

    case 'admissionStatus':
      return isValidAdmissionStatus(
        value
      );

    case 'admissionDeadline':
    case 'admissionOpenDate':
    case 'entryTestDate':
      return looksLikeDate(value);

    case 'fee':
      return looksLikeFee(value);

    case 'scholarship':
      return looksLikeScholarship(
        value
      );

    default:
      return hasText(value);
  }
};


// --------------------------------------------------
// NORMALIZE VALUES
// --------------------------------------------------
//
// Some fields should have a consistent format
// before being returned.
//
// --------------------------------------------------

const normalizeValue = (
  fieldName,
  value
) => {
  if (
    fieldName ===
    'admissionStatus'
  ) {
    return value
      .trim()
      .toLowerCase();
  }

  return value;
};


// --------------------------------------------------
// VALIDATE COMPLETE EXTRACTED OBJECT
// --------------------------------------------------

const validateExtractedData = (
  extractedData
) => {
  if (
    !extractedData ||
    typeof extractedData !== 'object' ||
    Array.isArray(extractedData)
  ) {
    return {};
  }

  const validatedData = {};

  Object.entries(
    extractedData
  ).forEach(
    ([fieldName, value]) => {

      const cleanedValue =
        cleanValue(value);

      if (
        cleanedValue &&
        isValidExtractedField(
          fieldName,
          cleanedValue
        )
      ) {
        validatedData[fieldName] =
          normalizeValue(
            fieldName,
            cleanedValue
          );
      }
    }
  );

  return validatedData;
};


module.exports = {
  hasText,
  cleanValue,
  isValidEmail,
  isValidPhone,
  isValidAdmissionStatus,
  looksLikeDate,
  looksLikeFee,
  looksLikeScholarship,
  isValidExtractedField,
  normalizeValue,
  validateExtractedData
};