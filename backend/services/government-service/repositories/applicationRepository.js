const GovernmentApplication = require('../models/GovernmentApplication');

class ApplicationRepository {
  constructor(model = GovernmentApplication) {
    this.model = model;
  }

  create(data) { return this.model.create(data); }

  findByTrackingId(trackingId) { return this.model.findOne({ trackingId }); }

  findByUserId(userId) { return this.model.find({ userId }); }

  updateStatus(trackingId, status, timestamp) {
    return this.model.findOneAndUpdate(
      { trackingId },
      { $set: { status }, $push: { statusHistory: { status, timestamp } } },
      { returnDocument: 'after' },
    );
  }
}

const repository = new ApplicationRepository();
module.exports = {
  ApplicationRepository,
  repository,
  create: repository.create.bind(repository),
  findByTrackingId: repository.findByTrackingId.bind(repository),
  findByUserId: repository.findByUserId.bind(repository),
  updateStatus: repository.updateStatus.bind(repository),
};
