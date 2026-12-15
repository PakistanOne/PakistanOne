const SilentModeSubscriptionRepository = require('../repositories/SilentModeSubscriptionRepository');
const MosqueRepository = require('../repositories/MosqueRepository');
const { Mosque: MosqueDomain } = require('../domain/Mosque');
const { SilentReminder } = require('../domain/SilentReminder');
const mongoose = require('mongoose');

const Mosque = require('../models/Mosque');

const SilentModeSubscription = require(
  '../models/SilentModeSubscription'
);

class SilentModeSubscriptionController {
  constructor({
    mongoose: providedMongoose = mongoose,
    Mosque: providedMosque = new MosqueRepository(Mosque),
    SilentModeSubscription: providedSilentModeSubscription = new SilentModeSubscriptionRepository(SilentModeSubscription),
  } = {}) {
    this.mongoose = providedMongoose;
    this.Mosque = providedMosque;
    this.SilentModeSubscription = providedSilentModeSubscription;
  }

  async enableSilentReminder(req, res) {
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

      if (!this.mongoose.Types.ObjectId.isValid(userId)) {
        return res.status(400).json({
          success: false,
          message: 'Invalid user ID.'
        });
      }

      // --------------------------------------------------
      // Mosque validation
      // --------------------------------------------------
      if (!this.mongoose.Types.ObjectId.isValid(mosqueId)) {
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

      // --------------------------------------------------
      // Preference validation
      // --------------------------------------------------
      const notifyMinutes = Number(notifyBeforeMinutes);
      const restoreMinutes = Number(restoreAfterMinutes);

      if (!SilentReminder.isValidMinutes(notifyMinutes)) {
        return res.status(400).json({
          success: false,
          message:
            'notifyBeforeMinutes must be an integer between 1 and 60.'
        });
      }

      if (!SilentReminder.isValidMinutes(restoreMinutes)) {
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
      const reminder = new SilentReminder(new MosqueDomain(mosqueId), userId, notifyMinutes, restoreMinutes);
      const subscription = await this.SilentModeSubscription.findOneAndUpdate(
        reminder.ownerFilter(),
        { $set: reminder.enabledSettings() },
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
  }

  async disableSilentReminder(req, res) {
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
        !this.mongoose.Types.ObjectId.isValid(userId) ||
        !this.mongoose.Types.ObjectId.isValid(mosqueId)
      ) {
        return res.status(400).json({
          success: false,
          message: 'Invalid user or mosque ID.'
        });
      }

      const subscription =
        await this.SilentModeSubscription.findOneAndUpdate(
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
  }

  async getSilentReminder(req, res) {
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
        !this.mongoose.Types.ObjectId.isValid(userId) ||
        !this.mongoose.Types.ObjectId.isValid(mosqueId)
      ) {
        return res.status(400).json({
          success: false,
          message: 'Invalid user or mosque ID.'
        });
      }

      const subscription =
        await this.SilentModeSubscription.findOne({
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
  }

  async getMySilentReminders(req, res) {
    try {
      const userId =
        req.user?.id || req.user?._id;

      if (!userId) {
        return res.status(401).json({
          success: false,
          message: 'Authentication is required.'
        });
      }

      if (!this.mongoose.Types.ObjectId.isValid(userId)) {
        return res.status(400).json({
          success: false,
          message: 'Invalid user ID.'
        });
      }

      const subscriptions =
        await this.SilentModeSubscription.find({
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
  }
}

const instance = new SilentModeSubscriptionController();
module.exports = {
  SilentModeSubscriptionController,
  instance,
  enableSilentReminder: instance.enableSilentReminder.bind(instance),
  disableSilentReminder: instance.disableSilentReminder.bind(instance),
  getSilentReminder: instance.getSilentReminder.bind(instance),
  getMySilentReminders: instance.getMySilentReminders.bind(instance),
};
