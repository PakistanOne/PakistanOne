const ManagerRating = require('../models/ManagerRating');

class ManagerRatingRepository {
  constructor(model = ManagerRating) {
    this.model = model;
  }

  aggregate(...args) {
    return this.model.aggregate(...args);
  }

  create(...args) {
    return this.model.create(...args);
  }

  findOne(...args) {
    return this.model.findOne(...args);
  }
}

module.exports = ManagerRatingRepository;
