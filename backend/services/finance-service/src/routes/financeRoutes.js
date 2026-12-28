const express = require('express');
const mongoose = require('mongoose');
const FinanceBook = require('../models/FinanceBook');
const { createAssistant } = require('../../../../shared/geminiAssistant');
const { protect } = require('../middleware/authMiddleware');

class FinanceRoutes {
  constructor({
    expressLibrary = express,
    mongooseLibrary = mongoose,
    FinanceBookModel = FinanceBook,
    assistantFactory = createAssistant,
    protectMiddleware = protect,
  } = {}) {
    this.express = expressLibrary;
    this.mongoose = mongooseLibrary;
    this.FinanceBook = FinanceBookModel;
    this.createAssistant = assistantFactory;
    this.protect = protectMiddleware;
    this.billCategories = new Set(['Electricity', 'Gas', 'Water', 'Internet', 'Mobile', 'Education Fee', 'Other']);
    this.router = this.buildRouter();
  }

  validAmount(value) {
    return Number.isFinite(Number(value)) && Number(value) > 0 && Number(value) <= 1000000000;
  }

  validText(value, limit) {
    return typeof value === 'string' && value.trim().length > 0 && value.trim().length <= limit;
  }

  validDate(value) {
    return typeof value === 'string' && !Number.isNaN(Date.parse(value));
  }

  fail(res, message) {
    return res.status(400).json({ success: false, message });
  }

  respond(res, data) {
    return res.json({ success: true, data });
  }

  owner(req) {
    return req.user._id;
  }

  validId(id) {
    return this.mongoose.isValidObjectId(id);
  }

  monthKey(value) {
    return new Intl.DateTimeFormat('en-CA', {
      timeZone: 'Asia/Karachi', year: 'numeric', month: '2-digit',
    }).format(new Date(value));
  }

  async upsertBook(userId, update) {
    try {
      return await this.FinanceBook.updateOne({ userId }, update, { upsert: true });
    } catch (error) {
      if (error.code !== 11000) throw error;
      return this.FinanceBook.updateOne({ userId }, update);
    }
  }

  nextDue(bill) {
    const first = new Date(bill.dueDate);
    if (!bill.repeatMonthly || !bill.paidAt) return first;
    const paid = new Date(bill.paidAt);
    const next = new Date(first);
    const day = first.getUTCDate();
    do {
      next.setUTCDate(1);
      next.setUTCMonth(next.getUTCMonth() + 1);
      const last = new Date(Date.UTC(next.getUTCFullYear(), next.getUTCMonth() + 1, 0)).getUTCDate();
      next.setUTCDate(Math.min(day, last));
    } while (next <= paid);
    return next;
  }

  createAssistantHandler() {
    return this.createAssistant({
      authenticate: req => ({ id: this.owner(req) }),
      instruction: 'You are the PakistanOne Bills and Payments Assistant. Answer general questions and explain saved bills when asked. The records are user-entered reminders, not balances verified by a utility provider. Use only supplied records for providers, saved amounts, due dates and paid status. Do not claim to check live balances, verify payments, or make payments. Do not offer personalized investment or credit advice. Saved amounts are in PKR. If the list is truncated, say that totals may be incomplete.',
      retrieve: async (_question, _terms, account) => {
        const book = await this.FinanceBook.findOne({ userId: account.id })
          .select('bills.category bills.provider bills.amount bills.dueDate bills.repeatMonthly bills.paidAt -_id')
          .maxTimeMS(5000).lean();
        const bills = (book?.bills || []).map(bill => ({
          category: bill.category,
          provider: bill.provider,
          amount: bill.amount,
          dueDate: this.nextDue(bill).toISOString(),
          lastMarkedPaid: bill.paidAt || null,
          repeatMonthly: bill.repeatMonthly,
        })).sort((a, b) => a.dueDate.localeCompare(b.dueDate));
        return { currency: 'PKR', bills: bills.slice(0, 30), truncated: bills.length > 30 };
      },
    });
  }

  buildRouter() {
    const router = this.express.Router();
    router.use(this.protect);
    router.post('/assistant', this.createAssistantHandler());
    router.get('/', this.getFinanceBook.bind(this));
    router.post('/bills', this.addBill.bind(this));
    router.patch('/bills/:id', this.updateBill.bind(this));
    router.post('/bills/:id/paid', this.markBillPaid.bind(this));
    router.delete('/bills/:id', this.removeBill.bind(this));
    router.post('/entries', this.addEntry.bind(this));
    router.delete('/entries/:id', this.removeEntry.bind(this));
    router.put('/budgets/:category', this.setBudget.bind(this));
    router.delete('/budgets/:category', this.removeBudget.bind(this));
    router.post('/goals', this.addGoal.bind(this));
    router.post('/goals/:id/contribute', this.contributeToGoal.bind(this));
    router.delete('/goals/:id', this.removeGoal.bind(this));
    return router;
  }

