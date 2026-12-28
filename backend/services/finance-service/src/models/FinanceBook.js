const mongoose = require('mongoose');

class FinanceBookModelDefinition {
  constructor(mongooseLibrary = mongoose) {
    this.mongoose = mongooseLibrary;
    this.modelName = 'FinanceBook';
    this.moneyDefinition = this.createMoneyDefinition();
    this.billSchema = this.createBillSchema();
    this.entrySchema = this.createEntrySchema();
    this.budgetSchema = this.createBudgetSchema();
    this.goalSchema = this.createGoalSchema();
    this.schema = this.createSchema();
  }

  createMoneyDefinition() {
    return { type: Number, required: true, min: 0, max: 1000000000 };
  }

  createBillSchema() {
    return new this.mongoose.Schema({
      category: { type: String, trim: true, maxlength: 40, default: 'Other' },
      provider: { type: String, required: true, trim: true, maxlength: 80 },
      reference: { type: String, trim: true, maxlength: 80, default: '' },
      amount: this.moneyDefinition,
      dueDate: { type: Date, required: true },
      repeatMonthly: { type: Boolean, default: true },
      reminder: { type: Boolean, default: true },
      paidAt: Date,
      lastPaidAmount: Number,
    }, { timestamps: true });
  }

  createEntrySchema() {
    return new this.mongoose.Schema({
      kind: { type: String, enum: ['income', 'expense'], required: true },
      category: { type: String, required: true, trim: true, maxlength: 60 },
      amount: this.moneyDefinition,
      note: { type: String, trim: true, maxlength: 160, default: '' },
      happenedAt: { type: Date, default: Date.now },
      billId: String,
    }, { timestamps: true });
  }

  createBudgetSchema() {
    return new this.mongoose.Schema({
      category: { type: String, required: true, trim: true, maxlength: 60 },
      limit: this.moneyDefinition,
    }, { timestamps: true });
  }

  createGoalSchema() {
    return new this.mongoose.Schema({
      name: { type: String, required: true, trim: true, maxlength: 80 },
      target: this.moneyDefinition,
      saved: { type: Number, default: 0, min: 0 },
    }, { timestamps: true });
  }

  createSchema() {
    return new this.mongoose.Schema({
      userId: { type: this.mongoose.Schema.Types.ObjectId, ref: 'User', unique: true, required: true },
      bills: { type: [this.billSchema], default: [] },
      entries: { type: [this.entrySchema], default: [] },
      budgets: { type: [this.budgetSchema], default: [] },
      goals: { type: [this.goalSchema], default: [] },
    }, { timestamps: true });
  }

  createModel() {
    return this.mongoose.models[this.modelName] || this.mongoose.model(this.modelName, this.schema);
  }
}

const financeBookModelDefinition = new FinanceBookModelDefinition();
const FinanceBook = financeBookModelDefinition.createModel();
FinanceBook.ModelDefinition = FinanceBookModelDefinition;
FinanceBook.modelDefinition = financeBookModelDefinition;

module.exports = FinanceBook;
