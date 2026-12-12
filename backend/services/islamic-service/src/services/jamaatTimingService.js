const MosqueManager = require('../models/MosqueManager');
const JamaatTiming = require('../models/JamaatTiming');
const Mosque = require('../models/Mosque');
const { approved, ranking } = require('../controllers/mosqueManagerController');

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

function parseDateOnly(dateString) {
  if (
    typeof dateString !== 'string' ||
    !/^\d{4}-\d{2}-\d{2}$/.test(dateString)
  ) {
    throw new Error(
      'Date must be in YYYY-MM-DD format.'
    );
  }

  const date = new Date(`${dateString}T00:00:00.000Z`);
  if (Number.isNaN(+date) || date.toISOString().slice(0, 10) !== dateString) {
    throw new Error('Invalid date.');
  }
  return date;
}

function validateSubmissionDate(dateString) {
  const submittedDate = parseDateOnly(dateString);
  const today = parseDateOnly(pakistanDateKey());
  if (submittedDate < today) {
    throw new Error('Jamaat timings cannot be submitted for a past date.');
  }
  if (+submittedDate > +today + MAX_DAYS_AHEAD * 86400000) {
    throw new Error(`Jamaat timings can only be submitted up to ${MAX_DAYS_AHEAD} days ahead.`);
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


function validatePrayerTimes(prayerTimes) {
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
      ...approved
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

function rankedManagers(mosqueId) {
  return MosqueManager.find({ mosque: mosqueId, ...approved }).sort(ranking).lean();
}

function selectSchedules(rows, managers) {
  const ranks = new Map(managers.map((manager, rank) => [String(manager._id), rank]));
  const schedules = new Map();
  for (const row of rows) {
    if (!Object.keys(buildTimingUpdate(row)).length) continue;
    const date = pakistanDateKey(row.date);
    const rank = ranks.get(String(row.manager));
    const current = schedules.get(date);
    if (!current || rank < current.rank) schedules.set(date, { rank, timing: row });
  }
  return schedules;
}

function timingRows(mosqueId, managers, date) {
  return JamaatTiming.find({
    mosque: mosqueId, manager: { $in: managers.map(manager => manager._id) },
    isActive: true, date
  }).sort({ updatedAt: -1, _id: -1 }).lean();
}

async function listHistoricalTimings(mosque, before, upcoming = false) {
  const today = pakistanDateKey();
  const end = new Date(+pakistanDayStart(today) + (MAX_DAYS_AHEAD + 1) * 86400000);
  const range = { $lt: before ? pakistanDayStart(before) : end };
  if (upcoming) range.$gte = pakistanDayStart(today);
  const managers = await rankedManagers(mosque._id);
  const pageSize = 15;
  const dates = new Set();
  if (managers.length) {
    const rows = await JamaatTiming.aggregate([
      { $match: {
        mosque: mosque._id, manager: { $in: managers.map(manager => manager._id) },
        isActive: true, date: range
      } },
      { $group: { _id: { $dateToString: { date: '$date', format: '%Y-%m-%d', timezone: '+05:00' } } } },
      { $sort: { _id: upcoming ? 1 : -1 } },
      { $limit: pageSize + 1 }
    ]);
    for (const row of rows) dates.add(row._id);
  }

  const seed = mosque.initialJamaatTimings;
  const seedDate = seed?.date ? pakistanDateKey(seed.date) : null;
  if (seedDate && seed.date < range.$lt && (!upcoming || seedDate >= today)) dates.add(seedDate);
  const sorted = [...dates].sort();
  if (!upcoming) sorted.reverse();
  const selected = sorted.slice(0, pageSize);
  if (!selected.length) return { data: [], nextBefore: null };
  const schedules = managers.length
    ? selectSchedules(await timingRows(mosque._id, managers, {
      ...range, $gte: pakistanDayStart(upcoming ? today : selected.at(-1))
    }), managers)
    : new Map();
  const data = selected.flatMap(date => {
    const row = schedules.get(date)?.timing || (date === seedDate ? seed : null);
    return row ? [{ date, timings: buildTimingUpdate(row) }] : [];
  });
  return { data, nextBefore: !upcoming && sorted.length > pageSize ? selected.at(-1) : null };
}

async function findDisplayedTiming(mosqueId, date) {
  const key = typeof date === 'string' ? date : pakistanDateKey(date);
  const managers = await rankedManagers(mosqueId);
  if (managers.length) {
    const start = pakistanDayStart(key);
    const rows = await timingRows(mosqueId, managers, {
      $gte: start, $lt: new Date(+start + 86400000)
    });
    const selected = selectSchedules(rows, managers).get(key);
    if (selected) return { timing: selected.timing, manager: managers[selected.rank] };
  }
  const mosque = await Mosque.findOne({ _id: mosqueId, isActive: true }).lean();
  const seed = mosque?.initialJamaatTimings;
  return { timing: seed?.date && pakistanDateKey(seed.date) === key ? seed : null, manager: null };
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
  verifyApprovedManager,
  buildTimingUpdate,
  findDisplayedTiming,
  listHistoricalTimings
};
