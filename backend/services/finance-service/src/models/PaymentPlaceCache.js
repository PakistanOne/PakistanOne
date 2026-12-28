const mongoose = require('mongoose');

class PaymentPlaceCacheModelDefinition {
  constructor(mongooseLibrary = mongoose) {
    this.mongoose = mongooseLibrary;
    this.modelName = 'PaymentPlaceCache';
    this.schema = this.createSchema();
  }

  createSchema() {
    const schema = new this.mongoose.Schema({
      area: { type: String, required: true, unique: true },
      places: { type: [this.mongoose.Schema.Types.Mixed], default: [] },
      fetchedAt: { type: Date, required: true },
    });
    schema.index({ fetchedAt: 1 }, { expireAfterSeconds: 86400 });
    return schema;
  }

  createModel() {
    return this.mongoose.models[this.modelName] || this.mongoose.model(this.modelName, this.schema);
  }
}

const paymentPlaceCacheModelDefinition = new PaymentPlaceCacheModelDefinition();
const PaymentPlaceCache = paymentPlaceCacheModelDefinition.createModel();
PaymentPlaceCache.ModelDefinition = PaymentPlaceCacheModelDefinition;
PaymentPlaceCache.modelDefinition = paymentPlaceCacheModelDefinition;

module.exports = PaymentPlaceCache;
