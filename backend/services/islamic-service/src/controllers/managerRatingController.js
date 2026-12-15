const MosqueManagerRepository = require('../repositories/MosqueManagerRepository');
const MosqueRepository = require('../repositories/MosqueRepository');
const ManagerRatingRepository = require('../repositories/ManagerRatingRepository');
const { Mosque: MosqueDomain } = require('../domain/Mosque');
const { MosqueManager: Manager } = require('../domain/MosqueManager');
const { ManagerRating: Rating } = require('../domain/ManagerRating');
const mongoose = require('mongoose');

const Mosque = require('../models/Mosque');

const MosqueManager = require('../models/MosqueManager');

const ManagerRating = require('../models/ManagerRating');

const { approved } = require('./mosqueManagerController');

class ManagerRatingController {
  constructor({
    mongoose: providedMongoose = mongoose,
    Mosque: providedMosque = new MosqueRepository(Mosque),
    MosqueManager: providedMosqueManager = new MosqueManagerRepository(MosqueManager),
    ManagerRating: providedManagerRating = new ManagerRatingRepository(ManagerRating),
    approved: providedApproved = approved,
  } = {}) {
    this.mongoose = providedMongoose;
    this.Mosque = providedMosque;
    this.MosqueManager = providedMosqueManager;
    this.ManagerRating = providedManagerRating;
    this.approved = providedApproved;
  }

  async recalculateManagerRating(managerId, mosqueId) {
    const result = await this.ManagerRating.aggregate([
      {
        $match: {
          manager: new this.mongoose.Types.ObjectId(managerId),
          mosque: new this.mongoose.Types.ObjectId(mosqueId)
        }
      },

      {
        $group: {
          _id: '$manager',

          averageRating: {
            $avg: '$rating'
          },

          ratingCount: {
            $sum: 1
          }
        }
      }
    ]);

    let averageRating = 0;
    let ratingCount = 0;

    if (result.length > 0) {
      averageRating = Number(
        result[0].averageRating.toFixed(2)
      );

      ratingCount = result[0].ratingCount;
    }

    await this.MosqueManager.findByIdAndUpdate(
      managerId,
      {
        averageRating,
        ratingCount
      },
      {
        runValidators: true
      }
    );

    return {
      averageRating,
      ratingCount
    };
  }

  async rateManager(req, res) {
    try {
      const { managerId } = req.params;
      const { rating } = req.body;

      // Logged-in user from authentication middleware
      const userId =
        req.user?.id || req.user?._id;

      // --------------------------------------------------
      // Authentication
      // --------------------------------------------------
      if (!userId) {
        return res.status(401).json({
          success: false,
          message:
            'Authentication is required to rate a mosque manager.'
        });
      }

      if (!this.mongoose.Types.ObjectId.isValid(userId)) {
        return res.status(400).json({
          success: false,
          message: 'Invalid user ID.'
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
          message: 'Invalid manager ID.'
        });
      }

      // --------------------------------------------------
      // Rating must be 1, 2, 3, 4 or 5
      // --------------------------------------------------
      const numericRating = Number(rating);

      if (!Rating.isValid(numericRating)) {
        return res.status(400).json({
          success: false,
          message:
            'Rating must be an integer between 1 and 5.'
        });
      }

      // --------------------------------------------------
      // Manager must exist and be approved/active
      // --------------------------------------------------
      const manager =
        await this.MosqueManager.findOne({
          _id: managerId,
          ...this.approved
        });

      if (!manager) {
        return res.status(404).json({
          success: false,
          message:
            'Approved mosque manager not found.'
        });
      }

      // --------------------------------------------------
      // Mosque must still exist and be active
      // --------------------------------------------------
      const mosque = await this.Mosque.findOne({
        _id: manager.mosque,
        isActive: true
      });

      if (!mosque) {
        return res.status(404).json({
          success: false,
          message: 'Mosque not found.'
        });
      }

      // --------------------------------------------------
      // A manager should not rate themselves.
      // --------------------------------------------------
      const proposedRating = new Rating(
        new Manager(manager._id, new MosqueDomain(mosque._id), manager.user), userId, numericRating
      );
      if (proposedRating.isSelfRating()) {
        return res.status(403).json({
          success: false,
          message:
            'A mosque manager cannot rate themselves.'
        });
      }

      // --------------------------------------------------
      // Find existing rating from this user.
      // --------------------------------------------------
      let managerRating =
        await this.ManagerRating.findOne({
          manager: manager._id,
          mosque: mosque._id,
          userId
        });

      let message;

      // --------------------------------------------------
      // UPDATE existing rating
      // --------------------------------------------------
      if (managerRating) {
        managerRating.rating = numericRating;

        await managerRating.save();

        message =
          'Manager rating updated successfully.';
      }

      // --------------------------------------------------
      // CREATE first rating
      // --------------------------------------------------
      else {
        managerRating =
          await this.ManagerRating.create(proposedRating.toRecord());

        message =
          'Manager rated successfully.';
      }

      // --------------------------------------------------
      // Recalculate manager average + rating count
      // --------------------------------------------------
      const ratingSummary =
        await this.recalculateManagerRating(
          manager._id,
          mosque._id
        );

      return res.status(200).json({
        success: true,
        message,

        data: {
          rating: managerRating,

          managerRating: {
            averageRating:
              ratingSummary.averageRating,

            ratingCount:
              ratingSummary.ratingCount
          }
        }
      });
    } catch (error) {
      console.error(
        'Rate mosque manager error:',
        error
      );

      if (error.code === 11000) {
        return res.status(409).json({
          success: false,
          message:
            'A rating from this user already exists.'
        });
      }

      return res.status(500).json({
        success: false,
        message:
          'Failed to rate mosque manager.'
      });
    }
  }

  async getManagerRating(req, res) {
    try {
      const { managerId } = req.params;

      if (
        !this.mongoose.Types.ObjectId.isValid(managerId)
      ) {
        return res.status(400).json({
          success: false,
          message: 'Invalid manager ID.'
        });
      }

      const manager =
        await this.MosqueManager.findOne({
          _id: managerId,
          ...this.approved
        }).lean();

      if (!manager) {
        return res.status(404).json({
          success: false,
          message:
            'Mosque manager not found.'
        });
      }

      return res.status(200).json({
        success: true,

        data: {
          managerId: manager._id,
          mosqueId: manager.mosque,

          averageRating:
            manager.averageRating,

          ratingCount:
            manager.ratingCount
        }
      });
    } catch (error) {
      console.error(
        'Get manager rating error:',
        error
      );

      return res.status(500).json({
        success: false,
        message:
          'Failed to retrieve manager rating.'
      });
    }
  }
}

const instance = new ManagerRatingController();
module.exports = {
  ManagerRatingController,
  instance,
  rateManager: instance.rateManager.bind(instance),
  getManagerRating: instance.getManagerRating.bind(instance),
  recalculateManagerRating: instance.recalculateManagerRating.bind(instance),
};
