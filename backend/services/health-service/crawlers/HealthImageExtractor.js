const cheerio = require('cheerio');

class HealthImageExtractor {
  // Call only with an identity-verified facility page. Directory-wide images
  // and arbitrary Google thumbnails must not be assigned to a facility.
  extractHealthImage(html, sourceUrl) {
    const $ = cheerio.load(html);
    const values = [
      $('meta[property="og:image"]').attr('content'),
      $('meta[name="twitter:image"]').attr('content'),
      ...$('img').toArray().filter(el => /hospital|clinic|exterior|building/i.test($(el).attr('alt') || '')).map(el => $(el).attr('data-src') || $(el).attr('src')),
    ];
    for (const value of values) {
      if (!value || /logo|icon|avatar|placeholder/i.test(value)) continue;
      try {
        const url = new URL(value, sourceUrl);
        if (!['https:', 'http:'].includes(url.protocol)) continue;
        return { imageUrl: url.href, imageSourceUrl: sourceUrl };
      } catch (_) {}
    }
    return {};
  }
}

const instance = new HealthImageExtractor();

module.exports = {
  extractHealthImage: instance.extractHealthImage.bind(instance),
};
