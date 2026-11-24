const mongoose = require('mongoose');

const money = { type: Number, required: true, min: 0, max: 1000000000 };
const bill = new mongoose.Schema({
  category: { type: String, trim: true, maxlength: 40, default: 'Other' },
  provider: { type: String, required: true, trim: true, maxlength: 80 },
  reference: { type: String, trim: true, maxlength: 80, default: '' },
  amount: money,
  dueDate: { type: Date, required: true },
  repeatMonthly: { type: Boolean, default: true },
  reminder: { type: Boolean, default: true },
  paidAt: Date,
  lastPaidAmount: Number,
}, { timestamps: true });
const entry = new mongoose.Schema({
  kind: { type: String, enum: ['income', 'expense'], required: true },
  category: { type: String, required: true, trim: true, maxlength: 60 },
  amount: money,
  note: { type: String, trim: true, maxlength: 160, default: '' },
  happenedAt: { type: Date, default: Date.now },
  billId: String,
}, { timestamps: true });
const budget = new mongoose.Schema({
  category: { type: String, required: true, trim: true, maxlength: 60 },
  limit: money,
}, { timestamps: true });
const goal = new mongoose.Schema({
  name: { type: String, required: true, trim: true, maxlength: 80 },
  target: money,
  saved: { type: Number, default: 0, min: 0 },
}, { timestamps: true });
const financeBook = new mongoose.Schema({
  userId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', unique: true, required: true },
  bills: { type: [bill], default: [] },
  entries: { type: [entry], default: [] },
  budgets: { type: [budget], default: [] },
  goals: { type: [goal], default: [] },
}, { timestamps: true });
module.exports = mongoose.model('FinanceBook', financeBook);

