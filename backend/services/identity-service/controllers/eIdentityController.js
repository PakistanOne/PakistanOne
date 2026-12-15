const eIdentityService = require('../services/eIdentityService');
const { ProfileAlreadyExistsError, ProfileNotFoundError } = require('../services/eIdentityService');

class EIdentityController {
  eIdentityService = eIdentityService;
  ProfileAlreadyExistsError = ProfileAlreadyExistsError;
  ProfileNotFoundError = ProfileNotFoundError;

  handleServiceError(res, error) {
    if (error instanceof this.ProfileAlreadyExistsError) {
      return res.status(409).json({ success: false, message: error.message });
    }
    if (error instanceof this.ProfileNotFoundError) {
      return res.status(404).json({ success: false, message: error.message });
    }
    console.error(error);
    return res.status(500).json({ success: false, message: 'Internal Server Error' });
  }

  async createProfile(req, res) {
    try {
      const userId = req.user.userId;
      const profile = await this.eIdentityService.createProfile(userId, req.body);
      return res.status(201).json({ success: true, data: profile });
    } catch (error) {
      return this.handleServiceError(res, error);
    }
  }

  async getProfile(req, res) {
    try {
      const userId = req.user.userId;
      const profile = await this.eIdentityService.getProfile(userId);
      return res.status(200).json({ success: true, data: profile });
    } catch (error) {
      return this.handleServiceError(res, error);
    }
  }

  async updateProfile(req, res) {
    try {
      const userId = req.user.userId;
      const profile = await this.eIdentityService.updateProfile(userId, req.body);
      return res.status(200).json({ success: true, data: profile });
    } catch (error) {
      return this.handleServiceError(res, error);
    }
  }

  async getInternalProfile(req, res) {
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

      const profileDto = await this.eIdentityService.getInternalProfileDto(targetUserId);
      return res.status(200).json({ success: true, data: profileDto });
    } catch (error) {
      return this.handleServiceError(res, error);
    }
  }
}

const instance = new EIdentityController();

module.exports = {
  createProfile: instance.createProfile.bind(instance),
  getProfile: instance.getProfile.bind(instance),
  updateProfile: instance.updateProfile.bind(instance),
  getInternalProfile: instance.getInternalProfile.bind(instance),
};
