const eIdentityRepository = require('../repositories/eIdentityRepository');

class ProfileAlreadyExistsError extends Error {
  constructor(message) {
    super(message);
    this.name = 'ProfileAlreadyExistsError';
  }
}

class ProfileNotFoundError extends Error {
  constructor(message) {
    super(message);
    this.name = 'ProfileNotFoundError';
  }
}

class EIdentityService {
  eIdentityRepository = eIdentityRepository;

  async createProfile(userId, profileData) {
    const exists = await this.eIdentityRepository.existsForUserId(userId);
    if (exists) {
      throw new ProfileAlreadyExistsError('An identity profile already exists for this user.');
    }

    // Bind the userId explicitly to ensure it matches the authenticated user
    const newProfileData = { ...profileData, userId };
    return this.eIdentityRepository.create(newProfileData);
  }

  async getProfile(userId) {
    const profile = await this.eIdentityRepository.findByUserId(userId);
    if (!profile) {
      throw new ProfileNotFoundError('Identity profile not found.');
    }
    return profile;
  }

  async updateProfile(userId, updateData) {
    // Check if profile exists first
    const exists = await this.eIdentityRepository.existsForUserId(userId);
    if (!exists) {
      throw new ProfileNotFoundError('Identity profile not found.');
    }

    // Only allow updating specific fields that exist in the schema
    const allowedTopLevelKeys = ['personalInfo', 'nationalIdentity', 'contactInfo'];
    const sanitizedUpdateData = {};

    for (const key of allowedTopLevelKeys) {
      if (updateData[key] !== undefined) {
        sanitizedUpdateData[key] = updateData[key];
      }
    }

    return this.eIdentityRepository.updateByUserId(userId, sanitizedUpdateData);
  }

  async getInternalProfileDto(userId) {
    const profile = await this.getProfile(userId); // Re-uses getProfile which throws ProfileNotFoundError if missing

    return {
      fullName: profile.personalInfo?.fullName || null,
      cnic: profile.nationalIdentity?.cnic || null,
      dateOfBirth: profile.personalInfo?.dateOfBirth || null,
      phone: profile.contactInfo?.phone || null,
      address: profile.contactInfo?.address || null,
      city: profile.contactInfo?.city || null,
    };
  }
}

const instance = new EIdentityService();

module.exports = {
  ProfileAlreadyExistsError,
  ProfileNotFoundError,
  createProfile: instance.createProfile.bind(instance),
  getProfile: instance.getProfile.bind(instance),
  updateProfile: instance.updateProfile.bind(instance),
  getInternalProfileDto: instance.getInternalProfileDto.bind(instance),
};
