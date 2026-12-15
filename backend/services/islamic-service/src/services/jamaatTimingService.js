const MosqueManagerRepository = require('../repositories/MosqueManagerRepository');
const MosqueRepository = require('../repositories/MosqueRepository');
const JamaatTimingRepository = require('../repositories/JamaatTimingRepository');
const { JamaatSchedule } = require('../domain/JamaatSchedule');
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

class JamaatTimingService {
  constructor({
    MosqueManager: providedMosqueManager = new MosqueManagerRepository(MosqueManager),
    JamaatTiming: providedJamaatTiming = new JamaatTimingRepository(JamaatTiming),
    Mosque: providedMosque = new MosqueRepository(Mosque),
    approved: providedApproved = approved,
    ranking: providedRanking = ranking,
    PRAYERS: providedPRAYERS = PRAYERS,
    MAX_DAYS_AHEAD: providedMAX_DAYS_AHEAD = MAX_DAYS_AHEAD,
    TIME_REGEX: providedTIME_REGEX = TIME_REGEX,
    pakistanOffsetMs: providedPakistanOffsetMs = pakistanOffsetMs,
  } = {}) {
    this.MosqueManager = providedMosqueManager;
    this.JamaatTiming = providedJamaatTiming;
    this.Mosque = providedMosque;
    this.approved = providedApproved;
    this.ranking = providedRanking;
    this.PRAYERS = providedPRAYERS;
    this.MAX_DAYS_AHEAD = providedMAX_DAYS_AHEAD;
    this.TIME_REGEX = providedTIME_REGEX;
    this.pakistanOffsetMs = providedPakistanOffsetMs;
  }

  pakistanDateKey(date = new Date(Date.now())) {
    return new Date(+date + this.pakistanOffsetMs).toISOString().slice(0, 10);
  }

  pakistanDayStart(dateKey) {
    return new Date(`${dateKey}T00:00:00+05:00`);
  }

  parseDateOnly(dateString) {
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

  validateSubmissionDate(dateString) {
    const submittedDate = this.parseDateOnly(dateString);
    const today = this.parseDateOnly(this.pakistanDateKey());
    if (submittedDate < today) {
      throw new Error('Jamaat timings cannot be submitted for a past date.');
    }
    if (+submittedDate > +today + this.MAX_DAYS_AHEAD * 86400000) {
      throw new Error(`Jamaat timings can only be submitted up to ${this.MAX_DAYS_AHEAD} days ahead.`);
    }
    return submittedDate;
  }

  validateTime(time, prayerName) {
    // null means the manager is not submitting
    // that prayer in this request.
    if (time === null || time === undefined || time === '') {
      return null;
    }

    if (
      typeof time !== 'string' ||
      !this.TIME_REGEX.test(time)
    ) {
      throw new Error(
        `${prayerName} time must be in HH:MM 24-hour format.`
      );
    }

    return time;
  }

  validatePrayerTimes(prayerTimes) {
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

    for (const prayer of this.PRAYERS) {
      const value = this.validateTime(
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

  async verifyApprovedManager(managerId, mosqueId, userId) {
    const manager =
      await this.MosqueManager.findOne({
        _id: managerId,
        mosque: mosqueId,
        user: userId,
        ...this.approved
      });

    if (!manager) {
      throw new Error(
        'You are not an approved active manager of this mosque.'
      );
    }

    return manager;
  }

  buildTimingUpdate(validatedTimes) {
    return JamaatSchedule.suppliedTimes(validatedTimes);
  }

  rankedManagers(mosqueId) {
    return this.MosqueManager.find({ mosque: mosqueId, ...this.approved }).sort(this.ranking).lean();
  }

  selectSchedules(rows, managers) {
    const ranks = new Map(managers.map((manager, rank) => [String(manager._id), rank]));
    const schedules = new Map();
    for (const row of rows) {
      if (!Object.keys(this.buildTimingUpdate(row)).length) continue;
      const date = this.pakistanDateKey(row.date);
      const rank = ranks.get(String(row.manager));
      const current = schedules.get(date);
      if (!current || rank < current.rank) schedules.set(date, { rank, timing: row });
    }
    return schedules;
  }

  timingRows(mosqueId, managers, date) {
    return this.JamaatTiming.find({
      mosque: mosqueId, manager: { $in: managers.map(manager => manager._id) },
      isActive: true, date
    }).sort({ updatedAt: -1, _id: -1 }).lean();
  }

  async listHistoricalTimings(mosque, before, upcoming = false) {
    const today = this.pakistanDateKey();
    const end = new Date(+this.pakistanDayStart(today) + (this.MAX_DAYS_AHEAD + 1) * 86400000);
    const range = { $lt: before ? this.pakistanDayStart(before) : end };
    if (upcoming) range.$gte = this.pakistanDayStart(today);
    const managers = await this.rankedManagers(mosque._id);
    const pageSize = 15;
    const dates = new Set();
    if (managers.length) {
      const rows = await this.JamaatTiming.aggregate([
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
    const seedDate = seed?.date ? this.pakistanDateKey(seed.date) : null;
    if (seedDate && seed.date < range.$lt && (!upcoming || seedDate >= today)) dates.add(seedDate);
    const sorted = [...dates].sort();
    if (!upcoming) sorted.reverse();
    const selected = sorted.slice(0, pageSize);
    if (!selected.length) return { data: [], nextBefore: null };
    const schedules = managers.length
      ? this.selectSchedules(await this.timingRows(mosque._id, managers, {
        ...range, $gte: this.pakistanDayStart(upcoming ? today : selected.at(-1))
      }), managers)
      : new Map();
    const data = selected.flatMap(date => {
      const row = schedules.get(date)?.timing || (date === seedDate ? seed : null);
      return row ? [{ date, timings: this.buildTimingUpdate(row) }] : [];
    });
    return { data, nextBefore: !upcoming && sorted.length > pageSize ? selected.at(-1) : null };
  }

  async findDisplayedTiming(mosqueId, date) {
    const key = typeof date === 'string' ? date : this.pakistanDateKey(date);
    const managers = await this.rankedManagers(mosqueId);
    if (managers.length) {
      const start = this.pakistanDayStart(key);
      const rows = await this.timingRows(mosqueId, managers, {
        $gte: start, $lt: new Date(+start + 86400000)
      });
      const selected = this.selectSchedules(rows, managers).get(key);
      if (selected) return { timing: selected.timing, manager: managers[selected.rank] };
    }
    const mosque = await this.Mosque.findOne({ _id: mosqueId, isActive: true }).lean();
    const seed = mosque?.initialJamaatTimings;
    return { timing: seed?.date && this.pakistanDateKey(seed.date) === key ? seed : null, manager: null };
  }
}

const instance = new JamaatTimingService();
module.exports = {
  JamaatTimingService,
  instance,
  PRAYERS: instance.PRAYERS,
  MAX_DAYS_AHEAD: instance.MAX_DAYS_AHEAD,
  parseDateOnly: instance.parseDateOnly.bind(instance),
  pakistanDateKey: instance.pakistanDateKey.bind(instance),
  validateSubmissionDate: instance.validateSubmissionDate.bind(instance),
  validatePrayerTimes: instance.validatePrayerTimes.bind(instance),
  validateTime: instance.validateTime.bind(instance),
  verifyApprovedManager: instance.verifyApprovedManager.bind(instance),
  buildTimingUpdate: instance.buildTimingUpdate.bind(instance),
  findDisplayedTiming: instance.findDisplayedTiming.bind(instance),
  listHistoricalTimings: instance.listHistoricalTimings.bind(instance),
};
