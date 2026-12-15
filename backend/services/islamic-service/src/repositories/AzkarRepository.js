const Azkar = require('../models/Azkar');

class AzkarRepository {
  constructor(model = Azkar) {
    this.model = model;
  }

  countDocuments(...args) {
    return this.model.countDocuments(...args);
  }

  distinct(...args) {
    return this.model.distinct(...args);
  }

  find(...args) {
    return this.model.find(...args);
  }

  findOne(...args) {
    return this.model.findOne(...args);
  }

  findOneAndUpdate(...args) {
    return this.model.findOneAndUpdate(...args);
  }
}

module.exports = AzkarRepository;
