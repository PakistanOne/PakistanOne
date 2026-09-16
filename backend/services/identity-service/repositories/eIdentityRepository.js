const EIdentityProfile = require('../models/EIdentityProfile');

const create = async (profileData) => {
  const profile = new EIdentityProfile(profileData);
  return profile.save();
};

const findByUserId = async (userId) => {
  return EIdentityProfile.findOne({ userId });
};

const updateByUserId = async (userId, updateData) => {
  return EIdentityProfile.findOneAndUpdate(
    { userId },
    { $set: updateData },
    { returnDocument: 'after', runValidators: true }
  );
};

const existsForUserId = async (userId) => {
  const count = await EIdentityProfile.countDocuments({ userId });
  return count > 0;
};

module.exports = {
  create,
  findByUserId,
  updateByUserId,
  existsForUserId,
};
