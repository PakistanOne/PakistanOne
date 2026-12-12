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

test('Bills assistant sends only the signed-in user’s selected bill fields', async t => {
  const router = require('../src/routes/financeRoutes');
  const route = router.stack.find(layer => layer.route?.path === '/assistant').route;
  const userId = '507f1f77bcf86cd799439011';
  const oldKey = process.env.GEMINI_API_KEY;
  process.env.GEMINI_API_KEY = 'test-gemini-key';
  t.after(() => {
    if (oldKey === undefined) delete process.env.GEMINI_API_KEY;
    else process.env.GEMINI_API_KEY = oldKey;
  });
  t.mock.method(FinanceBook, 'findOne', query => {
    assert.deepEqual(query, { userId });
    return { select: () => ({ maxTimeMS: () => ({ lean: async () => ({
      bills: [{ provider: 'Electric utility', amount: 1200,
        category: 'Electricity', dueDate: '2026-12-20', reference: 'private-reference' }],
    }) }) }) };
  });
  t.mock.method(global, 'fetch', async (_url, options) => {
    const body = JSON.parse(options.body);
    const input = JSON.parse(body.contents[0].parts[0].text);
    assert.equal(input.records.bills[0].amount, 1200);
    assert.equal(input.records.bills[0].reference, undefined);
    return Response.json({ candidates: [{ content: { parts: [{ text: 'Your saved bill is PKR 1,200.' }] } }] });
  });
  const res = { statusCode: 200, set() {}, status(code) { this.statusCode = code; return this; },
    json(body) { this.body = body; return this; } };
  await route.stack.at(-1).handle({ user: { _id: userId }, body: { question: 'How much is my bill?' } }, res);
  assert.equal(res.statusCode, 200);
  assert.match(res.body.answer, /1,200/);
});
