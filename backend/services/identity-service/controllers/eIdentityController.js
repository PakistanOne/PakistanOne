const eIdentityService = require('../services/eIdentityService');
const { ProfileAlreadyExistsError, ProfileNotFoundError } = require('../services/eIdentityService');

const handleServiceError = (res, error) => {
  if (error instanceof ProfileAlreadyExistsError) {
    return res.status(409).json({ success: false, message: error.message });
  }
  if (error instanceof ProfileNotFoundError) {
    return res.status(404).json({ success: false, message: error.message });
  }
  console.error(error);
  return res.status(500).json({ success: false, message: 'Internal Server Error' });
};

const createProfile = async (req, res) => {
  try {
    const userId = req.user.userId;
    const profile = await eIdentityService.createProfile(userId, req.body);
    return res.status(201).json({ success: true, data: profile });
  } catch (error) {
    return handleServiceError(res, error);
  }
};

const getProfile = async (req, res) => {
  try {
    const userId = req.user.userId;
    const profile = await eIdentityService.getProfile(userId);
    return res.status(200).json({ success: true, data: profile });
  } catch (error) {
    return handleServiceError(res, error);
  }
};

const updateProfile = async (req, res) => {
  try {
    const userId = req.user.userId;
    const profile = await eIdentityService.updateProfile(userId, req.body);
    return res.status(200).json({ success: true, data: profile });
  } catch (error) {
    return handleServiceError(res, error);
  }
};

const getInternalProfile = async (req, res) => {
  try {
    const requesterUserId = req.user.userId;
    const targetUserId = req.params.userId;

    // Cross-user access rejected per specification
    if (requesterUserId !== targetUserId) {
      return res.status(403).json({ 
        success: false, 
        message: 'Forbidden: Forwarded JWT userId does not match requested userId.' 
      });
    }

    const profileDto = await eIdentityService.getInternalProfileDto(targetUserId);
    return res.status(200).json({ success: true, data: profileDto });
  } catch (error) {
    return handleServiceError(res, error);
  }
};

module.exports = {
  createProfile,
  getProfile,
  updateProfile,
  getInternalProfile,
};
