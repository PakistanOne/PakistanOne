const Mosque = require('../models/Mosque');

class MosqueRepository {
  constructor(model = Mosque) {
    this.model = model;
  }

  create(...args) {
    return this.model.create(...args);
  }

  exists(...args) {
    return this.model.exists(...args);
  }

  find(...args) {
    return this.model.find(...args);
  }

  findOne(...args) {
    return this.model.findOne(...args);
  }
}

module.exports = MosqueRepository;
