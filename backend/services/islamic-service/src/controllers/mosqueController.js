const MosqueRepository = require('../repositories/MosqueRepository');
const { Mosque: MosqueDomain } = require('../domain/Mosque');
const mongoose = require('mongoose');

const Mosque = require('../models/Mosque');

class MosqueController {
  constructor({
    mongoose: providedMongoose = mongoose,
    Mosque: providedMosque = new MosqueRepository(Mosque),
  } = {}) {
    this.mongoose = providedMongoose;
    this.Mosque = providedMosque;
  }

  async registerMosque(req, res) {
    try {
      const {
        name,
        address = '',
        latitude,
        longitude
      } = req.body;

      // User ID should come from authentication middleware.
      // For now, we expect req.user.id or req.user._id.
      const userId = req.user?.id || req.user?._id;

      // -------------------------------
      // Validate logged-in user
      // -------------------------------
      if (!userId) {
        return res.status(401).json({
          success: false,
          message: 'Authentication is required to register a mosque.'
        });
      }

      if (!this.mongoose.Types.ObjectId.isValid(userId)) {
        return res.status(400).json({
          success: false,
          message: 'Invalid user ID.'
        });
      }

      // -------------------------------
      // Validate mosque name
      // -------------------------------
      if (!name || typeof name !== 'string' || !name.trim()) {
        return res.status(400).json({
          success: false,
          message: 'Mosque name is required.'
        });
      }

      // -------------------------------
      // Validate coordinates
      // -------------------------------
      const lat = Number(latitude);
      const lng = Number(longitude);

      if (
        latitude === undefined ||
        longitude === undefined ||
        !Number.isFinite(lat) ||
        !Number.isFinite(lng)
      ) {
        return res.status(400).json({
          success: false,
          message: 'Valid latitude and longitude are required.'
        });
      }

      if (lat < -90 || lat > 90) {
        return res.status(400).json({
          success: false,
          message: 'Latitude must be between -90 and 90.'
        });
      }

      if (lng < -180 || lng > 180) {
        return res.status(400).json({
          success: false,
          message: 'Longitude must be between -180 and 180.'
        });
      }

      // -------------------------------
      // Prevent obvious duplicate mosque
      // registration near same location.
      //
      // Search within 50 metres.
      // -------------------------------
      const nearbyDuplicate = await this.Mosque.findOne({
        isActive: true,

        location: {
          $near: {
            $geometry: {
              type: 'Point',
              coordinates: [lng, lat]
            },

            $maxDistance: 50
          }
        }
      });

      if (nearbyDuplicate) {
        return res.status(409).json({
          success: false,
          message:
            'A mosque is already registered very close to this location.',
          data: nearbyDuplicate
        });
      }

      // -------------------------------
      // Create mosque
      // GeoJSON = [longitude, latitude]
      // -------------------------------
      const mosque = await this.Mosque.create(MosqueDomain.registrationData(name, address, lat, lng, userId));

      return res.status(201).json({
        success: true,
        message: 'Mosque registered successfully.',
        data: mosque,
        managerRegistration: { isRegistered: false }
      });
    } catch (error) {
      console.error('Register mosque error:', error);

      return res.status(500).json({
        success: false,
        message: 'Failed to register mosque.'
      });
    }
  }

  async getNearbyMosques(req, res) {
    try {
      const {
        latitude,
        longitude,
        radius = 5
      } = req.query;

      const lat = Number(latitude);
      const lng = Number(longitude);
      const radiusKm = Number(radius);

      // -------------------------------
      // Validate coordinates
      // -------------------------------
      if (
        latitude === undefined ||
        longitude === undefined ||
        !Number.isFinite(lat) ||
        !Number.isFinite(lng)
      ) {
        return res.status(400).json({
          success: false,
          message: 'Valid latitude and longitude are required.'
        });
      }

      if (lat < -90 || lat > 90) {
        return res.status(400).json({
          success: false,
          message: 'Latitude must be between -90 and 90.'
        });
      }

      if (lng < -180 || lng > 180) {
        return res.status(400).json({
          success: false,
          message: 'Longitude must be between -180 and 180.'
        });
      }

      // -------------------------------
      // Validate radius
      // -------------------------------
      if (
        !Number.isFinite(radiusKm) ||
        radiusKm <= 0
      ) {
        return res.status(400).json({
          success: false,
          message: 'Radius must be greater than 0.'
        });
      }

      // Keep map searches reasonable.
      const finalRadiusKm = Math.min(radiusKm, 50);

      // -------------------------------
      // MongoDB geospatial search
      // -------------------------------
      const mosques = await this.Mosque.find({
        isActive: true,

        location: {
          $near: {
            $geometry: {
              type: 'Point',
              coordinates: [lng, lat]
            },

            $maxDistance:
              finalRadiusKm * 1000
          }
        }
      }).lean();

      return res.status(200).json({
        success: true,

        search: {
          latitude: lat,
          longitude: lng,
          radiusKm: finalRadiusKm
        },

        count: mosques.length,
        data: mosques
      });
    } catch (error) {
      console.error(
        'Get nearby mosques error:',
        error
      );

      return res.status(500).json({
        success: false,
        message: 'Failed to retrieve nearby mosques.'
      });
    }
  }

  async getMosqueById(req, res) {
    try {
      const { mosqueId } = req.params;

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

      return res.status(200).json({
        success: true,
        data: mosque,
        managerRegistration: { isRegistered: false }
      });
    } catch (error) {
      console.error(
        'Get mosque details error:',
        error
      );

      return res.status(500).json({
        success: false,
        message: 'Failed to retrieve mosque details.'
      });
    }
  }
}

const instance = new MosqueController();
module.exports = {
  MosqueController,
  instance,
  registerMosque: instance.registerMosque.bind(instance),
  getNearbyMosques: instance.getNearbyMosques.bind(instance),
  getMosqueById: instance.getMosqueById.bind(instance),
};
