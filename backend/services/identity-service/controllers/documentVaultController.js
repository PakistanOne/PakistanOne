const multer = require('multer');
const path = require('path');
const documentVaultService = require('../services/documentVaultService');
const documentRepository = require('../repositories/documentRepository');

class DocumentVaultController {
  documentVaultService = documentVaultService;
  documentRepository = documentRepository;
  upload = multer({
    storage: multer.memoryStorage(),
    limits: { fileSize: 10 * 1024 * 1024, files: 2 },
    fileFilter: (_req, file, callback) => {
      const extension = path.extname(file.originalname || '').toLowerCase();
      const supportedExtension = ['.jpg', '.jpeg', '.png', '.pdf'].includes(extension);
      const supportedMime = file.mimetype.startsWith('image/') || file.mimetype === 'application/pdf';
      callback(null, supportedMime || supportedExtension);
    },
  });

  handle(res, error) {
    const status = error instanceof this.documentVaultService.VaultNotFoundError ? 404 :
      error instanceof this.documentVaultService.VaultValidationError ? 400 :
      error instanceof this.documentVaultService.VaultStorageError ? 503 : 500;
    if (status === 500) console.error(error);
    return res.status(status).json({ success: false, message: status === 500 ? 'Unable to process document vault request.' : error.message });
  }

  async createDocument(req, res) {
    try { return res.status(201).json({ success: true, data: await this.documentVaultService.createDocument(req.user.userId, req.body, req.files) }); }
    catch (error) { return this.handle(res, error); }
  }

  async listDocuments(req, res) {
    try { return res.json({ success: true, data: await this.documentVaultService.listDocuments(req.user.userId) }); }
    catch (error) { return this.handle(res, error); }
  }

  async extendDocument(req, res) {
    try { return res.json({ success: true, data: await this.documentVaultService.extendDocument(req.user.userId, req.params.id) }); }
    catch (error) { return this.handle(res, error); }
  }

  async deleteDocument(req, res) {
    try { await this.documentVaultService.deleteDocument(req.user.userId, req.params.id); return res.status(204).end(); }
    catch (error) { return this.handle(res, error); }
  }

  async createConsent(req, res) {
    try { return res.status(201).json({ success: true, data: await this.documentVaultService.createConsent(req.user.userId, req.body) }); }
    catch (error) { return this.handle(res, error); }
  }

  async validateConsent(req, res) {
    try {
      if (req.user.userId !== req.params.userId) return res.status(403).json({ success: false, message: 'Forbidden.' });
      return res.json({ success: true, data: await this.documentVaultService.validateConsent(req.user.userId, req.body) });
    } catch (error) { return this.handle(res, error); }
  }

  async listNotifications(req, res) {
    return res.json({ success: true, data: await this.documentRepository.listNotifications(req.user.userId) });
  }

  async readNotification(req, res) {
    const notification = await this.documentRepository.markNotificationRead(req.params.id, req.user.userId);
    return notification ? res.json({ success: true, data: notification }) : res.status(404).json({ success: false, message: 'Notification not found.' });
  }
}

const instance = new DocumentVaultController();

module.exports = {
  upload: instance.upload,
  createDocument: instance.createDocument.bind(instance),
  listDocuments: instance.listDocuments.bind(instance),
  extendDocument: instance.extendDocument.bind(instance),
  deleteDocument: instance.deleteDocument.bind(instance),
  createConsent: instance.createConsent.bind(instance),
  validateConsent: instance.validateConsent.bind(instance),
  listNotifications: instance.listNotifications.bind(instance),
  readNotification: instance.readNotification.bind(instance),
};
