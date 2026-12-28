const { Schema, model } = require('mongoose');
const groups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
const components = ['Unknown', 'Whole blood', 'Red cells', 'Platelets', 'Plasma'];
const profile = new Schema({
  _id: String, group: String, city: String, cityKey: String,
  available: Boolean, donorAlerts: Boolean, shareAlerts: Boolean,
}, { timestamps: true });
const offer = new Schema({
  owner: String, contact: String, offeredAt: Date, contacted: Boolean,
}, { _id: false });
const request = new Schema({
  owner: { type: String, required: true }, clientId: { type: String, required: true },
  group: { type: String, enum: groups }, component: { type: String, enum: components },
  units: Number, hospital: String, city: String, cityKey: String,
  deadline: Date, contact: String, note: String,
  status: { type: String, enum: ['open', 'fulfilled', 'cancelled', 'expired'], default: 'open' },
  closedAt: Date, offers: [offer],
  adminRemovedAt: Date, adminRemovedBy: String,
  donorAfter: Date, donorAttempts: { type: Number, default: 0 },
  widerAfter: Date, widerAttempts: { type: Number, default: 0 },
  shareAfter: Date, shareAttempts: { type: Number, default: 0 }, shareRequestedAt: Date,
}, { timestamps: true });
request.index({ owner: 1, clientId: 1 }, { unique: true });
request.index({ status: 1, deadline: 1 });
request.index({ owner: 1, createdAt: -1 });
request.index({ 'offers.owner': 1, createdAt: -1 });
module.exports = { Profile: model('BloodDonorProfile', profile), BloodRequest: model('BloodRequest', request), groups, components };
