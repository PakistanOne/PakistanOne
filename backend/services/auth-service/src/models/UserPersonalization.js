const mongoose = require('mongoose');

class UserPersonalizationModelDefinition {
  constructor(mongooseLibrary = mongoose) {
    this.mongoose = mongooseLibrary;
    this.modelName = 'UserPersonalization';
    this.shortcutSchema = this.createShortcutSchema();
    this.schema = this.createSchema();
  }

  createShortcutSchema() {
    return new this.mongoose.Schema({
      key: { type: String, required: true, trim: true, maxlength: 160 },
      module: { type: String, required: true, trim: true, maxlength: 80 },
      title: { type: String, required: true, trim: true, maxlength: 120 },
      subtitle: { type: String, default: '', trim: true, maxlength: 160 },
      kind: { type: String, required: true, trim: true, maxlength: 60 },
      targetId: { type: String, required: true, trim: true, maxlength: 180 },
      iconKey: { type: String, default: 'service', trim: true, maxlength: 40 },
      lastOpenedAt: { type: Date, default: Date.now },
      savedAt: { type: Date },
    }, { _id: false });
  }

  createSchema() {
    return new this.mongoose.Schema({
      userId: {
        type: this.mongoose.Schema.Types.ObjectId,
        ref: 'User',
        required: true,
        unique: true,
        index: true,
      },
      recentServices: { type: [this.shortcutSchema], default: [] },
      savedServices: { type: [this.shortcutSchema], default: [] },
    }, { timestamps: true });
  }

  createModel() {
    return this.mongoose.models[this.modelName] || this.mongoose.model(this.modelName, this.schema);
  }
}

const userPersonalizationModelDefinition = new UserPersonalizationModelDefinition();
const UserPersonalization = userPersonalizationModelDefinition.createModel();
UserPersonalization.ModelDefinition = UserPersonalizationModelDefinition;
UserPersonalization.modelDefinition = userPersonalizationModelDefinition;

module.exports = UserPersonalization;
