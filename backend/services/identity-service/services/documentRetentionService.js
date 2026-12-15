const cron = require('node-cron');
const documentRepository = require('../repositories/documentRepository');
const cloudinaryDocuments = require('./cloudinaryDocumentService');

class DocumentRetentionService {
  documentRepository = documentRepository;
  cloudinaryDocuments = cloudinaryDocuments;

  async runRetentionSweep() {
    const now = new Date();
    const warningEnd = new Date(now.getTime() + 7 * 86400000);
    const expiring = await this.documentRepository.findExpiring(now, warningEnd);
    for (const document of expiring) {
      const dateKey = document.retentionExpiresAt.toISOString().slice(0, 10);
      await this.documentRepository.createNotificationOnce({
        userId: document.userId,
        type: 'document-expiry',
        title: `${document.displayName} will be deleted soon`,
        message: 'Keep it for 90 more days or let PakistanOne delete it automatically.',
        documentId: document._id,
        dedupeKey: `expiry:${document._id}:${dateKey}`,
      });
    }
    if (!this.cloudinaryDocuments.isConfigured()) return;
    const expired = await this.documentRepository.findExpired(now);
    for (const document of expired) {
      try {
        await Promise.all(document.files.map(this.cloudinaryDocuments.destroy));
        await this.documentRepository.removeOwned(document._id, document.userId);
        await this.documentRepository.createNotificationOnce({
          userId: document.userId,
          type: 'document-deleted',
          title: `${document.displayName} was deleted`,
          message: 'Its retention period ended. You can upload it again when needed.',
          documentId: document._id,
          dedupeKey: `deleted:${document._id}`,
        });
      } catch (error) { console.error('Document retention cleanup failed:', error.message); }
    }
  }

  startDocumentRetentionScheduler() {
    cron.schedule('0 9 * * *', () => this.runRetentionSweep().catch(error => console.error('Retention sweep failed:', error.message)));
    this.runRetentionSweep().catch(error => console.error('Initial retention sweep failed:', error.message));
  }
}

const instance = new DocumentRetentionService();

module.exports = {
  runRetentionSweep: instance.runRetentionSweep.bind(instance),
  startDocumentRetentionScheduler: instance.startDocumentRetentionScheduler.bind(instance),
};
