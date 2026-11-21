const { v2: cloudinary } = require('cloudinary');

const isConfigured = () => Boolean(
  process.env.CLOUDINARY_CLOUD_NAME && process.env.CLOUDINARY_API_KEY && process.env.CLOUDINARY_API_SECRET
);

const configure = () => {
  if (!isConfigured()) throw new Error('Document storage is not configured.');
  cloudinary.config({
    cloud_name: process.env.CLOUDINARY_CLOUD_NAME,
    api_key: process.env.CLOUDINARY_API_KEY,
    api_secret: process.env.CLOUDINARY_API_SECRET,
    secure: true,
  });
};

const uploadBufferOnce = (buffer, { userId, documentType, originalName }) => {
  configure();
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
};

const transientNetworkError = error => {
  const code = error?.code || error?.error?.code;
  return error?.http_code === 499 ||
    ['ECONNRESET', 'ETIMEDOUT', 'EAI_AGAIN', 'ENETUNREACH'].includes(code) ||
    /ECONNRESET|socket hang up|timed out/i.test(error?.message || '');
};

const uploadBuffer = async (buffer, options) => {
  let lastError;
  for (let attempt = 1; attempt <= 2; attempt += 1) {
    try {
      return await uploadBufferOnce(buffer, options);
    } catch (error) {
      lastError = error;
      if (!transientNetworkError(error) || attempt === 2) throw error;
      console.warn(`Cloudinary upload connection failed; retrying (${attempt}/2).`);
      await new Promise(resolve => setTimeout(resolve, 600));
    }
  }
  throw lastError;
};

const destroy = async file => {
  configure();
  return cloudinary.uploader.destroy(file.publicId, {
    resource_type: file.resourceType || 'image',
    type: 'authenticated',
    invalidate: true,
  });
};

const signedDownloadUrl = file => {
  configure();
  return cloudinary.url(file.publicId, {
    resource_type: file.resourceType || 'image',
    type: 'authenticated',
    secure: true,
    sign_url: true,
  });
};

const reviewDownloadUrl = file => {
  configure();
  return cloudinary.utils.private_download_url(file.publicId, file.format, {
    resource_type: file.resourceType || 'image',
    type: 'authenticated',
    expires_at: Math.floor(Date.now() / 1000) + 300,
  });
};

module.exports = { isConfigured, uploadBuffer, destroy, signedDownloadUrl, reviewDownloadUrl };
