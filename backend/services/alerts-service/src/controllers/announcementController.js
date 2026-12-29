const multer = require('multer');
const { readSession, sendAccessError } = require('../../../../shared/authSession');
const { invalid } = require('../services/announcementRules');
const announcements = require('../services/announcementService');

const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 20 * 1024 * 1024, files: 4, fields: 1, fieldSize: 8192, parts: 6 },
}).array('attachments', 4);

function action(handler, admin = false) {
  return async (req, res) => {
    res.set('Cache-Control', 'no-store');
    try {
      const account = await readSession(req.get('Authorization'));
      if (admin && account.role !== 'admin') {
        return res.status(403).json({ success: false, code: 'ADMIN_REQUIRED', message: 'Admin access is required.' });
      }
      return await handler(req, res, account);
    } catch (error) {
      if (error instanceof multer.MulterError) {
        const tooLarge = ['LIMIT_FILE_SIZE', 'LIMIT_FIELD_VALUE'].includes(error.code);
        return res.status(tooLarge ? 413 : 400).json({
          success: false, code: error.code, message: 'The evidence upload exceeded a limit or used an unexpected field.',
        });
      }
      return sendAccessError(res, error);
    }
  };
}

function summary(record) {
  const {
    id, kind, category, title, description, audience, anonymous, location,
    radiusKm, status, attachments, createdAt, updatedAt, publishedAt, rejectionReason,
  } = record;
  return {
    id, kind, category, title, description, audience, anonymous, location,
    radiusKm, status, createdAt, updatedAt, publishedAt, rejectionReason,
    attachmentCount: attachments.length,
  };
}

const create = action(async (req, res, account) => {
  let input = req.body;
  if (req.is('multipart/form-data')) {
    await new Promise((resolve, reject) => upload(req, res, error => {
      if (error) reject(error instanceof multer.MulterError ? error : invalid('Malformed multipart upload.'));
      else resolve();
    }));
    try {
      input = JSON.parse(req.body.payload);
    } catch {
      throw invalid('Multipart submissions require a JSON payload field.');
    }
  } else if (!req.is('application/json')) {
    throw invalid('Submit JSON or multipart form data.');
  }
  const { record, created } = await announcements.submit(
    account.id, req.get('Idempotency-Key'), input, req.files || [],
  );
  res.status(created ? 201 : 200).json({ success: true, data: summary(record) });
});

function sendPage(res, { data, nextCursor }) {
  res.json({ success: true, data: data.map(summary), nextCursor });
}

const history = action(async (req, res, account) =>
  sendPage(res, await announcements.ownerHistory(account.id, req.query)));
const pending = action(async (req, res, account) => {
  const { data, nextCursor } = await announcements.page({ status: 'pending', ownerId: { $ne: account.id } }, req.query, 1);
  res.json({ success: true, nextCursor, data: data.map(record => ({
    ...summary(record),
    riskSignals: [
      ...(record.category === 'missing-child' ? ['involves-minor'] : []),
      ...(/https?:\/\//i.test(`${record.title} ${record.description}`) ? ['external-link'] : []),
    ],
  })) });
}, true);
const evidence = action(async (req, res, account) =>
  res.json({ success: true, data: await announcements.evidence(req.params.id, account.id) }));
const adminEvidence = action(async (req, res) =>
  res.json({ success: true, data: await announcements.evidence(req.params.id) }), true);
const transition = action(async (req, res, account) => {
  const record = await announcements.transition(req.params.id, account.id, req.body?.status);
  res.json({ success: true, data: summary(record) });
});
const remove = action(async (req, res, account) => {
  await announcements.remove(req.params.id, account.id);
  res.json({ success: true });
});
const review = action(async (req, res, account) => {
  const record = await announcements.review(req.params.id, account.id, req.body?.status, req.body?.reason);
  res.json({ success: true, data: summary(record) });
}, true);

module.exports = { create, history, pending, evidence, adminEvidence, transition, remove, review };
