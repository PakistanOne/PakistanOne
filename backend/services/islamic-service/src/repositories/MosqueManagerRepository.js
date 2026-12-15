const MosqueManager = require('../models/MosqueManager');

class MosqueManagerRepository {
  constructor(model = MosqueManager) {
    this.model = model;
  }

  create(...args) {
    return this.model.create(...args);
  }

  find(...args) {
    return this.model.find(...args);
  }

  findByIdAndUpdate(...args) {
    return this.model.findByIdAndUpdate(...args);
  }

  findOne(...args) {
    return this.model.findOne(...args);
  }

  findOneAndUpdate(...args) {
    return this.model.findOneAndUpdate(...args);
  }
}

module.exports = MosqueManagerRepository;
