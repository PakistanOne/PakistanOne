const mongoose = require('mongoose');

class OtpModelDefinition {
  constructor(mongooseLibrary = mongoose) {
    this.mongoose = mongooseLibrary;
    this.modelName = 'Otp';
    this.schema = this.createSchema();
  }

  createSchema() {
    const schema = new this.mongoose.Schema({
      userId: {
        type: this.mongoose.Schema.Types.ObjectId,
        ref: 'User',
        required: true,
      },
      otpCode: { type: String, required: true },
      expiresAt: { type: Date, required: true },
    }, { timestamps: true });
    schema.index({ expiresAt: 1 }, { expireAfterSeconds: 0 });
    return schema;
  }

  createModel() {
    return this.mongoose.models[this.modelName] || this.mongoose.model(this.modelName, this.schema);
  }
}

const otpModelDefinition = new OtpModelDefinition();
const Otp = otpModelDefinition.createModel();
Otp.ModelDefinition = OtpModelDefinition;
Otp.modelDefinition = otpModelDefinition;

module.exports = Otp;
