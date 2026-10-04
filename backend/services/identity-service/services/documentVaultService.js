const mongoose = require('mongoose');
const crypto = require('crypto');
const documentRepository = require('../repositories/documentRepository');
const eIdentityRepository = require('../repositories/eIdentityRepository');
const cloudinaryDocuments = require('./cloudinaryDocumentService');

class VaultValidationError extends Error {}
class VaultNotFoundError extends Error {}
class VaultStorageError extends Error {}

const addDays = (date, days) => new Date(date.getTime() + days * 86400000);
const retentionDays = () => Number(process.env.DOCUMENT_RETENTION_DAYS || 30);
const extensionDays = () => Number(process.env.DOCUMENT_EXTENSION_DAYS || 90);

const documentDedupeKey = (type, extractedData, files) => {
  const identifier = type === 'cnic' ? extractedData.cnic : extractedData.documentNumber;
  const identity = identifier
    ? `${type}:${String(identifier).replace(/\W/g, '').toLowerCase()}`
    : `${type}:${files.map(file => crypto.createHash('sha256').update(file.buffer).digest('hex')).join(':')}`;
  return crypto.createHash('sha256').update(identity).digest('hex');
};

const cleanExtractedData = value => {
  if (!value || typeof value !== 'object' || Array.isArray(value)) return {};
  return Object.fromEntries(Object.entries(value).filter(([key, item]) =>
    /^[a-zA-Z][a-zA-Z0-9_]{0,49}$/.test(key) && ['string', 'number', 'boolean'].includes(typeof item)
  ));
};

const normalizeProfileDate = value => {
  if (value instanceof Date && !Number.isNaN(value.getTime())) return value;
  const text = String(value || '').trim();
  const localDate = text.match(/^(\d{1,2})[./-](\d{1,2})[./-](\d{4})$/);
  if (localDate) {
    const [, day, month, year] = localDate.map(Number);
    const date = new Date(Date.UTC(year, month - 1, day));
    if (date.getUTCFullYear() === year && date.getUTCMonth() === month - 1 && date.getUTCDate() === day) return date;
    return null;
  }
  const date = new Date(text);
  return Number.isNaN(date.getTime()) ? null : date;
};

const publicDocument = document => ({
  id: document._id.toString(),
  type: document.type,
  displayName: document.displayName,
  extractedData: document.extractedData || {},
  verificationStatus: document.verificationStatus,
  fileCount: document.files.length,
  lastUsedAt: document.lastUsedAt,
  retentionExpiresAt: document.retentionExpiresAt,
  retentionExtensionCount: document.retentionExtensionCount,
  inUseUntil: document.inUseUntil,
  createdAt: document.createdAt,
});

const syncCnicProfile = async (userId, extractedData) => {
  const set = {};
  const fieldMap = {
    fullName: 'personalInfo.fullName', fatherName: 'personalInfo.fatherName',
    dateOfBirth: 'personalInfo.dateOfBirth', cnic: 'nationalIdentity.cnic',
    issueDate: 'nationalIdentity.issueDate', expiryDate: 'nationalIdentity.expiryDate',
  };
  for (const [source, target] of Object.entries(fieldMap)) {
    if (!extractedData[source]) continue;
    if (['dateOfBirth', 'issueDate', 'expiryDate'].includes(source)) {
      const date = normalizeProfileDate(extractedData[source]);
      if (date) set[target] = date;
    } else {
      set[target] = extractedData[source];
    }
  }
  if (Object.keys(set).length) await eIdentityRepository.upsertByUserId(userId, set);
};

