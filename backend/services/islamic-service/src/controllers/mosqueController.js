const mongoose = require('mongoose');
const Mosque = require('../models/Mosque');
const MosqueManager = require('../models/MosqueManager');
const { PRAYERS, validateSubmissionDate, validateTime } = require('../services/jamaatTimingService');

// ======================================================
// REGISTER A NEW MOSQUE
// POST /api/islamic/mosques
// ======================================================
const registerMosque = async (req, res) => {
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

    if (!mongoose.Types.ObjectId.isValid(userId)) {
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

    let initialJamaatTimings;
    if (req.body.timings !== undefined) {
      try {
        const date = validateSubmissionDate(req.body.date);
        const times = req.body.timings;
        if (!times || PRAYERS.some(p => typeof times[p] !== 'string' ||
          !/^([01]\d|2[0-3]):[0-5]\d$/.test(times[p]))) {
          throw new Error('Provide all five Jamaat timings in HH:MM format.');
        }
        for (const prayer of PRAYERS) validateTime(times[prayer], prayer);
        // A new mosque needs its entire schedule, including today's passed prayers.
        initialJamaatTimings = { date, ...Object.fromEntries(PRAYERS.map(p => [p, times[p]])) };
      } catch (error) {
        return res.status(400).json({ success: false, message: error.message });
      }
    }
    const existingManager = await MosqueManager.exists({ user: userId, status: 'approved', isActive: true });
    const enrollManager = Boolean(existingManager) || req.body.registerAsManager === true;

    // -------------------------------
    // Prevent obvious duplicate mosque
    // registration near same location.
    //
    // Search within 50 metres.
    // -------------------------------
    const nearbyDuplicate = await Mosque.findOne({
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
    let mosque;
    let manager;
    await mongoose.connection.transaction(async session => {
    [mosque] = await Mosque.create([{
      name: name.trim(),

      address:
        typeof address === 'string'
          ? address.trim()
          : '',

      location: {
        type: 'Point',
        coordinates: [lng, lat]
      },

      registeredBy: userId,
      ...(initialJamaatTimings ? { initialJamaatTimings } : {})
    }], { session });
    if (enrollManager) {
      [manager] = await MosqueManager.create([{ mosque: mosque._id, user: userId,
        status: 'approved', isActive: true }], { session });
    }
    });

    return res.status(201).json({
      success: true,
      message: 'Mosque registered successfully.',
      data: mosque,
      managerRegistration: manager ? { isRegistered: true, managerId: manager._id } : { isRegistered: false }
    });
  } catch (error) {
    console.error('Register mosque error:', error);

    return res.status(500).json({
      success: false,
      message: 'Failed to register mosque.'
    });
  }
};

// ======================================================
// GET NEARBY MOSQUES
//
// GET /api/islamic/mosques/nearby
//     ?latitude=34.1688
//     &longitude=73.2215
//     &radius=5
//
// radius is in kilometres.
// ======================================================
const getNearbyMosques = async (req, res) => {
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
    const mosques = await Mosque.find({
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
};

// ======================================================
// GET ONE MOSQUE
// GET /api/islamic/mosques/:mosqueId
// ======================================================
const getMosqueById = async (req, res) => {
  try {
    const { mosqueId } = req.params;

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

    return res.status(200).json({
      success: true,
      data: mosque,
      managerRegistration: manager ? { isRegistered: true, managerId: manager._id } : { isRegistered: false }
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
};

module.exports = {
  registerMosque,
  getNearbyMosques,
  getMosqueById
};