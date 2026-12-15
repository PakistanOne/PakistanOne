const { Schema, model } = require('mongoose');

class BloodRequestModel {
  groups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
  components = ['Unknown', 'Whole blood', 'Red cells', 'Platelets', 'Plasma'];
  profile = new Schema({
    _id: String, group: String, city: String, cityKey: String,
    available: Boolean, donorAlerts: Boolean, shareAlerts: Boolean,
  }, { timestamps: true });
  offer = new Schema({
    owner: String, contact: String, offeredAt: Date, contacted: Boolean,
  }, { _id: false });
  request = new Schema({
    owner: { type: String, required: true }, clientId: { type: String, required: true },
    group: { type: String, enum: this.groups }, component: { type: String, enum: this.components },
    units: Number, hospital: String, city: String, cityKey: String,
    deadline: Date, contact: String, note: String,
    status: { type: String, enum: ['open', 'fulfilled', 'cancelled', 'expired'], default: 'open' },
    closedAt: Date, offers: [this.offer],
    donorAfter: Date, donorAttempts: { type: Number, default: 0 },
    widerAfter: Date, widerAttempts: { type: Number, default: 0 },
    shareAfter: Date, shareAttempts: { type: Number, default: 0 }, shareRequestedAt: Date,
  }, { timestamps: true });

  configureIndexes() {
    this.request.index({ owner: 1, clientId: 1 }, { unique: true });
    this.request.index({ status: 1, deadline: 1 });
    this.request.index({ owner: 1, createdAt: -1 });
    this.request.index({ 'offers.owner': 1, createdAt: -1 });
  }

  register() {
    this.configureIndexes();
    return { Profile: model('BloodDonorProfile', this.profile), BloodRequest: model('BloodRequest', this.request), groups: this.groups, components: this.components };
  }
}

const instance = new BloodRequestModel();

module.exports = instance.register();
