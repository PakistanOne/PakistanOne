const mongoose = require('mongoose');
const crypto = require('crypto');
const documentRepository = require('../repositories/documentRepository');
const eIdentityRepository = require('../repositories/eIdentityRepository');
const cloudinaryDocuments = require('./cloudinaryDocumentService');

class VaultValidationError extends Error {}

class VaultNotFoundError extends Error {}

class VaultStorageError extends Error {}

class DocumentVaultService {
  documentRepository = documentRepository;
  eIdentityRepository = eIdentityRepository;
  cloudinaryDocuments = cloudinaryDocuments;

  addDays(date, days) {
    return new Date(date.getTime() + days * 86400000);
  }

  retentionDays() {
    return Number(process.env.DOCUMENT_RETENTION_DAYS || 30);
  }

  extensionDays() {
    return Number(process.env.DOCUMENT_EXTENSION_DAYS || 90);
  }

  documentDedupeKey(type, extractedData, files) {
    const identifier = type === 'cnic' ? extractedData.cnic : extractedData.documentNumber;
    const identity = identifier
      ? `${type}:${String(identifier).replace(/\W/g, '').toLowerCase()}`
      : `${type}:${files.map(file => crypto.createHash('sha256').update(file.buffer).digest('hex')).join(':')}`;
    return crypto.createHash('sha256').update(identity).digest('hex');
  }

  cleanExtractedData(value) {
    if (!value || typeof value !== 'object' || Array.isArray(value)) return {};
    return Object.fromEntries(Object.entries(value).filter(([key, item]) =>
      /^[a-zA-Z][a-zA-Z0-9_]{0,49}$/.test(key) && ['string', 'number', 'boolean'].includes(typeof item)
    ));
  }

  normalizeProfileDate(value) {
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
  }

