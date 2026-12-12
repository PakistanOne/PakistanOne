const MosqueManager = require('../models/MosqueManager');
const JamaatTiming = require('../models/JamaatTiming');
const Mosque = require('../models/Mosque');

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
const pakistanOffsetMs = 5 * 60 * 60 * 1000;

function pakistanDateKey(date = new Date(Date.now())) {
  return new Date(+date + pakistanOffsetMs).toISOString().slice(0, 10);
}

function pakistanDayStart(dateKey) {
  return new Date(`${dateKey}T00:00:00+05:00`);
}


// ======================================================
// DATE HELPERS
// ======================================================

function pakistanNow() {
  const shifted = new Date(Date.now() + pakistanOffsetMs);
  return new Date(shifted.getUTCFullYear(), shifted.getUTCMonth(),
    shifted.getUTCDate(), shifted.getUTCHours(), shifted.getUTCMinutes(),
    shifted.getUTCSeconds(), shifted.getUTCMilliseconds());
}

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

  const today = startOfDay(pakistanNow());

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

function isPrayerPeriodValid(prayer, time) {
  if (!time || !TIME_REGEX.test(time)) return false;
  const hour = Number(time.split(':')[0]);
  return (prayer !== 'fajr' || hour < 12) && (prayer !== 'dhuhr' || hour >= 12);
}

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

  if (!isPrayerPeriodValid(prayerName, time)) {
    throw new Error(`${prayerName} Jamaat must be in ${prayerName === 'fajr' ? 'AM' : 'PM'}. Check the selected AM/PM.`);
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
  const today = pakistanNow();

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

function recordedTimes(records, seed) {
  const times = buildTimingUpdate(records[0] || {});
  for (const source of [seed, ...records.slice(1)]) {
    if (!source) continue;
    for (const prayer of PRAYERS) {
      if (!times[prayer] && source[prayer]) times[prayer] = source[prayer];
    }
  }
  return Object.keys(times).length ? times : null;
}

function recordedRows(mosqueId, start, end) {
  return JamaatTiming.find({
    mosque: mosqueId, isActive: true, date: { $gte: start, $lt: end },
  }).sort({ updatedAt: -1, createdAt: -1, _id: -1 }).lean();
}

async function findHistoricalTiming(mosque, dateKey) {
  const start = pakistanDayStart(dateKey);
  const end = new Date(+start + 24 * 60 * 60 * 1000);
  const rows = await recordedRows(mosque._id, start, end);
  const seed = mosque.initialJamaatTimings;
  return recordedTimes(rows, seed?.date && pakistanDateKey(seed.date) === dateKey ? seed : null);
}

async function listHistoricalTimings(mosque, before) {
  const today = pakistanDateKey();
  if (before !== undefined) parseDateOnly(before);
  const boundary = before && before < today ? before : today;
  const pageSize = 15;
  const results = await JamaatTiming.aggregate([
    { $match: { mosque: mosque._id, isActive: true, date: { $lt: pakistanDayStart(boundary) } } },
    { $group: { _id: { $dateToString: { date: '$date', format: '%Y-%m-%d', timezone: '+05:00' } } } },
    { $sort: { _id: -1 } },
    { $limit: pageSize + 1 },
  ]);
  const dates = new Set(results.map(row => row._id));
  const seed = mosque.initialJamaatTimings;
  if (seed?.date) {
    const key = pakistanDateKey(seed.date);
    if (key < boundary) dates.add(key);
  }
  const sorted = [...dates].sort().reverse();
  const selected = sorted.slice(0, pageSize);
  if (!selected.length) return { data: [], nextBefore: null };
  const rows = await recordedRows(
    mosque._id, pakistanDayStart(selected.at(-1)), pakistanDayStart(boundary)
  );
  const byDate = new Map();
  for (const row of rows) {
    const key = pakistanDateKey(row.date);
    if (!byDate.has(key)) byDate.set(key, []);
    byDate.get(key).push(row);
  }
  const seedDate = seed?.date ? pakistanDateKey(seed.date) : null;
  const data = selected.map(date => ({
    date, timings: recordedTimes(byDate.get(date) || [], seedDate === date ? seed : null),
  }));
  return {
    data: data.filter(row => row.timings),
    nextBefore: sorted.length > pageSize ? selected.at(-1) : null,
  };
}


// Ratings remain metadata; direct manager saves take effect immediately.
// Use the same selection for the PUT baseline and public GET.
async function findDisplayedTiming(mosqueId, date) {
  const managers = await MosqueManager.find({
    mosque: mosqueId, status: 'approved', isActive: true
  }).sort({ averageRating: -1, ratingCount: -1, createdAt: 1 }).lean();
  const timing = await JamaatTiming.findOne({
    mosque: mosqueId,
    date,
    manager: { $in: managers.map(manager => manager._id) },
    isActive: true
  }).sort({ updatedAt: -1, createdAt: -1, _id: -1 }).lean();
  // Older partial submissions predate the public-schedule merge in PUT.
  // Retain their omitted prayers from the legacy public (rating-ranked)
  // sources without overwriting any prayer supplied by the latest editor.
  let displayed = timing ? { ...timing } : null;
  if (!displayed || PRAYERS.some(prayer => !displayed[prayer])) {
    const mosque = await Mosque.findOne({ _id: mosqueId, isActive: true }).lean();
    const seed = mosque?.initialJamaatTimings;
    if (seed?.date && +new Date(seed.date) === +date) {
      if (!displayed) displayed = { ...seed, mosque: mosqueId };
      else for (const prayer of PRAYERS) {
        if (!displayed[prayer]) displayed[prayer] = seed[prayer];
      }
    }
  }
  if (displayed && PRAYERS.some(prayer => !displayed[prayer])) {
    for (const manager of managers) {
      const fallback = await JamaatTiming.findOne({
        mosque: mosqueId, date, manager: manager._id, isActive: true
      }).lean();
      if (fallback) {
        for (const prayer of PRAYERS) {
          if (!displayed[prayer] && fallback[prayer]) {
            displayed[prayer] = fallback[prayer];
          }
        }
      }
      if (PRAYERS.every(prayer => displayed[prayer])) break;
    }
  }
  return {
    timing: displayed,
    manager: timing ? managers.find(manager =>
      manager._id.toString() === timing.manager.toString()) : null
  };
}

// ======================================================
// EXPORTS
// ======================================================

module.exports = {
  PRAYERS,
  MAX_DAYS_AHEAD,

  parseDateOnly,
  pakistanDateKey,
  validateSubmissionDate,
  validatePrayerTimes,
  validateTime,
  isPrayerPeriodValid,
  verifyApprovedManager,
  buildTimingUpdate,
  findDisplayedTiming,
  findHistoricalTiming,
  listHistoricalTimings
};
