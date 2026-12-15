const JamaatTiming = require('../models/JamaatTiming');

class JamaatTimingRepository {
  constructor(model = JamaatTiming) {
    this.model = model;
  }

  aggregate(...args) {
    return this.model.aggregate(...args);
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

module.exports = JamaatTimingRepository;