  publicDocument(document) {
    return ({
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
  }

  async syncCnicProfile(userId, extractedData) {
    const set = {};
    const fieldMap = {
      fullName: 'personalInfo.fullName', fatherName: 'personalInfo.fatherName',
      dateOfBirth: 'personalInfo.dateOfBirth', cnic: 'nationalIdentity.cnic',
      issueDate: 'nationalIdentity.issueDate', expiryDate: 'nationalIdentity.expiryDate',
    };
    for (const [source, target] of Object.entries(fieldMap)) {
      if (!extractedData[source]) continue;
      if (['dateOfBirth', 'issueDate', 'expiryDate'].includes(source)) {
        const date = this.normalizeProfileDate(extractedData[source]);
        if (date) set[target] = date;
      } else {
        set[target] = extractedData[source];
      }
    }
    if (Object.keys(set).length) await this.eIdentityRepository.upsertByUserId(userId, set);
  }

  async createDocument(userId, body, files) {
    const type = String(body.type || '').trim().toLowerCase();
    const displayName = String(body.displayName || '').trim();
    if (!type || !displayName) throw new VaultValidationError('Document type and display name are required.');
    if (!Array.isArray(files) || files.length === 0) throw new VaultValidationError('At least one image or PDF is required.');
    let extractedData = {};
    try { extractedData = this.cleanExtractedData(JSON.parse(body.extractedData || '{}')); }
    catch { throw new VaultValidationError('extractedData must be valid JSON.'); }

    const dedupeKey = this.documentDedupeKey(type, extractedData, files);
    const existing = await this.documentRepository.findEquivalent(userId, type, dedupeKey, extractedData);
    if (existing) {
      if (type === 'cnic') await this.syncCnicProfile(userId, extractedData);
      if (!existing.dedupeKey) {
        await this.documentRepository.updateOwned(existing._id, userId, { $set: { dedupeKey } });
        existing.dedupeKey = dedupeKey;
      }
      return this.publicDocument(existing);
    }

    const uploaded = [];
    try {
      for (const file of files) {
        const result = await this.cloudinaryDocuments.uploadBuffer(file.buffer, { userId, documentType: type, originalName: file.originalname });
        uploaded.push({
          publicId: result.public_id, resourceType: result.resource_type,
          format: result.format, originalName: file.originalname, bytes: result.bytes,
        });
      }
    } catch (error) {
      console.error('Cloudinary document upload failed:', error.code || error.http_code || '', error.message);
      await Promise.allSettled(uploaded.map(this.cloudinaryDocuments.destroy));
      throw new VaultStorageError(error.message === 'Document storage is not configured.' ? error.message : 'Unable to upload document securely.');
    }

    try {
      if (type === 'cnic') await this.syncCnicProfile(userId, extractedData);
      const now = new Date();
      const document = await this.documentRepository.create({
        userId, type, displayName, dedupeKey, files: uploaded, extractedData,
        verificationStatus: 'user-confirmed', lastUsedAt: now,
        retentionExpiresAt: type === 'cnic' ? null : this.addDays(now, this.retentionDays()),
      });
      return this.publicDocument(document);
    } catch (error) {
      await Promise.allSettled(uploaded.map(this.cloudinaryDocuments.destroy));
      if (error?.code === 11000) {
        const duplicate = await this.documentRepository.findEquivalent(userId, type, dedupeKey, extractedData);
        if (duplicate) return this.publicDocument(duplicate);
      }
      throw error;
    }
  }

  async listDocuments(userId) {
    return (await this.documentRepository.findByUserId(userId)).map(this.publicDocument.bind(this));
  }

  async extendDocument(userId, id) {
    if (!mongoose.isValidObjectId(id)) throw new VaultNotFoundError('Document not found.');
    const document = await this.documentRepository.findOwnedById(id, userId);
    if (!document) throw new VaultNotFoundError('Document not found.');
    if (document.type === 'cnic') return this.publicDocument(document);
    const updated = await this.documentRepository.updateOwned(id, userId, {
      $set: { retentionExpiresAt: this.addDays(new Date(), this.extensionDays()) },
      $inc: { retentionExtensionCount: 1 },
    });
    return this.publicDocument(updated);
  }

  async deleteDocument(userId, id) {
    if (!mongoose.isValidObjectId(id)) throw new VaultNotFoundError('Document not found.');
    const document = await this.documentRepository.findOwnedById(id, userId);
    if (!document) throw new VaultNotFoundError('Document not found.');
    await Promise.all(document.files.map(this.cloudinaryDocuments.destroy));
    await this.documentRepository.removeOwned(id, userId);
  }

  async createConsent(userId, { documentIds, serviceId, purpose }) {
    if (!Array.isArray(documentIds) || !documentIds.length || !serviceId || !purpose ||
        documentIds.some(id => !mongoose.isValidObjectId(id))) {
      throw new VaultValidationError('Valid documents, serviceId and purpose are required.');
    }
    const documents = await this.documentRepository.findOwnedIds(documentIds, userId);
    if (documents.length !== new Set(documentIds).size) throw new VaultValidationError('One or more selected documents are unavailable.');
    const expiresAt = new Date(Date.now() + 30 * 60000);
    const consent = await this.documentRepository.createConsent({ userId, serviceId, purpose, documentIds, expiresAt });
    return { id: consent._id.toString(), expiresAt };
  }

  async validateConsent(userId, { consentId, serviceId, documentIds }) {
    if (!mongoose.isValidObjectId(consentId) || !Array.isArray(documentIds)) throw new VaultValidationError('Invalid document consent.');
    const consent = await this.documentRepository.findConsent(consentId, userId);
    if (!consent || consent.usedAt || consent.serviceId !== serviceId || consent.expiresAt <= new Date()) {
      throw new VaultValidationError('Document consent is missing, expired, or already used.');
    }
    const requested = new Set(documentIds.map(String));
    if (consent.documentIds.length !== requested.size || consent.documentIds.some(id => !requested.has(id.toString()))) {
      throw new VaultValidationError('Document consent does not match the selected documents.');
    }
    const documents = await this.documentRepository.findOwnedIds(documentIds, userId);
    if (documents.length !== requested.size) throw new VaultValidationError('One or more documents are unavailable.');
    const now = new Date();
    const inUseUntil = this.addDays(now, this.retentionDays());
    await Promise.all(documents.map(document => this.documentRepository.updateOwned(document._id, userId, {
      $set: {
        lastUsedAt: now,
        inUseUntil,
        ...(document.type === 'cnic' ? {} : { retentionExpiresAt: inUseUntil }),
      },
    })));
    await this.documentRepository.markConsentUsed(consent._id);
    return documents.map(document => ({ documentId: document._id.toString(), type: document.type, displayName: document.displayName }));
  }
}

const instance = new DocumentVaultService();

module.exports = {
  VaultValidationError,
  VaultNotFoundError,
  VaultStorageError,
  createDocument: instance.createDocument.bind(instance),
  listDocuments: instance.listDocuments.bind(instance),
  extendDocument: instance.extendDocument.bind(instance),
  deleteDocument: instance.deleteDocument.bind(instance),
  createConsent: instance.createConsent.bind(instance),
  validateConsent: instance.validateConsent.bind(instance),
};
