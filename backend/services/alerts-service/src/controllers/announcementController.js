const multer = require('multer');
const { readSession, sendAccessError } = require('../../../../shared/authSession');
const { invalid } = require('../services/announcementRules');
const announcements = require('../services/announcementService');

class AnnouncementController {
  announcements = announcements;
  upload = multer({
    storage: multer.memoryStorage(),
    limits: { fileSize: 20 * 1024 * 1024, files: 4, fields: 1, fieldSize: 8192, parts: 6 },
  }).array('attachments', 4);
  create = this.action(async (req, res, account) => {
    let input = req.body;
    if (req.is('multipart/form-data')) {
      await new Promise((resolve, reject) => this.upload(req, res, error => {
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
    const { record, created } = await this.announcements.submit(
      account.id, req.get('Idempotency-Key'), input, req.files || [],
    );
    res.status(created ? 201 : 200).json({ success: true, data: this.summary(record) });
  });
  history = this.action(async (req, res, account) =>
    this.sendPage(res, await this.announcements.ownerHistory(account.id, req.query)));
  pending = this.action(async (req, res, account) => {
    const { data, nextCursor } = await this.announcements.page({ status: 'pending', ownerId: { $ne: account.id } }, req.query, 1);
    res.json({ success: true, nextCursor, data: data.map(record => ({
      ...this.summary(record),
      riskSignals: [
        ...(record.category === 'missing-child' ? ['involves-minor'] : []),
        ...(/https?:\/\//i.test(`${record.title} ${record.description}`) ? ['external-link'] : []),
      ],
    })) });
  }, true);
  evidence = this.action(async (req, res, account) =>
    res.json({ success: true, data: await this.announcements.evidence(req.params.id, account.id) }));
  adminEvidence = this.action(async (req, res) =>
    res.json({ success: true, data: await this.announcements.evidence(req.params.id) }), true);
  transition = this.action(async (req, res, account) => {
    const record = await this.announcements.transition(req.params.id, account.id, req.body?.status);
    res.json({ success: true, data: this.summary(record) });
  });
  review = this.action(async (req, res, account) => {
    const record = await this.announcements.review(req.params.id, account.id, req.body?.status, req.body?.reason);
    res.json({ success: true, data: this.summary(record) });
  }, true);

  action(handler, admin = false) {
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

  summary(record) {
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

  sendPage(res, { data, nextCursor }) {
    res.json({ success: true, data: data.map(this.summary), nextCursor });
  }
}

const instance = new AnnouncementController();

module.exports = {
  create: instance.create,
  history: instance.history,
  pending: instance.pending,
  evidence: instance.evidence,
  adminEvidence: instance.adminEvidence,
  transition: instance.transition,
  review: instance.review,
};
