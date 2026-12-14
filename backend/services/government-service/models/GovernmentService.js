const mongoose = require('mongoose');

class GovernmentServiceModelDefinition {
  constructor(mongooseLibrary = mongoose) {
    this.mongoose = mongooseLibrary;
    this.modelName = 'GovernmentService';
    this.schema = this.createSchema();
  }

  createSchema() {
    return new this.mongoose.Schema(
      {
        serviceId: { type: String, required: true, unique: true },
        title: String,
        department: String,
        category: String,
        serviceType: { type: String, enum: ['transactional', 'informational'] },
        shortDescription: String,
        description: String,
        eligibility: [String],
        requiredDocuments: [String],
        fees: [{ tier: String, amount: Number, currency: String }],
        processingTime: { min: Number, max: Number, unit: String },
        workflow: [String],
        officialLink: String,
        tags: [String],
        dataSource: { type: String, enum: ['seed', 'crawler'], default: 'seed' },
      },
      { timestamps: true },
    );
  }

  createModel() { return this.mongoose.model(this.modelName, this.schema); }
}

const governmentServiceDefinition = new GovernmentServiceModelDefinition();
const GovernmentService = governmentServiceDefinition.createModel();
GovernmentService.ModelDefinition = GovernmentServiceModelDefinition;
GovernmentService.modelDefinition = governmentServiceDefinition;
module.exports = GovernmentService;
