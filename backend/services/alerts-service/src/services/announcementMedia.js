const { v2: cloudinary } = require('cloudinary');
const { ServiceError } = require('../../../../shared/authSession');
const { invalid } = require('./announcementRules');

class AnnouncementMedia {
  formats = {
    'image/jpeg': { resourceType: 'image', format: 'jpg', signature: b => b.subarray(0, 3).toString('hex') === 'ffd8ff' },
    'image/png': { resourceType: 'image', format: 'png', signature: b => b.subarray(0, 8).toString('hex') === '89504e470d0a1a0a' },
    'image/webp': { resourceType: 'image', format: 'webp', signature: b => b.toString('ascii', 0, 4) === 'RIFF' && b.toString('ascii', 8, 12) === 'WEBP' },
    'video/mp4': { resourceType: 'video', format: 'mp4', signature: b => b.length >= 12 && b.toString('ascii', 4, 8) === 'ftyp' },
    'video/quicktime': { resourceType: 'video', format: 'mov', signature: b => b.length >= 12 && b.toString('ascii', 4, 8) === 'ftyp' },
  };

  unavailable() {
    return new ServiceError(503, 'MEDIA_UNAVAILABLE', 'Evidence storage is temporarily unavailable.');
  }

  configure() {
    const { CLOUDINARY_CLOUD_NAME, CLOUDINARY_API_KEY, CLOUDINARY_API_SECRET } = process.env;
    if (!CLOUDINARY_CLOUD_NAME || !CLOUDINARY_API_KEY || !CLOUDINARY_API_SECRET) throw this.unavailable();
    cloudinary.config({
      cloud_name: CLOUDINARY_CLOUD_NAME,
      api_key: CLOUDINARY_API_KEY,
      api_secret: CLOUDINARY_API_SECRET,
      secure: true,
    });
  }

  validateFiles(files) {
    return files.map(file => {
      const format = this.formats[file.mimetype];
      if (!Object.hasOwn(this.formats, file.mimetype) || !format.signature(file.buffer)) {
        throw invalid('Evidence must be JPEG, PNG, WebP, MP4 or MOV.');
      }
      return { resourceType: format.resourceType, format: format.format };
    });
  }

  async upload(file, attachment) {
    this.configure();
    try {
      const result = await new Promise((resolve, reject) => {
        cloudinary.uploader.upload_stream({
          public_id: attachment.publicId,
          resource_type: attachment.resourceType,
          type: 'authenticated',
          overwrite: false,
          timeout: 60000,
        }, (error, value) => error ? reject(error) : resolve(value)).end(file.buffer);
      });
      const url = new URL(result.secure_url);
      if (result.public_id !== attachment.publicId || !result.format ||
          result.resource_type !== attachment.resourceType || result.type !== 'authenticated' ||
          url.protocol !== 'https:') throw this.unavailable();
      return { ...attachment, format: result.format, secureUrl: url.href };
    } catch (error) {
      const status = error?.http_code;
      console.warn('Announcement evidence upload failed.', Number.isInteger(status) ? status : 'Provider response or connection error');
      throw this.unavailable();
    }
  }

  async cleanup(attachments) {
    if (!attachments.length) return;
    const results = await Promise.allSettled(attachments.map(async attachment => {
      this.configure();
      const result = await cloudinary.uploader.destroy(attachment.publicId, {
        resource_type: attachment.resourceType,
        type: 'authenticated',
        invalidate: true,
      });
      if (!['ok', 'not found'].includes(result.result)) throw this.unavailable();
    }));
    for (const [index, result] of results.entries()) {
      if (result.status === 'rejected') {
        console.error('Announcement evidence cleanup failed:', attachments[index].publicId);
      }
    }
  }

  evidenceUrl(attachment) {
    this.configure();
    return cloudinary.utils.private_download_url(attachment.publicId, attachment.format, {
      resource_type: attachment.resourceType,
      type: 'authenticated',
      expires_at: Math.floor(Date.now() / 1000) + 300,
    });
  }
}

const instance = new AnnouncementMedia();

module.exports = {
  validateFiles: instance.validateFiles.bind(instance),
  upload: instance.upload.bind(instance),
  cleanup: instance.cleanup.bind(instance),
  evidenceUrl: instance.evidenceUrl.bind(instance),
};
