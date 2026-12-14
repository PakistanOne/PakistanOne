const mongoose = require('mongoose');

class ServiceRequestModelDefinition {
  constructor(mongooseLibrary = mongoose) {
    this.mongoose = mongooseLibrary;
    this.modelName = 'ServiceRequest';
    this.schema = this.createSchema();
  }

  createSchema() {
    return new this.mongoose.Schema({
      userId: {
        type: this.mongoose.Schema.Types.ObjectId,
        ref: 'User',
        required: true,
        index: true,
      },
      title: { type: String, required: true, trim: true, maxlength: 120 },
      category: { type: String, required: true, trim: true, maxlength: 60 },
      description: { type: String, required: true, trim: true, maxlength: 1500 },
      audience: { type: String, default: 'Everyone', trim: true, maxlength: 80 },
      features: { type: [String], default: [] },
      priority: {
        type: String,
        enum: ['Nice to have', 'Important', 'Urgent'],
        default: 'Important',
      },
      location: { type: String, default: '', trim: true, maxlength: 120 },
      notes: { type: String, default: '', trim: true, maxlength: 1000 },
      mayContact: { type: Boolean, default: false },
      status: {
        type: String,
        enum: ['new', 'reviewing', 'planned', 'declined'],
        default: 'new',
      },
    }, { timestamps: true });
  }

  createModel() {
    return this.mongoose.models[this.modelName] || this.mongoose.model(this.modelName, this.schema);
  }
}

const serviceRequestModelDefinition = new ServiceRequestModelDefinition();
const ServiceRequest = serviceRequestModelDefinition.createModel();
ServiceRequest.ModelDefinition = ServiceRequestModelDefinition;
ServiceRequest.modelDefinition = serviceRequestModelDefinition;

module.exports = ServiceRequest;