  async getFinanceBook(req, res, next) {
    try {
      const book = await this.FinanceBook.findOne({ userId: this.owner(req) }).lean();
      const entries = book?.entries || [];
      const current = this.monthKey(new Date());
      const thisMonth = entries.filter(item => this.monthKey(item.happenedAt) === current);
      const income = thisMonth.filter(item => item.kind === 'income').reduce((sum, item) => sum + item.amount, 0);
      const expenses = thisMonth.filter(item => item.kind === 'expense').reduce((sum, item) => sum + item.amount, 0);
      const byCategory = Object.fromEntries((book?.budgets || []).map(item => [item.category, {
        limit: item.limit,
        spent: thisMonth.filter(entry => entry.kind === 'expense' && entry.category.toLowerCase() === item.category.toLowerCase())
          .reduce((sum, entry) => sum + entry.amount, 0),
      }]));
      return this.respond(res, {
        bills: (book?.bills || []).map(bill => ({ ...bill, nextDueDate: this.nextDue(bill) })),
        entries: entries.slice().sort((a, b) => new Date(b.happenedAt) - new Date(a.happenedAt)),
        budgets: book?.budgets || [],
        goals: book?.goals || [],
        summary: { income, expenses, balance: income - expenses, byCategory },
      });
    } catch (error) { return next(error); }
  }

  async addBill(req, res, next) {
    try {
      const { category = 'Other', provider, reference = '', amount, dueDate, repeatMonthly = true, reminder = true } = req.body;
      if (!this.billCategories.has(category) || !this.validText(provider, 80) || !this.validAmount(amount) ||
          !this.validDate(dueDate) || typeof reference !== 'string' || reference.length > 80 ||
          typeof repeatMonthly !== 'boolean' || typeof reminder !== 'boolean') {
        return this.fail(res, 'Enter a provider, amount, and due date.');
      }
      const bill = {
        category, provider: provider.trim(), reference: reference.trim(), amount: Number(amount),
        dueDate: new Date(dueDate), repeatMonthly, reminder,
      };
      await this.upsertBook(this.owner(req), { $push: { bills: bill } });
      return this.respond(res, bill);
    } catch (error) { return next(error); }
  }

  async updateBill(req, res, next) {
    try {
      const { category = 'Other', provider, reference = '', amount, dueDate, repeatMonthly = true, reminder = true } = req.body;
      if (!this.validId(req.params.id) || !this.billCategories.has(category) || !this.validText(provider, 80) ||
          !this.validAmount(amount) || !this.validDate(dueDate) || typeof reference !== 'string' ||
          reference.length > 80 || typeof repeatMonthly !== 'boolean' || typeof reminder !== 'boolean') {
        return this.fail(res, 'Enter valid bill details.');
      }
      const result = await this.FinanceBook.updateOne(
        { userId: this.owner(req), 'bills._id': req.params.id },
        { $set: {
          'bills.$.category': category,
          'bills.$.provider': provider.trim(),
          'bills.$.reference': reference.trim(),
          'bills.$.amount': Number(amount),
          'bills.$.dueDate': new Date(dueDate),
          'bills.$.repeatMonthly': repeatMonthly,
          'bills.$.reminder': reminder,
        } },
      );
      if (!result.matchedCount) return res.status(404).json({ success: false, message: 'Bill not found.' });
      return this.respond(res, { updated: true });
    } catch (error) { return next(error); }
  }

  async markBillPaid(req, res, next) {
    try {
      if (!this.validId(req.params.id) || !this.validAmount(req.body.amount)) return this.fail(res, 'Enter the paid amount.');
      const book = await this.FinanceBook.findOne(
        { userId: this.owner(req), 'bills._id': req.params.id },
        { 'bills.$': 1 },
      );
      if (!book) return res.status(404).json({ success: false, message: 'Bill not found.' });
      const bill = book.bills[0];
      const paidAt = new Date();
      if (bill.paidAt && this.monthKey(bill.paidAt) === this.monthKey(paidAt)) {
        return res.status(409).json({ success: false, message: 'This bill is already marked paid for this month.' });
      }
      const amount = Number(req.body.amount);
      const updated = await this.FinanceBook.updateOne(
        { userId: this.owner(req), bills: { $elemMatch: { _id: bill._id, paidAt: bill.paidAt || null } } },
        {
          $set: { 'bills.$.paidAt': paidAt, 'bills.$.lastPaidAmount': amount },
          $push: { entries: {
            kind: 'expense', category: bill.provider, amount,
            note: 'Bill payment recorded by user', happenedAt: paidAt, billId: String(bill._id),
          } },
        },
      );
      if (!updated.modifiedCount) return res.status(409).json({ success: false, message: 'Bill was updated. Refresh and try again.' });
      return this.respond(res, { paidAt, amount });
    } catch (error) { return next(error); }
  }

