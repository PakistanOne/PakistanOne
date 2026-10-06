const Feedback = require('../models/OfficeFeedback');
const mongoose = require('mongoose');
const save = (key, data) => Feedback.findOneAndUpdate(key, { $set: data },
  { upsert: true, new: true, runValidators: true });
const counts = (officeId, serviceId) => Feedback.aggregate([
  { $match: { officeId: new mongoose.Types.ObjectId(officeId), serviceId, visited: true } },
  { $group: { _id: null, reports: { $sum: 1 },
    available: { $sum: { $cond: [{ $eq: ['$serviceAvailable', 'yes'] }, 1, 0] } },
    unavailable: { $sum: { $cond: [{ $eq: ['$serviceAvailable', 'no'] }, 1, 0] } },
    unsure: { $sum: { $cond: [{ $eq: ['$serviceAvailable', 'unsure'] }, 1, 0] } },
    locationCorrect: { $sum: { $cond: [{ $eq: ['$locationCorrect', 'yes'] }, 1, 0] } },
    locationIncorrect: { $sum: { $cond: [{ $eq: ['$locationCorrect', 'no'] }, 1, 0] } },
  } }, { $project: { _id: 0 } },
]);
module.exports = { save, counts };