const createDocument = async (userId, body, files) => {
  const type = String(body.type || '').trim().toLowerCase();
  const displayName = String(body.displayName || '').trim();
  if (!type || !displayName) throw new VaultValidationError('Document type and display name are required.');
  if (!Array.isArray(files) || files.length === 0) throw new VaultValidationError('At least one image or PDF is required.');
  let extractedData = {};
  try { extractedData = cleanExtractedData(JSON.parse(body.extractedData || '{}')); }
  catch { throw new VaultValidationError('extractedData must be valid JSON.'); }

  const dedupeKey = documentDedupeKey(type, extractedData, files);
  const existing = await documentRepository.findEquivalent(userId, type, dedupeKey, extractedData);
  if (existing) {
    if (type === 'cnic') await syncCnicProfile(userId, extractedData);
    if (!existing.dedupeKey) {
      await documentRepository.updateOwned(existing._id, userId, { $set: { dedupeKey } });
      existing.dedupeKey = dedupeKey;
    }
    return publicDocument(existing);
  }

  const uploaded = [];
  try {
    for (const file of files) {
      const result = await cloudinaryDocuments.uploadBuffer(file.buffer, { userId, documentType: type, originalName: file.originalname });
      uploaded.push({
        publicId: result.public_id, resourceType: result.resource_type,
        format: result.format, originalName: file.originalname, bytes: result.bytes,
      });
    }
  } catch (error) {
    console.error('Cloudinary document upload failed:', error.code || error.http_code || '', error.message);
    await Promise.allSettled(uploaded.map(cloudinaryDocuments.destroy));
    throw new VaultStorageError(error.message === 'Document storage is not configured.' ? error.message : 'Unable to upload document securely.');
  }

  try {
    if (type === 'cnic') await syncCnicProfile(userId, extractedData);
    const now = new Date();
    const document = await documentRepository.create({
      userId, type, displayName, dedupeKey, files: uploaded, extractedData,
      verificationStatus: 'user-confirmed', lastUsedAt: now,
      retentionExpiresAt: type === 'cnic' ? null : addDays(now, retentionDays()),
    });
    return publicDocument(document);
  } catch (error) {
    await Promise.allSettled(uploaded.map(cloudinaryDocuments.destroy));
    if (error?.code === 11000) {
      const duplicate = await documentRepository.findEquivalent(userId, type, dedupeKey, extractedData);
      if (duplicate) return publicDocument(duplicate);
    }
    throw error;
  }
};

const listDocuments = async userId => (await documentRepository.findByUserId(userId)).map(publicDocument);

const extendDocument = async (userId, id) => {
  if (!mongoose.isValidObjectId(id)) throw new VaultNotFoundError('Document not found.');
  const document = await documentRepository.findOwnedById(id, userId);
  if (!document) throw new VaultNotFoundError('Document not found.');
  if (document.type === 'cnic') return publicDocument(document);
  const updated = await documentRepository.updateOwned(id, userId, {
    $set: { retentionExpiresAt: addDays(new Date(), extensionDays()) },
    $inc: { retentionExtensionCount: 1 },
  });
  return publicDocument(updated);
};

const deleteDocument = async (userId, id) => {
  if (!mongoose.isValidObjectId(id)) throw new VaultNotFoundError('Document not found.');
  const document = await documentRepository.findOwnedById(id, userId);
  if (!document) throw new VaultNotFoundError('Document not found.');
  await Promise.all(document.files.map(cloudinaryDocuments.destroy));
  await documentRepository.removeOwned(id, userId);
};

const createConsent = async (userId, { documentIds, serviceId, purpose }) => {
  if (!Array.isArray(documentIds) || !documentIds.length || !serviceId || !purpose ||
      documentIds.some(id => !mongoose.isValidObjectId(id))) {
    throw new VaultValidationError('Valid documents, serviceId and purpose are required.');
  }
  const documents = await documentRepository.findOwnedIds(documentIds, userId);
  if (documents.length !== new Set(documentIds).size) throw new VaultValidationError('One or more selected documents are unavailable.');
  const expiresAt = new Date(Date.now() + 30 * 60000);
  const consent = await documentRepository.createConsent({ userId, serviceId, purpose, documentIds, expiresAt });
  return { id: consent._id.toString(), expiresAt };
};

const validateConsent = async (userId, { consentId, serviceId, documentIds }) => {
  if (!mongoose.isValidObjectId(consentId) || !Array.isArray(documentIds)) throw new VaultValidationError('Invalid document consent.');
  const consent = await documentRepository.findConsent(consentId, userId);
  if (!consent || consent.usedAt || consent.serviceId !== serviceId || consent.expiresAt <= new Date()) {
    throw new VaultValidationError('Document consent is missing, expired, or already used.');
  }
  const requested = new Set(documentIds.map(String));
  if (consent.documentIds.length !== requested.size || consent.documentIds.some(id => !requested.has(id.toString()))) {
    throw new VaultValidationError('Document consent does not match the selected documents.');
  }
  const documents = await documentRepository.findOwnedIds(documentIds, userId);
  if (documents.length !== requested.size) throw new VaultValidationError('One or more documents are unavailable.');
  const now = new Date();
  const inUseUntil = addDays(now, retentionDays());
  await Promise.all(documents.map(document => documentRepository.updateOwned(document._id, userId, {
    $set: {
      lastUsedAt: now,
      inUseUntil,
      ...(document.type === 'cnic' ? {} : { retentionExpiresAt: inUseUntil }),
    },
  })));
  await documentRepository.markConsentUsed(consent._id);
  return documents.map(document => ({ documentId: document._id.toString(), type: document.type, displayName: document.displayName }));
};

module.exports = {
  VaultValidationError, VaultNotFoundError, VaultStorageError,
  createDocument, listDocuments, extendDocument, deleteDocument,
  createConsent, validateConsent,
};
