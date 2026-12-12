const mongoose = require('mongoose');

const Mosque = require('../models/Mosque');
const MosqueManager = require('../models/MosqueManager');
const JamaatTiming = require('../models/JamaatTiming');

const {
  validateSubmissionDate,
  validatePrayerTimes,
  verifyApprovedManager,
  buildTimingUpdate,
  findDisplayedTiming,
  parseDateOnly,
  pakistanDateKey,
  findHistoricalTiming,
  listHistoricalTimings
} = require('../services/jamaatTimingService');


// ======================================================
// SUBMIT / UPDATE JAMAAT TIMINGS
//
// PUT /api/islamic/mosques/:mosqueId/jamaat-timings
//
// Expected body:
//
// {
//   "managerId": "...",
//   "date": "2026-10-04",
//   "fajr": "05:30",
//   "dhuhr": "13:30",
//   "asr": "16:45",
//   "maghrib": "18:20",
//   "isha": "20:00"
// }
//
// A partial submission is also allowed.
// ======================================================
const submitJamaatTimings = async (req, res) => {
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

    if (!mongoose.Types.ObjectId.isValid(userId)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid user ID.'
      });
    }

    // --------------------------------------------------
    // Validate mosque ID
    // --------------------------------------------------
    if (!mongoose.Types.ObjectId.isValid(mosqueId)) {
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
      !mongoose.Types.ObjectId.isValid(managerId)
    ) {
      return res.status(400).json({
        success: false,
        message: 'Valid manager ID is required.'
      });
    }

    // --------------------------------------------------
    // Make sure mosque exists
    // --------------------------------------------------
    const mosque = await Mosque.findOne({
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
    await verifyApprovedManager(
      managerId,
      mosqueId,
      userId
    );

    // --------------------------------------------------
    // Validate date:
    // - not in past
    // - not outside 10-day window
    // --------------------------------------------------
    const timingDate =
      validateSubmissionDate(date);

    // --------------------------------------------------
    // Find existing record first.
    //
    // This allows a manager to update the same date
    // without creating another timing document.
    // --------------------------------------------------
    const existingTiming =
      await JamaatTiming.findOne({
        mosque: mosqueId,
        manager: managerId,
        date: timingDate,
        isActive: true
      });

    // A direct manager edit becomes the public schedule. Start from the
    // currently displayed schedule so switching managers with a partial PUT
    // cannot erase omitted prayers or restore that manager's older values.
    const { timing: displayedTiming } = await findDisplayedTiming(
      mosqueId, timingDate
    );
    const baseline = displayedTiming || existingTiming;

    // --------------------------------------------------
    // Validate submitted prayer times.
    //
    // Existing values are supplied so today's already
    // stored/passed prayer can remain unchanged.
    // --------------------------------------------------
    const validatedTimes =
      validatePrayerTimes(
        timingDate,
        {
          fajr,
          dhuhr,
          asr,
          maghrib,
          isha
        },
        {
          existingTimes: baseline
            ? {
                fajr: baseline.fajr,
                dhuhr: baseline.dhuhr,
                asr: baseline.asr,
                maghrib: baseline.maghrib,
                isha: baseline.isha
              }
            : {}
        }
      );

    const timingUpdate = {
      ...buildTimingUpdate(baseline || {}),
      ...buildTimingUpdate(validatedTimes)
    };

    let savedTiming;

    // --------------------------------------------------
    // UPDATE EXISTING RECORD
    // --------------------------------------------------
    if (existingTiming) {
      Object.assign(
        existingTiming,
        timingUpdate
      );

      savedTiming =
        await existingTiming.save();
    }

    // --------------------------------------------------
    // CREATE NEW RECORD
    // --------------------------------------------------
    else {
      savedTiming =
        await JamaatTiming.create({
          mosque: mosqueId,
          manager: managerId,
          date: timingDate,

          ...timingUpdate,

          isActive: true
        });
    }

    return res.status(
      existingTiming ? 200 : 201
    ).json({
      success: true,

      message: existingTiming
        ? 'Jamaat timings updated successfully.'
        : 'Jamaat timings submitted successfully.',

      data: savedTiming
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
};


// ======================================================
// GET ALL MANAGER SUBMISSIONS FOR A MOSQUE AND DATE
//
// GET /api/islamic/mosques/:mosqueId/jamaat-timings
//     ?date=2026-10-04
//
// This is NOT yet the public "winning timing" endpoint.
// It returns the manager submissions so our backend
// can inspect/compare them.
// ======================================================
const getMosqueTimingSubmissions =
  async (req, res) => {
    try {
      const { mosqueId } = req.params;
      const { date } = req.query;

      if (
        !mongoose.Types.ObjectId.isValid(mosqueId)
      ) {
        return res.status(400).json({
          success: false,
          message: 'Invalid mosque ID.'
        });
      }

      const mosque = await Mosque.findOne({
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

      const timingDate =
        validateSubmissionDate(date);

      // ------------------------------------------------
      // Get active approved managers.
      //
      // Sort:
      // 1. Higher average rating
      // 2. More ratings
      // 3. Earlier manager registration
      // ------------------------------------------------
      const managers =
        await MosqueManager.find({
          mosque: mosqueId,
          status: 'approved',
          isActive: true
        })
          .sort({
            averageRating: -1,
            ratingCount: -1,
            createdAt: 1
          })
          .lean();

      const managerIds =
        managers.map(
          manager => manager._id
        );

      const timings =
        await JamaatTiming.find({
          mosque: mosqueId,
          manager: {
            $in: managerIds
          },
          date: timingDate,
          isActive: true
        }).lean();

      // ------------------------------------------------
      // Put manager information beside each timing.
      // ------------------------------------------------
      const managerMap = new Map();

      for (const manager of managers) {
        managerMap.set(
          manager._id.toString(),
          manager
        );
      }

      const data = timings
        .map(timing => ({
          ...timing,

          managerInfo:
            managerMap.get(
              timing.manager.toString()
            ) || null
        }))
        .sort((a, b) => {
          const ratingA =
            a.managerInfo?.averageRating || 0;

          const ratingB =
            b.managerInfo?.averageRating || 0;

          if (ratingB !== ratingA) {
            return ratingB - ratingA;
          }

          const countA =
            a.managerInfo?.ratingCount || 0;

          const countB =
            b.managerInfo?.ratingCount || 0;

          return countB - countA;
        });

      return res.status(200).json({
        success: true,

        mosque: {
          id: mosque._id,
          name: mosque.name
        },

        date,

        count: data.length,
        data
      });
    } catch (error) {
      console.error(
        'Get Jamaat timing submissions error:',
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
          'Failed to retrieve Jamaat timings.'
      });
    }
  };


// ======================================================
// GET PUBLIC / DISPLAYED JAMAAT TIMINGS
//
// GET /api/islamic/mosques/:mosqueId/jamaat-timings/display
//     ?date=2026-10-04
//
// This is the endpoint the map/details screen can
// eventually use.
//
// It selects the most recently saved active manager schedule for that date.
// ======================================================
const getDisplayedJamaatTiming =
  async (req, res) => {
    try {
      const { mosqueId } = req.params;
      const { date } = req.query;

      if (
        !mongoose.Types.ObjectId.isValid(mosqueId)
      ) {
        return res.status(400).json({
          success: false,
          message: 'Invalid mosque ID.'
        });
      }

      const mosque = await Mosque.findOne({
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

      parseDateOnly(date);
      const { timing: selectedTiming, manager: selectedManager } =
        date < pakistanDateKey()
          ? { timing: await findHistoricalTiming(mosque, date), manager: null }
          : await findDisplayedTiming(mosqueId, validateSubmissionDate(date));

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
  };

async function getJamaatTimingHistory(req, res) {
  const { mosqueId } = req.params;
  if (!mongoose.Types.ObjectId.isValid(mosqueId)) {
    return res.status(400).json({ success: false, message: 'Invalid mosque ID.' });
  }
  try {
    if (req.query.before !== undefined) parseDateOnly(req.query.before);
  } catch (error) {
    return res.status(400).json({ success: false, message: error.message });
  }
  try {
    const mosque = await Mosque.findOne({ _id: mosqueId, isActive: true }).lean();
    if (!mosque) {
      return res.status(404).json({ success: false, message: 'Mosque not found.' });
    }
    const history = await listHistoricalTimings(mosque, req.query.before);
    res.set('Cache-Control', 'no-store');
    return res.status(200).json({
      success: true, mosque: { id: mosque._id, name: mosque.name }, ...history,
    });
  } catch (error) {
    console.error('Get Jamaat timing history error:', error.name);
    return res.status(500).json({ success: false, message: 'Could not load Jamaat timing history.' });
  }
}


module.exports = {
  submitJamaatTimings,
  getMosqueTimingSubmissions,
  getDisplayedJamaatTiming,
  getJamaatTimingHistory
};
