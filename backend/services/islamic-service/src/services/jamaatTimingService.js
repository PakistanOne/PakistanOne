const MosqueManager = require('../models/MosqueManager');

// ======================================================
// CONSTANTS
// ======================================================

const PRAYERS = [
  'fajr',
  'dhuhr',
  'asr',
  'maghrib',
  'isha'
];

const MAX_DAYS_AHEAD = 10;

// Accept HH:MM in 24-hour format.
// Examples:
// 05:30
// 13:15
// 18:45
const TIME_REGEX = /^([01]\d|2[0-3]):([0-5]\d)$/;


// ======================================================
// DATE HELPERS
// ======================================================

function startOfDay(date) {
  const result = new Date(date);

  result.setHours(0, 0, 0, 0);

  return result;
}

function endOfDay(date) {
  const result = new Date(date);

  result.setHours(23, 59, 59, 999);

  return result;
}


// ======================================================
// PARSE YYYY-MM-DD SAFELY
// ======================================================

function parseDateOnly(dateString) {
  if (
    typeof dateString !== 'string' ||
    !/^\d{4}-\d{2}-\d{2}$/.test(dateString)
  ) {
    throw new Error(
      'Date must be in YYYY-MM-DD format.'
    );
  }

  const [year, month, day] = dateString
    .split('-')
    .map(Number);

  const date = new Date(
    year,
    month - 1,
    day,
    0,
    0,
    0,
    0
  );

  // Prevent invalid dates such as 2026-02-31.
  if (
    date.getFullYear() !== year ||
    date.getMonth() !== month - 1 ||
    date.getDate() !== day
  ) {
    throw new Error('Invalid date.');
  }

  return date;
}


// ======================================================
// VALIDATE SUBMISSION DATE
// ======================================================

function validateSubmissionDate(dateString) {
  const submittedDate = parseDateOnly(dateString);

  const today = startOfDay(new Date());

  const maximumDate = new Date(today);

  // Today + next 9 calendar days = maximum 10-day window.
  maximumDate.setDate(
    maximumDate.getDate() + (MAX_DAYS_AHEAD - 1)
  );

  if (submittedDate < today) {
    throw new Error(
      'Jamaat timings cannot be submitted for a past date.'
    );
  }

  if (submittedDate > endOfDay(maximumDate)) {
    throw new Error(
      `Jamaat timings can only be submitted for a maximum of ${MAX_DAYS_AHEAD} days including today.`
    );
  }

  return submittedDate;
}


// ======================================================
// VALIDATE TIME FORMAT
// ======================================================

function validateTime(time, prayerName) {
  // null means the manager is not submitting
  // that prayer in this request.
  if (time === null || time === undefined || time === '') {
    return null;
  }

  if (
    typeof time !== 'string' ||
    !TIME_REGEX.test(time)
  ) {
    throw new Error(
      `${prayerName} time must be in HH:MM 24-hour format.`
    );
  }

  return time;
}


// ======================================================
// CONVERT HH:MM TO A DATE/TIME
// ======================================================

function combineDateAndTime(date, time) {
  const [hours, minutes] = time
    .split(':')
    .map(Number);

  const result = new Date(date);

  result.setHours(
    hours,
    minutes,
    0,
    0
  );

  return result;
}


// ======================================================
// CHECK WHETHER SUBMITTED DATE IS TODAY
// ======================================================

function isToday(date) {
  const today = new Date();

  return (
    date.getFullYear() === today.getFullYear() &&
    date.getMonth() === today.getMonth() &&
    date.getDate() === today.getDate()
  );
}


// ======================================================
// VALIDATE PRAYER TIMES
// ======================================================

function validatePrayerTimes(
  date,
  prayerTimes,
  options = {}
) {
  if (
    !prayerTimes ||
    typeof prayerTimes !== 'object' ||
    Array.isArray(prayerTimes)
  ) {
    throw new Error(
      'Prayer timings are required.'
    );
  }

  const validatedTimes = {};

  let submittedCount = 0;

  for (const prayer of PRAYERS) {
    const value = validateTime(
      prayerTimes[prayer],
      prayer
    );

    validatedTimes[prayer] = value;

    if (value !== null) {
      submittedCount += 1;
    }
  }

  if (submittedCount === 0) {
    throw new Error(
      'At least one Jamaat timing must be provided.'
    );
  }

  // --------------------------------------------------
  // TODAY:
  // Prevent a NEW timing for an already-passed prayer.
  //
  // options.existingTimes allows an already-existing
  // value to remain unchanged when editing the record.
  // --------------------------------------------------
  if (isToday(date)) {
    const now = new Date();

    const existingTimes =
      options.existingTimes || {};

    for (const prayer of PRAYERS) {
      const submittedTime =
        validatedTimes[prayer];

      if (submittedTime === null) {
        continue;
      }

      const existingTime =
        existingTimes[prayer] || null;

      // If the exact same timing was already stored,
      // keeping it is allowed.
      if (
        existingTime &&
        existingTime === submittedTime
      ) {
        continue;
      }

      const prayerDateTime =
        combineDateAndTime(
          date,
          submittedTime
        );

      if (prayerDateTime <= now) {
        throw new Error(
          `${prayer} Jamaat time has already passed for today and cannot be newly submitted or changed.`
        );
      }
    }
  }

  return validatedTimes;
}


// ======================================================
// VERIFY MANAGER PERMISSION
// ======================================================

async function verifyApprovedManager(
  managerId,
  mosqueId,
  userId
) {
  const manager =
    await MosqueManager.findOne({
      _id: managerId,
      mosque: mosqueId,
      user: userId,
      status: 'approved',
      isActive: true
    });

  if (!manager) {
    throw new Error(
      'You are not an approved active manager of this mosque.'
    );
  }

  return manager;
}


// ======================================================
// BUILD UPDATE OBJECT
//
// Only fields actually supplied by the manager
// are updated. This prevents a partial update from
// deleting other prayer timings.
// ======================================================

function buildTimingUpdate(validatedTimes) {
  const update = {};

  for (const prayer of PRAYERS) {
    if (
      validatedTimes[prayer] !== null &&
      validatedTimes[prayer] !== undefined
    ) {
      update[prayer] =
        validatedTimes[prayer];
    }
  }

  return update;
}


// ======================================================
// EXPORTS
// ======================================================

module.exports = {
  PRAYERS,
  MAX_DAYS_AHEAD,

  parseDateOnly,
  validateSubmissionDate,
  validatePrayerTimes,
  verifyApprovedManager,
  buildTimingUpdate
};