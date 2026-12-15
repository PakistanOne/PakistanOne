const SilentModeSubscription = require('../models/SilentModeSubscription');

class SilentModeSubscriptionRepository {
  constructor(model = SilentModeSubscription) {
    this.model = model;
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

module.exports = SilentModeSubscriptionRepository;
