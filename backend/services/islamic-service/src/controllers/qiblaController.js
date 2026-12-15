const {
  calculateQiblaDirection,
} = require("../services/qiblaService");

class QiblaController {
  constructor({ calculateQiblaDirection: providedCalculateQiblaDirection = calculateQiblaDirection } = {}) {
    this.calculateQiblaDirection = providedCalculateQiblaDirection;
  }

  getQiblaDirection(req, res) {
    try {
      const latitude = Number(req.query.latitude);
      const longitude = Number(req.query.longitude);

      // Check that values were actually supplied.
      if (
        req.query.latitude === undefined ||
        req.query.longitude === undefined
      ) {
        return res.status(400).json({
          success: false,
          message:
            "Latitude and longitude are required.",
        });
      }

      // Check valid numeric values.
      if (
        !Number.isFinite(latitude) ||
        !Number.isFinite(longitude)
      ) {
        return res.status(400).json({
          success: false,
          message:
            "Latitude and longitude must be valid numbers.",
        });
      }

      // Latitude range.
      if (latitude < -90 || latitude > 90) {
        return res.status(400).json({
          success: false,
          message:
            "Latitude must be between -90 and 90.",
        });
      }

      // Longitude range.
      if (longitude < -180 || longitude > 180) {
        return res.status(400).json({
          success: false,
          message:
            "Longitude must be between -180 and 180.",
        });
      }

      const qiblaDirection =
        this.calculateQiblaDirection(latitude, longitude);

      return res.status(200).json({
        success: true,
        data: {
          latitude,
          longitude,
          qiblaDirection,
          unit: "degrees",
          reference: "true north",
        },
      });
    } catch (error) {
      console.error(
        "Error calculating Qibla direction:",
        error
      );

      return res.status(500).json({
        success: false,
        message:
          "Failed to calculate Qibla direction.",
      });
    }
  }
}

const instance = new QiblaController();
module.exports = {
  QiblaController,
  instance,
  getQiblaDirection: instance.getQiblaDirection.bind(instance),
};
