const ProphetName = require('../models/ProphetName');

class ProphetNameRepository {
  constructor(model = ProphetName) {
    this.model = model;
  }

  countDocuments(...args) {
    return this.model.countDocuments(...args);
  }

  find(...args) {
    return this.model.find(...args);
  }

  findOne(...args) {
    return this.model.findOne(...args);
  }

  updateOne(...args) {
    return this.model.updateOne(...args);
  }
}

module.exports = ProphetNameRepository;
