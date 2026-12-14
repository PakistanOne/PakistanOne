const mongoose = require('mongoose');

class UserModelDefinition {
  constructor(mongooseLibrary = mongoose) {
    this.mongoose = mongooseLibrary;
    this.modelName = 'User';
    this.schema = this.createSchema();
  }

  createSchema() {
    return new this.mongoose.Schema({
      fullName: {
        type: String,
        required: [true, 'Full name is required'],
        trim: true,
      },
      email: {
        type: String,
        required: [true, 'Email address is required'],
        unique: true,
        lowercase: true,
        trim: true,
      },
      password: {
        type: String,
        required: function passwordRequired() { return !this.googleId; },
        minlength: [6, 'Password must be at least 6 characters long'],
      },
      googleId: { type: String, unique: true, sparse: true },
      role: {
        type: String,
        enum: ['student', 'admin'],
        default: 'student',
      },
      isVerified: { type: Boolean, default: false },
      failedLoginAttempts: { type: Number, default: 0 },
      lockUntil: { type: Date, default: null },
      lastLogin: { type: Date },
    }, { timestamps: true });
  }

  createModel() {
    return this.mongoose.models[this.modelName] || this.mongoose.model(this.modelName, this.schema);
  }
}

const userModelDefinition = new UserModelDefinition();
const User = userModelDefinition.createModel();
User.ModelDefinition = UserModelDefinition;
User.modelDefinition = userModelDefinition;

module.exports = User;
