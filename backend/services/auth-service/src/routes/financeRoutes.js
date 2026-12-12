const express = require('express');
const mongoose = require('mongoose');
const FinanceBook = require('../models/FinanceBook');
const { createAssistant } = require('../../../../shared/geminiAssistant');
const { protect } = require('../middleware/authMiddleware');
const router = express.Router();
router.use(protect);

const validAmount = value => Number.isFinite(Number(value)) && Number(value) > 0 && Number(value) <= 1000000000;
const validText = (value, limit) => typeof value === 'string' && value.trim().length > 0 && value.trim().length <= limit;
const validDate = value => typeof value === 'string' && !Number.isNaN(Date.parse(value));
const fail = (res, message) => res.status(400).json({ success: false, message });
const respond = (res, data) => res.json({ success: true, data });
const owner = req => req.user._id;
const validId = id => mongoose.isValidObjectId(id);
const billCategories = new Set(['Electricity', 'Gas', 'Water', 'Internet', 'Mobile', 'Education Fee', 'Other']);
const monthKey = value => new Intl.DateTimeFormat('en-CA', {
  timeZone: 'Asia/Karachi', year: 'numeric', month: '2-digit',
}).format(new Date(value));
const upsertBook = async (userId, update) => {
  try {
    return await FinanceBook.updateOne({ userId }, update, { upsert: true });
  } catch (error) {
    if (error.code !== 11000) throw error;
    return FinanceBook.updateOne({ userId }, update);
  }
};

