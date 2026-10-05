const mongoose = require('mongoose');

const Mosque = require('../models/Mosque');
const MosqueManager = require('../models/MosqueManager');

// ======================================================
// REGISTER / APPLY AS A MOSQUE MANAGER
//
// POST /api/islamic/mosques/:mosqueId/managers
// ======================================================
const registerAsManager = async (req, res) => {
  try {
    const { mosqueId } = req.params;

    // Logged-in user should later come from
    // the project's authentication middleware.
    const userId = req.user?.id || req.user?._id;

    // --------------------------------------
    // Authentication check
    // --------------------------------------
    if (!userId) {
      return res.status(401).json({
        success: false,
        message:
          'Authentication is required to register as a mosque manager.'
      });
    }

    if (!mongoose.Types.ObjectId.isValid(userId)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid user ID.'
      });
    }

    // --------------------------------------
    // Validate mosque ID
    // --------------------------------------
    if (!mongoose.Types.ObjectId.isValid(mosqueId)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid mosque ID.'
      });
    }

    // --------------------------------------
    // Make sure mosque exists
    // --------------------------------------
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

    // --------------------------------------
    // Check whether this user is already
    // registered for this mosque
    // --------------------------------------
    const existingManager =
      await MosqueManager.findOne({
        mosque: mosqueId,
        user: userId
      });

    if (existingManager) {
      return res.status(409).json({
        success: false,
        message:
          'You are already registered as a manager for this mosque.',
        data: existingManager
      });
    }

    // --------------------------------------
    // Create manager registration
    // --------------------------------------
    const manager = await MosqueManager.create({
      mosque: mosqueId,
      user: userId,
      status: 'approved',
      averageRating: 0,
      ratingCount: 0,
      isActive: true
    });

    return res.status(201).json({
      success: true,
      message:
        'Mosque manager registration submitted successfully.',
      data: manager
    });
  } catch (error) {
    // Handle duplicate index safely as well.
    if (error.code === 11000) {
      return res.status(409).json({
        success: false,
        message:
          'You are already registered as a manager for this mosque.'
      });
    }

    console.error(
      'Register mosque manager error:',
      error
    );

    return res.status(500).json({
      success: false,
      message:
        'Failed to register as mosque manager.'
    });
  }
};

// ======================================================
// GET MANAGERS OF ONE MOSQUE
//
// GET /api/islamic/mosques/:mosqueId/managers
// ======================================================
const getMosqueManagers = async (req, res) => {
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

    const managers = await MosqueManager.find({
      mosque: mosqueId,
      isActive: true
    })
      .sort({
        averageRating: -1,
        ratingCount: -1,
        createdAt: 1
      })
      .lean();

    return res.status(200).json({
      success: true,
      mosque: {
        id: mosque._id,
        name: mosque.name
      },
      count: managers.length,
      data: managers
    });
  } catch (error) {
    console.error(
      'Get mosque managers error:',
      error
    );

    return res.status(500).json({
      success: false,
      message:
        'Failed to retrieve mosque managers.'
    });
  }
};

// ======================================================
// GET ONE MANAGER
//
// GET /api/islamic/managers/:managerId
// ======================================================
const getManagerById = async (req, res) => {
  try {
    const { managerId } = req.params;

    if (!mongoose.Types.ObjectId.isValid(managerId)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid manager ID.'
      });
    }

    const manager = await MosqueManager.findOne({
      _id: managerId,
      isActive: true
    })
      .populate('mosque', 'name address location')
      .lean();

    if (!manager) {
      return res.status(404).json({
        success: false,
        message: 'Mosque manager not found.'
      });
    }

    return res.status(200).json({
      success: true,
      data: manager
    });
  } catch (error) {
    console.error(
      'Get mosque manager error:',
      error
    );

    return res.status(500).json({
      success: false,
      message:
        'Failed to retrieve mosque manager.'
    });
  }
};

// Authenticated lookup of the current user's persisted registration.
const getMyMosqueManager = async (req, res) => {
  try {
    const { mosqueId } = req.params;
    const userId = req.user?.id || req.user?._id;
    if (!userId) {
      return res.status(401).json({ success: false, message: 'Authentication is required.' });
    }
    if (!mongoose.Types.ObjectId.isValid(mosqueId) ||
        !mongoose.Types.ObjectId.isValid(userId)) {
      return res.status(400).json({ success: false, message: 'Invalid mosque or user ID.' });
    }
    const mosque = await Mosque.findOne({ _id: mosqueId, isActive: true }).lean();
    if (!mosque) {
      return res.status(404).json({ success: false, message: 'Mosque not found.' });
    }
    // Include inactive registrations: they are still registered, but must
    // not be granted timing-management access by the frontend.
    const manager = await MosqueManager.findOne({ mosque: mosqueId, user: userId }).lean();
    res.set('Cache-Control', 'no-store');
    return res.status(200).json({ success: true, data: manager });
  } catch (error) {
    console.error('Get own mosque manager error:', error);
    return res.status(500).json({ success: false, message: 'Failed to check manager registration.' });
  }
};

const getMyManagerStatus = async (req, res) => {
  try {
    const isManager = Boolean(await MosqueManager.exists({
      user: req.user.id || req.user._id, status: 'approved', isActive: true
    }));
    res.set('Cache-Control', 'no-store');
    return res.status(200).json({ success: true, data: { isManager } });
  } catch (error) {
    return res.status(500).json({ success: false, message: 'Failed to check manager registration.' });
  }
};

module.exports = {
  getMyManagerStatus,
  registerAsManager,
  getMyMosqueManager,
  getMosqueManagers,
  getManagerById
};