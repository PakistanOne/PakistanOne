const MosqueRepository = require('../repositories/MosqueRepository');
const JamaatTimingRepository = require('../repositories/JamaatTimingRepository');
const { Mosque: MosqueDomain } = require('../domain/Mosque');
const { MosqueManager: Manager } = require('../domain/MosqueManager');
const { JamaatSchedule } = require('../domain/JamaatSchedule');
const mongoose = require('mongoose');

const Mosque = require('../models/Mosque');

const JamaatTiming = require('../models/JamaatTiming');

const {
  validateSubmissionDate,
  validatePrayerTimes,
  verifyApprovedManager,
  buildTimingUpdate,
  findDisplayedTiming,
  parseDateOnly,
  pakistanDateKey,
  listHistoricalTimings
} = require('../services/jamaatTimingService');

class JamaatTimingController {
  constructor({
    mongoose: providedMongoose = mongoose,
    Mosque: providedMosque = new MosqueRepository(Mosque),
    JamaatTiming: providedJamaatTiming = new JamaatTimingRepository(JamaatTiming),
    validateSubmissionDate: providedValidateSubmissionDate = validateSubmissionDate,
    validatePrayerTimes: providedValidatePrayerTimes = validatePrayerTimes,
    verifyApprovedManager: providedVerifyApprovedManager = verifyApprovedManager,
    buildTimingUpdate: providedBuildTimingUpdate = buildTimingUpdate,
    findDisplayedTiming: providedFindDisplayedTiming = findDisplayedTiming,
    parseDateOnly: providedParseDateOnly = parseDateOnly,
    pakistanDateKey: providedPakistanDateKey = pakistanDateKey,
    listHistoricalTimings: providedListHistoricalTimings = listHistoricalTimings,
  } = {}) {
    this.mongoose = providedMongoose;
    this.Mosque = providedMosque;
    this.JamaatTiming = providedJamaatTiming;
    this.validateSubmissionDate = providedValidateSubmissionDate;
    this.validatePrayerTimes = providedValidatePrayerTimes;
    this.verifyApprovedManager = providedVerifyApprovedManager;
    this.buildTimingUpdate = providedBuildTimingUpdate;
    this.findDisplayedTiming = providedFindDisplayedTiming;
    this.parseDateOnly = providedParseDateOnly;
    this.pakistanDateKey = providedPakistanDateKey;
    this.listHistoricalTimings = providedListHistoricalTimings;
  }

  async submitJamaatTimings(req, res) {
    try {
      const { mosqueId } = req.params;

      const {
        managerId,
        date,
        fajr,
        dhuhr,
        asr,
        maghrib,
        isha
      } = req.body;

      // User comes from authentication middleware.
      const userId =
        req.user?.id || req.user?._id;

      // --------------------------------------------------
      // Authentication
      // --------------------------------------------------
      if (!userId) {
        return res.status(401).json({
          success: false,
          message:
            'Authentication is required to update Jamaat timings.'
        });
      }

      if (!this.mongoose.Types.ObjectId.isValid(userId)) {
        return res.status(400).json({
          success: false,
          message: 'Invalid user ID.'
        });
      }

      // --------------------------------------------------
      // Validate mosque ID
      // --------------------------------------------------
      if (!this.mongoose.Types.ObjectId.isValid(mosqueId)) {
        return res.status(400).json({
          success: false,
          message: 'Invalid mosque ID.'
        });
      }

      // --------------------------------------------------
      // Validate manager ID
      // --------------------------------------------------
      if (
        !managerId ||
        !this.mongoose.Types.ObjectId.isValid(managerId)
      ) {
        return res.status(400).json({
          success: false,
          message: 'Valid manager ID is required.'
        });
      }

      // --------------------------------------------------
      // Make sure mosque exists
      // --------------------------------------------------
      const mosque = await this.Mosque.findOne({
        _id: mosqueId,
        isActive: true
      });

      if (!mosque) {
        return res.status(404).json({
          success: false,
          message: 'Mosque not found.'
        });
      }

      // --------------------------------------------------
      // Verify that THIS logged-in user is an approved
      // manager of THIS mosque.
      // --------------------------------------------------
      try {
        await this.verifyApprovedManager(managerId, mosqueId, userId);
      } catch (error) {
        if (error.message !== 'You are not an approved active manager of this mosque.') throw error;
        return res.status(403).json({ success: false, message: error.message });
      }

      // --------------------------------------------------
      // Validate date:
      // - not in past
      // - not outside 10-day window
      // --------------------------------------------------
      this.parseDateOnly(date);
      const past = date < this.pakistanDateKey();
      if (!past) this.validateSubmissionDate(date);
      const timingDate = new Date(`${date}T00:00:00.000Z`);
      const start = new Date(`${date}T00:00:00+05:00`);
      const end = new Date(+start + 86400000);
      const manager = new Manager(managerId, new MosqueDomain(mosqueId), userId);
      const identity = manager.scheduleIdentity();
      const existing = await this.JamaatTiming.findOne({
        ...identity, date: { $gte: start, $lt: end }
      }).sort({ updatedAt: -1, _id: -1 }).lean();
      if (past && !existing) {
        return res.status(400).json({ success: false, message: 'Only existing past schedules can be edited.' });
      }

      const schedule = new JamaatSchedule(manager, existing?.date || timingDate,
        this.validatePrayerTimes({
        fajr, dhuhr, asr, maghrib, isha
      }));
      const { date: savedDate, times: timingUpdate } = schedule.toUpdate();
      const savedTiming = await this.JamaatTiming.findOneAndUpdate({
        ...identity, date: savedDate
      }, {
        $set: { ...timingUpdate, isActive: true }
      }, { upsert: true, new: true, runValidators: true });

      return res.status(200).json({
        success: true, message: 'Jamaat timings saved successfully.', data: savedTiming
      });
    } catch (error) {
      console.error(
        'Submit Jamaat timings error:',
        error
      );

      // Duplicate unique index protection
      if (error.code === 11000) {
        return res.status(409).json({
          success: false,
          message:
            'A Jamaat timing record already exists for this manager, mosque and date.'
        });
      }

      // Business-rule validation errors
      if (
        error.message &&
        (
          error.message.includes('Jamaat') ||
          error.message.includes('Date') ||
          error.message.includes('date') ||
          error.message.includes('time') ||
          error.message.includes('prayer') ||
          error.message.includes('Prayer') ||
          error.message.includes('manager')
        )
      ) {
        return res.status(400).json({
          success: false,
          message: error.message
        });
      }

      return res.status(500).json({
        success: false,
        message:
          'Failed to submit Jamaat timings.'
      });
    }
  }

