const mongoose = require('mongoose');

class GovernmentServiceSnapshotModelDefinition {
  constructor(mongooseLibrary = mongoose) {
    this.mongoose = mongooseLibrary;
    this.modelName = 'GovernmentServiceSnapshot';
    this.schema = this.createSchema();
  }

  createSchema() {
    const schema = new this.mongoose.Schema({
      serviceId: { type: String, required: true, index: true },
      sourceKey: { type: String, required: true },
      sourceName: { type: String, required: true },
      priority: { type: Number, default: 100 },
      payload: { type: this.mongoose.Schema.Types.Mixed, default: {} },
      fieldMeta: { type: this.mongoose.Schema.Types.Mixed, default: {} },
      lastSuccessAt: { type: Date, required: true },
    }, { timestamps: true });
    schema.index({ serviceId: 1, sourceKey: 1 }, { unique: true });
    return schema;
  }

  createModel() { return this.mongoose.model(this.modelName, this.schema); }
}

const snapshotDefinition = new GovernmentServiceSnapshotModelDefinition();
const GovernmentServiceSnapshot = snapshotDefinition.createModel();
GovernmentServiceSnapshot.ModelDefinition = GovernmentServiceSnapshotModelDefinition;
GovernmentServiceSnapshot.modelDefinition = snapshotDefinition;
module.exports = GovernmentServiceSnapshot;
