const { v2: cloudinary } = require('cloudinary');

class CloudinaryDocumentService {
  isConfigured() {
    return Boolean(
    process.env.CLOUDINARY_CLOUD_NAME && process.env.CLOUDINARY_API_KEY && process.env.CLOUDINARY_API_SECRET
  );
  }

  configure() {
    if (!this.isConfigured()) throw new Error('Document storage is not configured.');
    cloudinary.config({
      cloud_name: process.env.CLOUDINARY_CLOUD_NAME,
      api_key: process.env.CLOUDINARY_API_KEY,
      api_secret: process.env.CLOUDINARY_API_SECRET,
      secure: true,
    });
  }

  uploadBufferOnce(buffer, { userId, documentType, originalName }) {
    this.configure();
    return new Promise((resolve, reject) => {
      const stream = cloudinary.uploader.upload_stream({
        folder: `pakistanone/identity/${userId}/${documentType}`,
        type: 'authenticated',
        resource_type: 'auto',
        use_filename: false,
        unique_filename: true,
        overwrite: false,
        timeout: 120000,
        context: { originalName },
      }, (error, result) => error ? reject(error) : resolve(result));
      stream.end(buffer);
    });
  }

  transientNetworkError(error) {
    const code = error?.code || error?.error?.code;
    return error?.http_code === 499 ||
      ['ECONNRESET', 'ETIMEDOUT', 'EAI_AGAIN', 'ENETUNREACH'].includes(code) ||
      /ECONNRESET|socket hang up|timed out/i.test(error?.message || '');
  }

  async uploadBuffer(buffer, options) {
    let lastError;
    for (let attempt = 1; attempt <= 2; attempt += 1) {
      try {
        return await this.uploadBufferOnce(buffer, options);
      } catch (error) {
        lastError = error;
        if (!this.transientNetworkError(error) || attempt === 2) throw error;
        console.warn(`Cloudinary upload connection failed; retrying (${attempt}/2).`);
        await new Promise(resolve => setTimeout(resolve, 600));
      }
    }
    throw lastError;
  }

  async destroy(file) {
    this.configure();
    return cloudinary.uploader.destroy(file.publicId, {
      resource_type: file.resourceType || 'image',
      type: 'authenticated',
      invalidate: true,
    });
  }

  signedDownloadUrl(file) {
    this.configure();
    return cloudinary.url(file.publicId, {
      resource_type: file.resourceType || 'image',
      type: 'authenticated',
      secure: true,
      sign_url: true,
    });
  }

  reviewDownloadUrl(file) {
    this.configure();
    return cloudinary.utils.private_download_url(file.publicId, file.format, {
      resource_type: file.resourceType || 'image',
      type: 'authenticated',
      expires_at: Math.floor(Date.now() / 1000) + 300,
    });
  }
}

const instance = new CloudinaryDocumentService();

module.exports = {
  isConfigured: instance.isConfigured.bind(instance),
  uploadBuffer: instance.uploadBuffer.bind(instance),
  destroy: instance.destroy.bind(instance),
  signedDownloadUrl: instance.signedDownloadUrl.bind(instance),
  reviewDownloadUrl: instance.reviewDownloadUrl.bind(instance),
};
