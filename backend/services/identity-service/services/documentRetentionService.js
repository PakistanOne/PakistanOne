const cron = require('node-cron');
const documentRepository = require('../repositories/documentRepository');
const cloudinaryDocuments = require('./cloudinaryDocumentService');

const runRetentionSweep = async () => {
  const now = new Date();
  const warningEnd = new Date(now.getTime() + 7 * 86400000);
  const expiring = await documentRepository.findExpiring(now, warningEnd);
  for (const document of expiring) {
    const dateKey = document.retentionExpiresAt.toISOString().slice(0, 10);
    await documentRepository.createNotificationOnce({
      userId: document.userId,
      type: 'document-expiry',
      title: `${document.displayName} will be deleted soon`,
      message: 'Keep it for 90 more days or let PakistanOne delete it automatically.',
      documentId: document._id,
      dedupeKey: `expiry:${document._id}:${dateKey}`,
    });
  }
  if (!cloudinaryDocuments.isConfigured()) return;
  const expired = await documentRepository.findExpired(now);
  for (const document of expired) {
    try {
      await Promise.all(document.files.map(cloudinaryDocuments.destroy));
      await documentRepository.removeOwned(document._id, document.userId);
      await documentRepository.createNotificationOnce({
        userId: document.userId,
        type: 'document-deleted',
        title: `${document.displayName} was deleted`,
        message: 'Its retention period ended. You can upload it again when needed.',
        documentId: document._id,
        dedupeKey: `deleted:${document._id}`,
      });
    } catch (error) { console.error('Document retention cleanup failed:', error.message); }
  }
};

const startDocumentRetentionScheduler = () => {
  cron.schedule('0 9 * * *', () => runRetentionSweep().catch(error => console.error('Retention sweep failed:', error.message)));
  runRetentionSweep().catch(error => console.error('Initial retention sweep failed:', error.message));
};

module.exports = { runRetentionSweep, startDocumentRetentionScheduler };
