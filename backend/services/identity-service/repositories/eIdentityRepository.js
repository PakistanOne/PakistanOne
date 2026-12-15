const EIdentityProfile = require('../models/EIdentityProfile');

class EIdentityRepository {
  EIdentityProfile = EIdentityProfile;

  async create(profileData) {
    const profile = new this.EIdentityProfile(profileData);
    return profile.save();
  }

  async findByUserId(userId) {
    return this.EIdentityProfile.findOne({ userId });
  }

  async updateByUserId(userId, updateData) {
    return this.EIdentityProfile.findOneAndUpdate(
      { userId },
      { $set: updateData },
      { returnDocument: 'after', runValidators: true }
    );
  }

  async existsForUserId(userId) {
    const count = await this.EIdentityProfile.countDocuments({ userId });
    return count > 0;
  }

  async upsertByUserId(userId, updateData) {
    return this.EIdentityProfile.findOneAndUpdate(
    { userId },
    { $set: updateData, $setOnInsert: { userId } },
    { upsert: true, returnDocument: 'after', runValidators: true }
  );
  }
}

const instance = new EIdentityRepository();

module.exports = {
  create: instance.create.bind(instance),
  findByUserId: instance.findByUserId.bind(instance),
  updateByUserId: instance.updateByUserId.bind(instance),
  existsForUserId: instance.existsForUserId.bind(instance),
  upsertByUserId: instance.upsertByUserId.bind(instance),
};
