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

const createProfile = async (userId, profileData) => {
  const exists = await eIdentityRepository.existsForUserId(userId);
  if (exists) {
    throw new ProfileAlreadyExistsError('An identity profile already exists for this user.');
  }

  // Bind the userId explicitly to ensure it matches the authenticated user
  const newProfileData = { ...profileData, userId };
  return eIdentityRepository.create(newProfileData);
};

const getProfile = async (userId) => {
  const profile = await eIdentityRepository.findByUserId(userId);
  if (!profile) {
    throw new ProfileNotFoundError('Identity profile not found.');
  }
  return profile;
};

const updateProfile = async (userId, updateData) => {
  // Check if profile exists first
  const exists = await eIdentityRepository.existsForUserId(userId);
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

  return eIdentityRepository.updateByUserId(userId, sanitizedUpdateData);
};

const getInternalProfileDto = async (userId) => {
  const profile = await getProfile(userId); // Re-uses getProfile which throws ProfileNotFoundError if missing
  
  return {
    fullName: profile.personalInfo?.fullName || null,
    cnic: profile.nationalIdentity?.cnic || null,
    dateOfBirth: profile.personalInfo?.dateOfBirth || null,
    phone: profile.contactInfo?.phone || null,
    address: profile.contactInfo?.address || null,
    city: profile.contactInfo?.city || null,
  };
};

module.exports = {
  ProfileAlreadyExistsError,
  ProfileNotFoundError,
  createProfile,
  getProfile,
  updateProfile,
  getInternalProfileDto,
};
