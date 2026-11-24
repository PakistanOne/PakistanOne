const test = require('node:test');
const assert = require('node:assert/strict');
const { nextDue } = require('../src/routes/financeRoutes');
const FinanceBook = require('../src/models/FinanceBook');

test('recurring bill moves past the recorded payment and clamps short months', () => {
  const due = nextDue({
    dueDate: new Date('2026-01-31T00:00:00Z'),
    paidAt: new Date('2026-01-30T00:00:00Z'),
    repeatMonthly: true,
  });
  assert.equal(due.toISOString(), '2026-02-28T00:00:00.000Z');
});

test('finance record rejects invalid amounts', async () => {
  const record = new FinanceBook({
    userId: '507f1f77bcf86cd799439011',
    entries: [{ kind: 'expense', category: 'Groceries', amount: -3 }],
  });
  await assert.rejects(() => record.validate());
});

