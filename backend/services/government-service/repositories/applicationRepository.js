const GovernmentApplication = require('../models/GovernmentApplication');

const create = (data) => GovernmentApplication.create(data);

const findByTrackingId = (trackingId) =>
  GovernmentApplication.findOne({ trackingId });

const findByUserId = (userId) => GovernmentApplication.find({ userId });

const updateStatus = (trackingId, status, timestamp) =>
  GovernmentApplication.findOneAndUpdate(
    { trackingId },
    {
      $set: { status },
      $push: { statusHistory: { status, timestamp } },
    },
    { returnDocument: 'after' }
  );

module.exports = { create, findByTrackingId, findByUserId, updateStatus };