  async getMosqueTimingSubmissions(req, res) {
    const { mosqueId } = req.params;
    const { managerId } = req.query;
    if (![mosqueId, managerId].every(id => this.mongoose.isValidObjectId(id))) {
      return res.status(400).json({ success: false, message: 'Invalid mosque or manager ID.' });
    }
    try {
      await this.verifyApprovedManager(managerId, mosqueId, req.user.id);
    } catch (error) {
      return res.status(403).json({ success: false, message: 'Approved manager access is required.' });
    }
    try {
      const rows = await this.JamaatTiming.find({ mosque: mosqueId, manager: managerId, isActive: true })
        .sort({ date: -1 }).lean();
      res.set('Cache-Control', 'no-store');
      return res.json({ success: true, data: rows.map(row => ({
        date: this.pakistanDateKey(row.date),
        timings: this.buildTimingUpdate(row),
        updatedAt: row.updatedAt
      })) });
    } catch (error) {
      return res.status(500).json({ success: false, message: 'Could not load your schedule log.' });
    }
  }

  async getDisplayedJamaatTiming(req, res) {
      try {
        const { mosqueId } = req.params;
        const { date } = req.query;

        if (
          !this.mongoose.Types.ObjectId.isValid(mosqueId)
        ) {
          return res.status(400).json({
            success: false,
            message: 'Invalid mosque ID.'
          });
        }

        const mosque = await this.Mosque.findOne({
          _id: mosqueId,
          isActive: true
        }).lean();

        if (!mosque) {
          return res.status(404).json({
            success: false,
            message: 'Mosque not found.'
          });
        }

        if (!date) {
          return res.status(400).json({
            success: false,
            message:
              'Date is required in YYYY-MM-DD format.'
          });
        }

        this.parseDateOnly(date);
        const { timing: selectedTiming, manager: selectedManager } =
          await this.findDisplayedTiming(mosqueId, date);

        // Public timings must be revalidated after every successful save.
        res.set('Cache-Control', 'no-store');

        if (!selectedTiming) {
          return res.status(404).json({
            success: false,
            message:
              'No Jamaat timings are available for this mosque on the selected date.'
          });
        }

        return res.status(200).json({
          success: true,

          mosque: {
            id: mosque._id,
            name: mosque.name,
            address: mosque.address,
            location: mosque.location
          },

          date,

          trustedManager: selectedManager ? {
            managerId:
              selectedManager._id,
            name: selectedManager.name,

            averageRating:
              selectedManager.averageRating,

            ratingCount:
              selectedManager.ratingCount
          } : null,

          data: {
            fajr: selectedTiming.fajr,
            dhuhr: selectedTiming.dhuhr,
            asr: selectedTiming.asr,
            maghrib: selectedTiming.maghrib,
            isha: selectedTiming.isha
          }
        });
      } catch (error) {
        console.error(
          'Get displayed Jamaat timing error:',
          error
        );

        if (
          error.message &&
          (
            error.message.includes('Date') ||
            error.message.includes('date') ||
            error.message.includes('Jamaat')
          )
        ) {
          return res.status(400).json({
            success: false,
            message: error.message
          });
        }

        return res.status(500).json({
          success: false,
          message:
            'Failed to retrieve displayed Jamaat timings.'
        });
      }
    }

  async getJamaatTimingHistory(req, res) {
    const { mosqueId } = req.params;
    if (!this.mongoose.Types.ObjectId.isValid(mosqueId)) {
      return res.status(400).json({ success: false, message: 'Invalid mosque ID.' });
    }
    try {
      if (req.query.before !== undefined) this.parseDateOnly(req.query.before);
    } catch (error) {
      return res.status(400).json({ success: false, message: error.message });
    }
    try {
      const mosque = await this.Mosque.findOne({ _id: mosqueId, isActive: true }).lean();
      if (!mosque) {
        return res.status(404).json({ success: false, message: 'Mosque not found.' });
      }
      const history = await this.listHistoricalTimings(mosque, req.query.before, req.query.upcoming === 'true');
      res.set('Cache-Control', 'no-store');
      return res.status(200).json({
        success: true, mosque: { id: mosque._id, name: mosque.name }, ...history,
      });
    } catch (error) {
      console.error('Get Jamaat timing history error:', error.name);
      return res.status(500).json({ success: false, message: 'Could not load Jamaat timing history.' });
    }
  }
}

const instance = new JamaatTimingController();
module.exports = {
  JamaatTimingController,
  instance,
  submitJamaatTimings: instance.submitJamaatTimings.bind(instance),
  getMosqueTimingSubmissions: instance.getMosqueTimingSubmissions.bind(instance),
  getDisplayedJamaatTiming: instance.getDisplayedJamaatTiming.bind(instance),
  getJamaatTimingHistory: instance.getJamaatTimingHistory.bind(instance),
};