  async removeBill(req, res, next) {
    try {
      if (!this.validId(req.params.id)) return this.fail(res, 'Invalid bill.');
      const result = await this.FinanceBook.updateOne(
        { userId: this.owner(req), 'bills._id': req.params.id },
        { $pull: { bills: { _id: req.params.id } } },
      );
      if (!result.modifiedCount) return res.status(404).json({ success: false, message: 'Bill not found.' });
      return this.respond(res, { removed: true });
    } catch (error) { return next(error); }
  }

  async addEntry(req, res, next) {
    try {
      const { kind, category, amount, note = '', happenedAt } = req.body;
      if (!['income', 'expense'].includes(kind) || !this.validText(category, 60) || !this.validAmount(amount) ||
          typeof note !== 'string' || note.length > 160 || (happenedAt && !this.validDate(happenedAt))) {
        return this.fail(res, 'Enter a valid income or expense.');
      }
      const entry = {
        kind, category: category.trim(), amount: Number(amount), note: note.trim(),
        happenedAt: happenedAt ? new Date(happenedAt) : new Date(),
      };
      await this.upsertBook(this.owner(req), { $push: { entries: entry } });
      return this.respond(res, entry);
    } catch (error) { return next(error); }
  }

  async removeEntry(req, res, next) {
    try {
      if (!this.validId(req.params.id)) return this.fail(res, 'Invalid entry.');
      const result = await this.FinanceBook.updateOne(
        { userId: this.owner(req), entries: { $elemMatch: { _id: req.params.id, billId: { $exists: false } } } },
        { $pull: { entries: { _id: req.params.id } } },
      );
      if (!result.modifiedCount) return res.status(404).json({ success: false, message: 'Entry not found.' });
      return this.respond(res, { removed: true });
    } catch (error) { return next(error); }
  }

  async setBudget(req, res, next) {
    try {
      const category = decodeURIComponent(req.params.category).trim().toLowerCase();
      if (!this.validText(category, 60) || !this.validAmount(req.body.limit)) {
        return this.fail(res, 'Enter a category and budget limit.');
      }
      await this.upsertBook(this.owner(req), [{
        $set: {
          userId: this.owner(req),
          budgets: {
            $concatArrays: [
              { $filter: { input: { $ifNull: ['$budgets', []] }, as: 'item', cond: { $ne: ['$$item.category', category] } } },
              [{ _id: new this.mongoose.Types.ObjectId(), category, limit: Number(req.body.limit) }],
            ],
          },
        },
      }]);
      return this.respond(res, { category, limit: Number(req.body.limit) });
    } catch (error) { return next(error); }
  }

  async removeBudget(req, res, next) {
    try {
      const category = decodeURIComponent(req.params.category).trim().toLowerCase();
      if (!this.validText(category, 60)) return this.fail(res, 'Invalid budget category.');
      const result = await this.FinanceBook.updateOne(
        { userId: this.owner(req) },
        { $pull: { budgets: { category } } },
      );
      if (!result.modifiedCount) return res.status(404).json({ success: false, message: 'Budget not found.' });
      return this.respond(res, { removed: true });
    } catch (error) { return next(error); }
  }

  async addGoal(req, res, next) {
    try {
      const { name, target } = req.body;
      if (!this.validText(name, 80) || !this.validAmount(target)) {
        return this.fail(res, 'Enter a savings goal and target.');
      }
      const goal = { name: name.trim(), target: Number(target), saved: 0 };
      await this.upsertBook(this.owner(req), { $push: { goals: goal } });
      return this.respond(res, goal);
    } catch (error) { return next(error); }
  }

  async contributeToGoal(req, res, next) {
    try {
      if (!this.validId(req.params.id) || !this.validAmount(req.body.amount)) {
        return this.fail(res, 'Enter a contribution amount.');
      }
      const amount = Number(req.body.amount);
      const result = await this.FinanceBook.updateOne(
        { userId: this.owner(req), 'goals._id': req.params.id },
        {
          $inc: { 'goals.$.saved': amount },
          $push: { entries: {
            kind: 'expense', category: 'Savings', amount,
            note: 'Savings goal contribution', happenedAt: new Date(),
          } },
        },
      );
      if (!result.modifiedCount) return res.status(404).json({ success: false, message: 'Savings goal not found.' });
      return this.respond(res, { amount });
    } catch (error) { return next(error); }
  }

  async removeGoal(req, res, next) {
    try {
      if (!this.validId(req.params.id)) return this.fail(res, 'Invalid goal.');
      const result = await this.FinanceBook.updateOne(
        { userId: this.owner(req), 'goals._id': req.params.id },
        { $pull: { goals: { _id: req.params.id } } },
      );
      if (!result.modifiedCount) return res.status(404).json({ success: false, message: 'Goal not found.' });
      return this.respond(res, { removed: true });
    } catch (error) { return next(error); }
  }
}

const financeRoutes = new FinanceRoutes();

module.exports = financeRoutes.router;
module.exports.nextDue = financeRoutes.nextDue.bind(financeRoutes);
module.exports.FinanceRoutes = FinanceRoutes;
module.exports.financeRoutes = financeRoutes;