function nextDue(bill) {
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

router.post('/assistant', createAssistant({
  authenticate: req => ({ id: owner(req) }),
  instruction: 'You are the PakistanOne Bills and Payments Assistant. Answer general questions and explain saved bills when asked. The records are user-entered reminders, not balances verified by a utility provider. Use only supplied records for providers, saved amounts, due dates and paid status. Do not claim to check live balances, verify payments, or make payments. Do not offer personalized investment or credit advice. Saved amounts are in PKR. If the list is truncated, say that totals may be incomplete.',
  async retrieve(_question, _terms, account) {
    const book = await FinanceBook.findOne({ userId: account.id })
      .select('bills.category bills.provider bills.amount bills.dueDate bills.repeatMonthly bills.paidAt -_id')
      .maxTimeMS(5000).lean();
    const bills = (book?.bills || []).map(bill => ({
      category: bill.category,
      provider: bill.provider,
      amount: bill.amount,
      dueDate: nextDue(bill).toISOString(),
      lastMarkedPaid: bill.paidAt || null,
      repeatMonthly: bill.repeatMonthly,
    })).sort((a, b) => a.dueDate.localeCompare(b.dueDate));
    return { currency: 'PKR', bills: bills.slice(0, 30), truncated: bills.length > 30 };
  },
}));

router.get('/', async (req, res, next) => {
  try {
    const book = await FinanceBook.findOne({ userId: owner(req) }).lean();
    const entries = book?.entries || [];
    const current = monthKey(new Date());
    const thisMonth = entries.filter(item => monthKey(item.happenedAt) === current);
    const income = thisMonth.filter(item => item.kind === 'income').reduce((sum, item) => sum + item.amount, 0);
    const expenses = thisMonth.filter(item => item.kind === 'expense').reduce((sum, item) => sum + item.amount, 0);
    const byCategory = Object.fromEntries((book?.budgets || []).map(item => [item.category, {
      limit: item.limit,
      spent: thisMonth.filter(entry => entry.kind === 'expense' && entry.category.toLowerCase() === item.category.toLowerCase())
        .reduce((sum, entry) => sum + entry.amount, 0),
    }]));
    respond(res, {
      bills: (book?.bills || []).map(bill => ({ ...bill, nextDueDate: nextDue(bill) })),
      entries: entries.slice().sort((a, b) => new Date(b.happenedAt) - new Date(a.happenedAt)),
      budgets: book?.budgets || [], goals: book?.goals || [],
      summary: { income, expenses, balance: income - expenses, byCategory },
    });
  } catch (error) { next(error); }
});

router.post('/bills', async (req, res, next) => {
  try {
    const { category = 'Other', provider, reference = '', amount, dueDate, repeatMonthly = true, reminder = true } = req.body;
    if (!billCategories.has(category) || !validText(provider, 80) || !validAmount(amount) || !validDate(dueDate) ||
        typeof reference !== 'string' || reference.length > 80 ||
        typeof repeatMonthly !== 'boolean' || typeof reminder !== 'boolean') return fail(res, 'Enter a provider, amount, and due date.');
    const bill = { category, provider: provider.trim(), reference: reference.trim(), amount: Number(amount), dueDate: new Date(dueDate), repeatMonthly, reminder };
    await upsertBook(owner(req), { $push: { bills: bill } });
    respond(res, bill);
  } catch (error) { next(error); }
});

router.patch('/bills/:id', async (req, res, next) => {
  try {
    const { category = 'Other', provider, reference = '', amount, dueDate, repeatMonthly = true, reminder = true } = req.body;
    if (!validId(req.params.id) || !billCategories.has(category) || !validText(provider, 80) || !validAmount(amount) ||
        !validDate(dueDate) || typeof reference !== 'string' || reference.length > 80 ||
        typeof repeatMonthly !== 'boolean' || typeof reminder !== 'boolean') {
      return fail(res, 'Enter valid bill details.');
    }
    const result = await FinanceBook.updateOne(
      { userId: owner(req), 'bills._id': req.params.id },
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
    respond(res, { updated: true });
  } catch (error) { next(error); }
});

router.post('/bills/:id/paid', async (req, res, next) => {
  try {
    if (!validId(req.params.id) || !validAmount(req.body.amount)) return fail(res, 'Enter the paid amount.');
    const book = await FinanceBook.findOne({ userId: owner(req), 'bills._id': req.params.id }, { 'bills.$': 1 });
    if (!book) return res.status(404).json({ success: false, message: 'Bill not found.' });
    const bill = book.bills[0];
    const paidAt = new Date();
    if (bill.paidAt && monthKey(bill.paidAt) === monthKey(paidAt)) {
      return res.status(409).json({ success: false, message: 'This bill is already marked paid for this month.' });
    }
    const amount = Number(req.body.amount);
    const updated = await FinanceBook.updateOne({ userId: owner(req), bills: { $elemMatch: { _id: bill._id, paidAt: bill.paidAt || null } } }, {
      $set: { 'bills.$.paidAt': paidAt, 'bills.$.lastPaidAmount': amount },
      $push: { entries: { kind: 'expense', category: bill.provider, amount, note: 'Bill payment recorded by user', happenedAt: paidAt, billId: String(bill._id) } },
    });
    if (!updated.modifiedCount) return res.status(409).json({ success: false, message: 'Bill was updated. Refresh and try again.' });
    respond(res, { paidAt, amount });
  } catch (error) { next(error); }
});

router.delete('/bills/:id', async (req, res, next) => {
  try {
    if (!validId(req.params.id)) return fail(res, 'Invalid bill.');
    const result = await FinanceBook.updateOne(
      { userId: owner(req), 'bills._id': req.params.id },
      { $pull: { bills: { _id: req.params.id } } },
    );
    if (!result.modifiedCount) return res.status(404).json({ success: false, message: 'Bill not found.' });
    respond(res, { removed: true });
  } catch (error) { next(error); }
});

router.post('/entries', async (req, res, next) => {
  try {
    const { kind, category, amount, note = '', happenedAt } = req.body;
    if (!['income', 'expense'].includes(kind) || !validText(category, 60) || !validAmount(amount) ||
        typeof note !== 'string' || note.length > 160 || (happenedAt && !validDate(happenedAt))) return fail(res, 'Enter a valid income or expense.');
    const entry = { kind, category: category.trim(), amount: Number(amount), note: note.trim(), happenedAt: happenedAt ? new Date(happenedAt) : new Date() };
    await upsertBook(owner(req), { $push: { entries: entry } });
    respond(res, entry);
  } catch (error) { next(error); }
});

router.delete('/entries/:id', async (req, res, next) => {
  try {
    if (!validId(req.params.id)) return fail(res, 'Invalid entry.');
    const result = await FinanceBook.updateOne(
      { userId: owner(req), entries: { $elemMatch: { _id: req.params.id, billId: { $exists: false } } } },
      { $pull: { entries: { _id: req.params.id } } },
    );
    if (!result.modifiedCount) return res.status(404).json({ success: false, message: 'Entry not found.' });
    respond(res, { removed: true });
  } catch (error) { next(error); }
});

router.put('/budgets/:category', async (req, res, next) => {
  try {
    const category = decodeURIComponent(req.params.category).trim().toLowerCase();
    if (!validText(category, 60) || !validAmount(req.body.limit)) return fail(res, 'Enter a category and budget limit.');
    await upsertBook(owner(req), [{
      $set: {
        userId: owner(req),
        budgets: {
          $concatArrays: [
            { $filter: { input: { $ifNull: ['$budgets', []] }, as: 'item', cond: { $ne: ['$$item.category', category] } } },
            [{ _id: new mongoose.Types.ObjectId(), category, limit: Number(req.body.limit) }],
          ],
        },
      },
    }]);
    respond(res, { category, limit: Number(req.body.limit) });
  } catch (error) { next(error); }
});

router.delete('/budgets/:category', async (req, res, next) => {
  try {
    const category = decodeURIComponent(req.params.category).trim().toLowerCase();
    if (!validText(category, 60)) return fail(res, 'Invalid budget category.');
    const result = await FinanceBook.updateOne(
      { userId: owner(req) },
      { $pull: { budgets: { category } } },
    );
    if (!result.modifiedCount) return res.status(404).json({ success: false, message: 'Budget not found.' });
    respond(res, { removed: true });
  } catch (error) { next(error); }
});

router.post('/goals', async (req, res, next) => {
  try {
    const { name, target } = req.body;
    if (!validText(name, 80) || !validAmount(target)) return fail(res, 'Enter a savings goal and target.');
    const goal = { name: name.trim(), target: Number(target), saved: 0 };
    await upsertBook(owner(req), { $push: { goals: goal } });
    respond(res, goal);
  } catch (error) { next(error); }
});

router.post('/goals/:id/contribute', async (req, res, next) => {
  try {
    if (!validId(req.params.id) || !validAmount(req.body.amount)) return fail(res, 'Enter a contribution amount.');
    const amount = Number(req.body.amount);
    const result = await FinanceBook.updateOne({ userId: owner(req), 'goals._id': req.params.id }, {
      $inc: { 'goals.$.saved': amount },
      $push: { entries: { kind: 'expense', category: 'Savings', amount, note: 'Savings goal contribution', happenedAt: new Date() } },
    });
    if (!result.modifiedCount) return res.status(404).json({ success: false, message: 'Savings goal not found.' });
    respond(res, { amount });
  } catch (error) { next(error); }
});

router.delete('/goals/:id', async (req, res, next) => {
  try {
    if (!validId(req.params.id)) return fail(res, 'Invalid goal.');
    const result = await FinanceBook.updateOne(
      { userId: owner(req), 'goals._id': req.params.id },
      { $pull: { goals: { _id: req.params.id } } },
    );
    if (!result.modifiedCount) return res.status(404).json({ success: false, message: 'Goal not found.' });
    respond(res, { removed: true });
  } catch (error) { next(error); }
});
module.exports = router;
module.exports.nextDue = nextDue;
