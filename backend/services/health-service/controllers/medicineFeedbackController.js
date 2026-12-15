const Medicine = require('../models/Medicine');
const MedicineFeedback = require('../models/MedicineFeedback');

class MedicineFeedbackController {
  Medicine = Medicine;
  MedicineFeedback = MedicineFeedback;

  // SUBMIT OR UPDATE MEDICINE FEEDBACK
  async submitMedicineFeedback(req, res) {
    try {
      const {
        medicineId,
        userId,
        rating,
        feedback,
      } = req.body;

      // Validate required fields
      if (!medicineId || !userId || rating == null || !feedback) {
        return res.status(400).json({
          success: false,
          message:
            'Medicine, user, rating and feedback are required.',
        });
      }

      const numericRating = Number(rating);

      if (
        !Number.isFinite(numericRating) ||
        numericRating < 1 ||
        numericRating > 5
      ) {
        return res.status(400).json({
          success: false,
          message: 'Rating must be between 1 and 5.',
        });
      }

      const cleanFeedback = String(feedback).trim();

      if (!cleanFeedback) {
        return res.status(400).json({
          success: false,
          message: 'Feedback cannot be empty.',
        });
      }

      // Make sure the reviewed medicine exists in our
      // own selected medicine database.
      const medicine = await this.Medicine.findById(medicineId).lean();

      if (!medicine) {
        return res.status(404).json({
          success: false,
          message:
            'Medicine was not found in the selected medicine list.',
        });
      }

      // One review per user per medicine.
      // If the user reviews the same medicine again,
      // update the existing review.
      const review = await this.MedicineFeedback.findOneAndUpdate(
        {
          medicine: medicineId,
          userId: String(userId).trim(),
        },
        {
          medicine: medicineId,
          userId: String(userId).trim(),
          rating: numericRating,
          feedback: cleanFeedback,
        },
        {
          new: true,
          upsert: true,
          runValidators: true,
          setDefaultsOnInsert: true,
        }
      );

      return res.status(200).json({
        success: true,
        message: 'Your medicine feedback has been saved.',
        review,
      });
    } catch (error) {
      console.error('Submit medicine feedback error:', error);

      return res.status(500).json({
        success: false,
        message: 'Unable to save medicine feedback.',
      });
    }
  }

  // GET REVIEWS FOR ONE MEDICINE
  async getMedicineFeedback(req, res) {
    try {
      const medicineId = String(
        req.params.medicineId || ''
      ).trim();

      if (!medicineId) {
        return res.status(400).json({
          success: false,
          message: 'Medicine ID is required.',
        });
      }

      const medicine = await this.Medicine.findById(medicineId).lean();

      if (!medicine) {
        return res.status(404).json({
          success: false,
          message: 'Medicine not found.',
        });
      }

      const reviews = await this.MedicineFeedback.find({
        medicine: medicineId,
      })
        .sort({
          createdAt: -1,
        })
        .lean();

      const reviewCount = reviews.length;

      const averageRating =
        reviewCount === 0
          ? 0
          : reviews.reduce(
              (total, review) => total + review.rating,
              0
            ) / reviewCount;

      return res.status(200).json({
        success: true,
        medicine: {
          _id: medicine._id,
          formula: medicine.formula,
          productName: medicine.productName,
          manufacturer: medicine.manufacturer,
          packSize: medicine.packSize,
          price: medicine.price,
          priceText: medicine.priceText,
        },
        averageRating: Number(averageRating.toFixed(1)),
        reviewCount,
        reviews,
      });
    } catch (error) {
      console.error('Get medicine feedback error:', error);

      return res.status(500).json({
        success: false,
        message: 'Unable to load medicine feedback.',
      });
    }
  }

  // GET BEST RATED MEDICINES
  async getBestRatedMedicines(req, res) {
    try {
      const ratings = await this.MedicineFeedback.aggregate([
        {
          $group: {
            _id: '$medicine',
            averageRating: {
              $avg: '$rating',
            },
            reviewCount: {
              $sum: 1,
            },
          },
        },

        // A medicine must have at least one review.
        {
          $match: {
            reviewCount: {
              $gte: 1,
            },
          },
        },

        {
          $sort: {
            averageRating: -1,
            reviewCount: -1,
          },
        },

        {
          $lookup: {
            from: this.Medicine.collection.name,
            localField: '_id',
            foreignField: '_id',
            as: 'medicine',
          },
        },

        {
          $unwind: '$medicine',
        },

        {
          $project: {
            _id: 0,

            medicineId: '$medicine._id',

            formula: '$medicine.formula',

            productName: '$medicine.productName',

            manufacturer: '$medicine.manufacturer',

            category: '$medicine.category',

            packSize: '$medicine.packSize',

            price: '$medicine.price',

            priceText: '$medicine.priceText',

            barcode: '$medicine.barcode',

            averageRating: {
              $round: ['$averageRating', 1],
            },

            reviewCount: 1,
          },
        },
      ]);

      return res.status(200).json({
        success: true,
        count: ratings.length,
        medicines: ratings,
      });
    } catch (error) {
      console.error('Best rated medicines error:', error);

      return res.status(500).json({
        success: false,
        message:
          'Unable to load best rated medicines.',
      });
    }
  }
}

const instance = new MedicineFeedbackController();

module.exports = {
  submitMedicineFeedback: instance.submitMedicineFeedback.bind(instance),
  getMedicineFeedback: instance.getMedicineFeedback.bind(instance),
  getBestRatedMedicines: instance.getBestRatedMedicines.bind(instance),
};
