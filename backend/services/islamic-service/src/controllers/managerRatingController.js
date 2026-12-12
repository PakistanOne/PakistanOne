const mongoose = require('mongoose');

const Mosque = require('../models/Mosque');
const MosqueManager = require('../models/MosqueManager');
const ManagerRating = require('../models/ManagerRating');
const { approved } = require('./mosqueManagerController');


// ======================================================
// RECALCULATE MANAGER RATING
//
// After a user adds or changes a rating, calculate:
// - averageRating
// - ratingCount
//
// Then store the updated values in MosqueManager.
// ======================================================
const recalculateManagerRating = async (
  managerId,
  mosqueId
) => {
  const result = await ManagerRating.aggregate([
    {
      $match: {
        manager: new mongoose.Types.ObjectId(managerId),
        mosque: new mongoose.Types.ObjectId(mosqueId)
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

  await MosqueManager.findByIdAndUpdate(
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
};


// ======================================================
// RATE / UPDATE RATING FOR A MANAGER
//
// PUT /api/islamic/managers/:managerId/rating
//
// Body:
// {
//   "rating": 5
// }
//
// If this user already rated the manager,
// the existing rating is UPDATED.
// ======================================================
const rateManager = async (req, res) => {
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

    if (!mongoose.Types.ObjectId.isValid(userId)) {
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
      !mongoose.Types.ObjectId.isValid(managerId)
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

    if (
      !Number.isInteger(numericRating) ||
      numericRating < 1 ||
      numericRating > 5
    ) {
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
      await MosqueManager.findOne({
        _id: managerId,
        ...approved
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
    const mosque = await Mosque.findOne({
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
    if (
      manager.user.toString() ===
      userId.toString()
    ) {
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
      await ManagerRating.findOne({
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
        await ManagerRating.create({
          manager: manager._id,
          mosque: mosque._id,
          userId,
          rating: numericRating
        });

      message =
        'Manager rated successfully.';
    }

    // --------------------------------------------------
    // Recalculate manager average + rating count
    // --------------------------------------------------
    const ratingSummary =
      await recalculateManagerRating(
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
};


// ======================================================
// GET MANAGER RATING SUMMARY
//
// GET /api/islamic/managers/:managerId/rating
// ======================================================
const getManagerRating = async (req, res) => {
  try {
    const { managerId } = req.params;

    if (
      !mongoose.Types.ObjectId.isValid(managerId)
    ) {
      return res.status(400).json({
        success: false,
        message: 'Invalid manager ID.'
      });
    }

    const manager =
      await MosqueManager.findOne({
        _id: managerId,
        ...approved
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
};


module.exports = {
  rateManager,
  getManagerRating,
  recalculateManagerRating
};