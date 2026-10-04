const multer = require('multer');
const path = require('path');
const documentVaultService = require('../services/documentVaultService');
const documentRepository = require('../repositories/documentRepository');

const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: 10 * 1024 * 1024, files: 2 },
  fileFilter: (_req, file, callback) => {
    const extension = path.extname(file.originalname || '').toLowerCase();
    const supportedExtension = ['.jpg', '.jpeg', '.png', '.pdf'].includes(extension);
    const supportedMime = file.mimetype.startsWith('image/') || file.mimetype === 'application/pdf';
    callback(null, supportedMime || supportedExtension);
  },
});

const handle = (res, error) => {
  const status = error instanceof documentVaultService.VaultNotFoundError ? 404 :
    error instanceof documentVaultService.VaultValidationError ? 400 :
    error instanceof documentVaultService.VaultStorageError ? 503 : 500;
  if (status === 500) console.error(error);
  return res.status(status).json({ success: false, message: status === 500 ? 'Unable to process document vault request.' : error.message });
};

const createDocument = async (req, res) => {
  try { return res.status(201).json({ success: true, data: await documentVaultService.createDocument(req.user.userId, req.body, req.files) }); }
  catch (error) { return handle(res, error); }
};
const listDocuments = async (req, res) => {
  try { return res.json({ success: true, data: await documentVaultService.listDocuments(req.user.userId) }); }
  catch (error) { return handle(res, error); }
};
const extendDocument = async (req, res) => {
  try { return res.json({ success: true, data: await documentVaultService.extendDocument(req.user.userId, req.params.id) }); }
  catch (error) { return handle(res, error); }
};
const deleteDocument = async (req, res) => {
  try { await documentVaultService.deleteDocument(req.user.userId, req.params.id); return res.status(204).end(); }
  catch (error) { return handle(res, error); }
};
const createConsent = async (req, res) => {
  try { return res.status(201).json({ success: true, data: await documentVaultService.createConsent(req.user.userId, req.body) }); }
  catch (error) { return handle(res, error); }
};
const validateConsent = async (req, res) => {
  try {
    if (req.user.userId !== req.params.userId) return res.status(403).json({ success: false, message: 'Forbidden.' });
    return res.json({ success: true, data: await documentVaultService.validateConsent(req.user.userId, req.body) });
  } catch (error) { return handle(res, error); }
};
const listNotifications = async (req, res) => res.json({ success: true, data: await documentRepository.listNotifications(req.user.userId) });
const readNotification = async (req, res) => {
  const notification = await documentRepository.markNotificationRead(req.params.id, req.user.userId);
  return notification ? res.json({ success: true, data: notification }) : res.status(404).json({ success: false, message: 'Notification not found.' });
};

module.exports = { upload, createDocument, listDocuments, extendDocument, deleteDocument, createConsent, validateConsent, listNotifications, readNotification };
