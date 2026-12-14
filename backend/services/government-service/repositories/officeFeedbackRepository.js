const Feedback = require('../models/OfficeFeedback');
const mongoose = require('mongoose');

class OfficeFeedbackRepository {
  constructor(model = Feedback, mongooseLibrary = mongoose) {
    this.model = model;
    this.mongoose = mongooseLibrary;
  }

  save(key, data) {
    return this.model.findOneAndUpdate(key, { $set: data },
      { upsert: true, new: true, runValidators: true });
  }

  counts(officeId, serviceId) {
    return this.model.aggregate([
      { $match: { officeId: new this.mongoose.Types.ObjectId(officeId), serviceId, visited: true } },
      { $group: { _id: null, reports: { $sum: 1 },
        available: { $sum: { $cond: [{ $eq: ['$serviceAvailable', 'yes'] }, 1, 0] } },
        unavailable: { $sum: { $cond: [{ $eq: ['$serviceAvailable', 'no'] }, 1, 0] } },
        unsure: { $sum: { $cond: [{ $eq: ['$serviceAvailable', 'unsure'] }, 1, 0] } },
        locationCorrect: { $sum: { $cond: [{ $eq: ['$locationCorrect', 'yes'] }, 1, 0] } },
        locationIncorrect: { $sum: { $cond: [{ $eq: ['$locationCorrect', 'no'] }, 1, 0] } },
      } }, { $project: { _id: 0 } },
    ]);
  }
}

const repository = new OfficeFeedbackRepository();
module.exports = {
  OfficeFeedbackRepository,
  repository,
  save: repository.save.bind(repository),
  counts: repository.counts.bind(repository),
};
