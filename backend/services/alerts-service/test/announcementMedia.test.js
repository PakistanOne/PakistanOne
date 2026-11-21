const assert = require('node:assert/strict');
const { test } = require('node:test');
const { v2: cloudinary } = require('cloudinary');
const media = require('../src/services/announcementMedia');

test('evidence validates file signatures and stores only confirmed authenticated uploads', async t => {
  for (const key of ['CLOUDINARY_CLOUD_NAME', 'CLOUDINARY_API_KEY', 'CLOUDINARY_API_SECRET']) {
    const old = process.env[key];
    process.env[key] = 'fixture';
    t.after(() => { if (old === undefined) delete process.env[key]; else process.env[key] = old; });
  }
  const file = { mimetype: 'image/jpeg', buffer: Buffer.from([255, 216, 255]) };
  assert.throws(() => media.validateFiles([{ ...file, buffer: Buffer.from('invalid') }]), { status: 400 });
  const attachment = { ...media.validateFiles([file])[0], publicId: 'pakistanone/alerts/fixture/0' };
  const secureUrl = 'https://res.cloudinary.com/fixture/image/authenticated/v1/pakistanone/alerts/fixture/0.jpg';
  let type = 'authenticated';
  t.mock.method(cloudinary.uploader, 'upload_stream', (opts, done) => ({
    end(buffer) {
      assert.equal(opts.type, 'authenticated');
      assert.equal(opts.overwrite, false);
      assert.equal(buffer, file.buffer);
      done(null, { public_id: attachment.publicId, format: 'jpg', resource_type: 'image', type, secure_url: secureUrl });
    },
  }));
  assert.equal((await media.upload(file, attachment)).secureUrl, secureUrl);
  type = 'upload';
  await assert.rejects(media.upload(file, attachment), { code: 'MEDIA_UNAVAILABLE' });
});
