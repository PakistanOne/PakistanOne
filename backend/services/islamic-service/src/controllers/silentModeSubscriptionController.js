const mongoose = require('mongoose');

const Mosque = require('../models/Mosque');
const SilentModeSubscription = require(
  '../models/SilentModeSubscription'
);

// ======================================================
// ENABLE / UPDATE SILENT-MODE REMINDER
//
// PUT /api/islamic/mosques/:mosqueId/silent-reminder
// ======================================================
const enableSilentReminder = async (req, res) => {
  try {
    const { mosqueId } = req.params;

    const userId =
      req.user?.id || req.user?._id;

    const {
      notifyBeforeMinutes = 5,
      restoreAfterMinutes = 15
    } = req.body || {};

    // --------------------------------------------------
    // Authentication
    // --------------------------------------------------
    if (!userId) {
      return res.status(401).json({
        success: false,
        message:
          'Authentication is required to enable the silent reminder.'
      });
    }

    if (!mongoose.Types.ObjectId.isValid(userId)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid user ID.'
      });
    }

    // --------------------------------------------------
    // Mosque validation
    // --------------------------------------------------
    if (!mongoose.Types.ObjectId.isValid(mosqueId)) {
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

    // --------------------------------------------------
    // Preference validation
    // --------------------------------------------------
    const notifyMinutes = Number(notifyBeforeMinutes);
    const restoreMinutes = Number(restoreAfterMinutes);

    if (
      !Number.isInteger(notifyMinutes) ||
      notifyMinutes < 1 ||
      notifyMinutes > 60
    ) {
      return res.status(400).json({
        success: false,
        message:
          'notifyBeforeMinutes must be an integer between 1 and 60.'
      });
    }

    if (
      !Number.isInteger(restoreMinutes) ||
      restoreMinutes < 1 ||
      restoreMinutes > 60
    ) {
      return res.status(400).json({
        success: false,
        message:
          'restoreAfterMinutes must be an integer between 1 and 60.'
      });
    }

    // --------------------------------------------------
    // Create the preference if it doesn't exist.
    // Otherwise enable/update the existing preference.
    // --------------------------------------------------
    const subscription =
      await SilentModeSubscription.findOneAndUpdate(
        {
          userId,
          mosque: mosqueId
        },
        {
          $set: {
            isEnabled: true,
            notifyBeforeMinutes: notifyMinutes,
            restoreAfterMinutes: restoreMinutes
          }
        },
        {
          upsert: true,
          returnDocument: 'after',
          runValidators: true,
          setDefaultsOnInsert: true
        }
      );

    return res.status(200).json({
      success: true,
      message: 'Silent-mode reminder enabled successfully.',
      data: subscription
    });
  } catch (error) {
    console.error(
      'Enable silent reminder error:',
      error
    );

    return res.status(500).json({
      success: false,
      message:
        'Failed to enable silent-mode reminder.'
    });
  }
};


// ======================================================
// DISABLE SILENT-MODE REMINDER
//
// DELETE /api/islamic/mosques/:mosqueId/silent-reminder
//
// We keep the record and set isEnabled=false so the
// user's preferences can be restored if enabled again.
// ======================================================
const disableSilentReminder = async (req, res) => {
  try {
    const { mosqueId } = req.params;

    const userId =
      req.user?.id || req.user?._id;

    if (!userId) {
      return res.status(401).json({
        success: false,
        message:
          'Authentication is required to disable the silent reminder.'
      });
    }

    if (
      !mongoose.Types.ObjectId.isValid(userId) ||
      !mongoose.Types.ObjectId.isValid(mosqueId)
    ) {
      return res.status(400).json({
        success: false,
        message: 'Invalid user or mosque ID.'
      });
    }

    const subscription =
      await SilentModeSubscription.findOneAndUpdate(
        {
          userId,
          mosque: mosqueId
        },
        {
          $set: {
            isEnabled: false
          }
        },
        {
          returnDocument: 'after'
        }
      );

    if (!subscription) {
      return res.status(404).json({
        success: false,
        message:
          'Silent-mode reminder subscription not found.'
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Silent-mode reminder disabled successfully.',
      data: subscription
    });
  } catch (error) {
    console.error(
      'Disable silent reminder error:',
      error
    );

    return res.status(500).json({
      success: false,
      message:
        'Failed to disable silent-mode reminder.'
    });
  }
};


// ======================================================
// GET SILENT-MODE REMINDER FOR ONE MOSQUE
//
// GET /api/islamic/mosques/:mosqueId/silent-reminder
// ======================================================
const getSilentReminder = async (req, res) => {
  try {
    const { mosqueId } = req.params;

    const userId =
      req.user?.id || req.user?._id;

    if (!userId) {
      return res.status(401).json({
        success: false,
        message: 'Authentication is required.'
      });
    }

    if (
      !mongoose.Types.ObjectId.isValid(userId) ||
      !mongoose.Types.ObjectId.isValid(mosqueId)
    ) {
      return res.status(400).json({
        success: false,
        message: 'Invalid user or mosque ID.'
      });
    }

    const subscription =
      await SilentModeSubscription.findOne({
        userId,
        mosque: mosqueId
      }).lean();

    return res.status(200).json({
      success: true,

      data: subscription || {
        mosque: mosqueId,
        isEnabled: false,
        notifyBeforeMinutes: 5,
        restoreAfterMinutes: 15
      }
    });
  } catch (error) {
    console.error(
      'Get silent reminder error:',
      error
    );

    return res.status(500).json({
      success: false,
      message:
        'Failed to retrieve silent-mode reminder.'
    });
  }
};


// ======================================================
// GET ALL ENABLED SILENT REMINDERS FOR LOGGED-IN USER
//
// GET /api/islamic/silent-reminders
//
// Flutter can use this when the app starts to refresh/
// reschedule the user's local Jamaat notifications.
// ======================================================
const getMySilentReminders = async (req, res) => {
  try {
    const userId =
      req.user?.id || req.user?._id;

    if (!userId) {
      return res.status(401).json({
        success: false,
        message: 'Authentication is required.'
      });
    }

    if (!mongoose.Types.ObjectId.isValid(userId)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid user ID.'
      });
    }

    const subscriptions =
      await SilentModeSubscription.find({
        userId,
        isEnabled: true
      })
        .populate(
          'mosque',
          'name address location'
        )
        .sort({
          createdAt: -1
        })
        .lean();

    return res.status(200).json({
      success: true,
      count: subscriptions.length,
      data: subscriptions
    });
  } catch (error) {
    console.error(
      'Get my silent reminders error:',
      error
    );

    return res.status(500).json({
      success: false,
      message:
        'Failed to retrieve silent-mode reminders.'
    });
  }
};


module.exports = {
  enableSilentReminder,
  disableSilentReminder,
  getSilentReminder,
  getMySilentReminders
};