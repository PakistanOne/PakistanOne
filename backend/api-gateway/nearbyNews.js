const { Router } = require('express');

const places = new Map([
  ['abbottabad', ['Abbottabad', /\b(?:abbottabad|abbotabad)\b|ایبٹ آباد/i]],
  ['havelian', ['Havelian', /\bhavelian\b|حویلیاں/i]],
  ['mansehra', ['Mansehra', /\b(?:mansehra|mansera)\b|مانسہرہ/i]],
  ['haripur', ['Haripur', /\bharipur\b|ہری پور/i]],
]);
const categoryRules = [
  ['weather', /\b(weather|rain|rainfall|flood|flooding|monsoon|snow|heatwave|storm|landslide|meteorology)\b/i],
  ['traffic', /\b(traffic|road closure|road closed|highway|motorway|railway|commute|transport|diversion)\b/i],
  ['utilities', /\b(outage|load shedding|power cut|gas supply|electricity|water supply|sewerage)\b/i],
  ['education', /\b(education|school|university|college|exam|admission|scholarship)\w*\b/i],
  ['health', /\b(health|hospital|medical|dengue|vaccination|clinic|polio)\w*\b/i],
  ['safety', /\b(police|crime|rescue|fire|emergency|arrest|security|earthquake)\w*\b/i],
  ['public-services', /\b(government|municipal|public service|civic|nadra|administration)\w*\b/i],
];
const lookbackMs = 7 * 24 * 60 * 60 * 1000;
const publisherPaths = new Map([
  ['tribune.com.pk', /^\/story\/\d+(?:\/|$)/],
  ['dawn.com', /^\/news\/\d+(?:\/|$)/],
  ['thenews.com.pk', /^\/(?:print|latest)\/\d+(?:[-/]|$)/],
  ['app.com.pk', /^\/domestic\/[a-z0-9-]+\/?$/i],
]);

function parseArea(body) {
  if (!body || typeof body !== 'object') return null;
  if (body.area === 'all' || places.has(body.area)) return body.area;
  if (body.area !== undefined) return null;
  // Earlier builds posted coordinates. They receive the same four-city feed.
  const { lat, lng, radiusKm = 25 } = body;
  if (!Number.isFinite(lat) || !Number.isFinite(lng) || Math.abs(lat) > 90 ||
      Math.abs(lng) > 180 || ![10, 25, 50].includes(radiusKm)) return null;
  return 'all';
}

function link(value) {
  if (typeof value !== 'string') return '';
  try {
    const url = new URL(value);
    return ['https:', 'http:'].includes(url.protocol) && !url.username && !url.password ? url.href : '';
  } catch {
    return '';
  }
}

const entities = { amp: '&', lt: '<', gt: '>', quot: '"', apos: "'", nbsp: ' ' };

function decodeEntities(text) {
  return text.replace(/&(#x[\da-f]+|#\d+|[a-z]+);/gi, (match, entity) => {
    if (!entity.startsWith('#')) return Object.hasOwn(entities, entity) ? entities[entity] : match;
    const hex = entity[1].toLowerCase() === 'x';
    const code = Number.parseInt(entity.slice(hex ? 2 : 1), hex ? 16 : 10);
    return code > 0 && code <= 0x10FFFF ? String.fromCodePoint(code) : match;
  });
}

function headlineKey(text) {
  return text.toLowerCase().replace(/[^\p{L}\p{M}\p{N}]+/gu, ' ').trim();
}

function articlePreview(description, title, sourceName) {
  if (typeof description !== 'string') return '';
  const text = decodeEntities(description)
    .replace(/<(script|style)\b[^>]*>[\s\S]*?<\/\1\s*>/gi, '')
    .replace(/<(?:br\b[^>]*|\/?(?:p|div|li)\b[^>]*)>/gi, ' ')
    .replace(/<\/?[a-z][^>]*>/gi, '');
  const preview = decodeEntities(text).replace(/\s+/g, ' ').trim();
  const key = headlineKey(preview);
  if (!key || key === headlineKey(title) || key === headlineKey(`${title} ${sourceName || ''}`)) return '';
  const limit = 320;
  if (preview.length <= limit) return preview;
  const end = preview.lastIndexOf(' ', limit);
  return `${preview.slice(0, end > limit / 2 ? end : limit).trimEnd()}…`;
}

async function publisherPreview(article, fetchNews) {
  const url = new URL(article.url);
  // Feed links can point anywhere. Only fetch article pages on known publishers.
  const path = publisherPaths.get(url.hostname.replace(/^www\./, ''));
  if (url.protocol !== 'https:' || url.port || !path?.test(url.pathname)) return '';
  url.search = '';
  url.hash = '';
  const response = await fetchNews(url, {
    redirect: 'error', signal: AbortSignal.timeout(4000),
    headers: { Accept: 'text/html' },
  });
  if (!response.ok || !response.headers.get('content-type')?.includes('text/html') || !response.body) return '';

  const reader = response.body.getReader();
  const decoder = new TextDecoder();
  let html = '';
  let remaining = 256 * 1024;
  try {
    while (remaining > 0 && !/<\/article\s*>/i.test(html)) {
      const { done, value } = await reader.read();
      if (done) break;
      html += decoder.decode(value.subarray(0, remaining), { stream: true });
      remaining -= value.length;
    }
  } catch (_) {
    // The metadata already received can still provide a preview.
  } finally {
    await reader.cancel().catch(() => {});
  }
  const head = html.split(/<\/head\s*>/i, 1)[0];
  const summaries = new Map();
  for (const [tag] of head.matchAll(/<meta\b(?:"[^"]*"|'[^']*'|[^"'<>])*>/gi)) {
    const attributes = new Map([...tag.matchAll(/\b([\w:-]+)\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s>]+))/g)]
      .map(([, name, doubleQuoted, singleQuoted, bare]) => [name.toLowerCase(), doubleQuoted ?? singleQuoted ?? bare]));
    const name = (attributes.get('property') || attributes.get('name'))?.toLowerCase();
    if (name) summaries.set(name, attributes.get('content'));
  }
  for (const name of ['og:description', 'description', 'twitter:description']) {
    const summary = articlePreview(summaries.get(name), article.headline, article.source);
    if (summary) return summary;
  }
  const body = html.match(/<article\b[^>]*>([\s\S]*?)(?:<\/article\s*>|$)/i)?.[1] || '';
  for (const [, paragraph] of body.matchAll(/<p\b[^>]*>([\s\S]*?)<\/p\s*>/gi)) {
    const summary = articlePreview(paragraph, article.headline, article.source);
    if (summary.length >= 60) return summary;
  }
  return '';
}

function normalizeArticles(rows, provider, now) {
  const articles = [];
  for (const row of rows) {
    if (!row || typeof row.title !== 'string' || !row.title.trim()) continue;
    const fromApiTube = provider === 'apitube';
    const url = link(fromApiTube ? row.href : row.url);
    const indexedDate = /^\d{8}T\d{6}Z$/.test(row.seendate || '')
      ? row.seendate.replace(/^(\d{4})(\d{2})(\d{2})T(\d{2})(\d{2})(\d{2})Z$/, '$1-$2-$3T$4:$5:$6Z') : '';
    const date = Date.parse(row.published_at || indexedDate);
    if (!url || !Number.isFinite(date) || date < now - lookbackMs || date > now) continue;
    if (fromApiTube && row.nearest_location?.country?.toLowerCase() !== 'pk') continue;
    const source = row.sourceName || new URL(url).hostname.replace(/^www\./, '');
    const summary = articlePreview(row.description, row.title, source);
    const locality = fromApiTube ? row.nearest_location?.name || '' : `${row.title} ${summary}`;
    const matches = [...places].filter(([, [, pattern]]) => pattern.test(locality));
    if (!matches.length) continue;
    const topicText = [row.title, ...(Array.isArray(row.categories) ? row.categories.map(item => item?.name) : [])].join(' ');
    articles.push({
      url, headline: row.title.trim().slice(0, 350),
      summary,
      imageUrl: link(fromApiTube ? row.image : row.socialimage),
      category: categoryRules.find(([, pattern]) => pattern.test(topicText))?.[0] || 'local',
      source,
      timestamp: new Date(date).toISOString(), timeKind: row.published_at ? 'published' : 'indexed',
      place: matches.map(([, [name]]) => name).join(', '),
      areas: matches.map(([id]) => id),
    });
  }
  return articles;
}

function rssArticles(xml, { aggregator = false } = {}) {
  if (!/<rss\b/i.test(xml) || !/<channel\b/i.test(xml)) throw new Error('Invalid news feed');
  const read = (item, name) => {
    const value = (item.match(new RegExp(`<${name}(?:\\s[^>]*)?>([\\s\\S]*?)</${name}>`, 'i'))?.[1] || '').trim();
    return value.match(/^<!\[CDATA\[([\s\S]*?)\]\]>$/)?.[1] ?? decodeEntities(value);
  };
  return [...xml.matchAll(/<item\b[^>]*>([\s\S]*?)<\/item>/gi)].map(([, item]) => {
    const sourceName = read(item, 'source');
    const title = read(item, 'title');
    const suffix = ` - ${sourceName}`;
    const description = read(item, 'description') || read(item, 'content:encoded');
    return {
      title: sourceName && title.endsWith(suffix) ? title.slice(0, -suffix.length) : title,
      url: read(item, 'link'), published_at: read(item, 'pubDate'), sourceName,
      description: aggregator && /<(?:ol|ul)\b/i.test(decodeEntities(description)) ? '' : description,
    };
  });
}

function deduplicate(articles) {
  const urls = new Set();
  const headlines = new Set();
  const withPreview = articles.filter(article => article.summary);
  const headlineOnly = articles.filter(article => !article.summary);
  return [...withPreview, ...headlineOnly].filter(article => {
    const key = new URL(article.url);
    key.hash = '';
    for (const parameter of [...key.searchParams.keys()]) {
      if (parameter.startsWith('utm_')) key.searchParams.delete(parameter);
    }
    const headline = headlineKey(article.headline);
    if (urls.has(key.href) || headlines.has(headline)) return false;
    urls.add(key.href);
    headlines.add(headline);
    return true;
  });
}

function createNewsRouter({ fetchNews = fetch, getKey = () => process.env.APITUBE_API_KEY } = {}) {
  const router = Router();
  let cached;
  let pending;
  let lastRefresh = null;

  async function fetchFeed(base, params, headers, rss = false) {
    const url = new URL(base);
    url.search = new URLSearchParams(params);
    const response = await fetchNews(url, {
      headers, signal: AbortSignal.timeout(6500), redirect: headers ? 'error' : 'follow',
    });
    if (!response.ok) throw new Error('News provider unavailable');
    return rss
      ? rssArticles(await response.text(), { aggregator: url.hostname === 'news.google.com' })
      : response.json();
  }

  async function load() {
    const now = Date.now();
    const apiKey = getKey()?.trim();
    const names = [...places.values()].map(([name]) => `"${name}"`).join(' OR ');
    const feeds = [
      fetchFeed('https://tribune.com.pk/feed/khyber-pakhtunkhwa', {}, undefined, true)
        .then(rows => normalizeArticles(rows, 'rss', now)),
      fetchFeed('https://www.dawn.com/feeds/pakistan', {}, undefined, true)
        .then(rows => normalizeArticles(rows, 'rss', now)),
      fetchFeed('https://api.gdeltproject.org/api/v2/doc/doc', {
        query: `(${names}) sourcecountry:pakistan`, mode: 'ArtList', format: 'json',
        maxrecords: 100, timespan: '7d', sort: 'DateDesc',
      }).then(data => {
        if (!Array.isArray(data.articles)) throw new Error('Invalid GDELT response');
        return normalizeArticles(data.articles, 'gdelt', now);
      }),
      // Give Havelian its own search as smaller towns can be crowded out of the regional feed.
      ...[names, 'Havelian OR حویلیاں'].map(terms => fetchFeed('https://news.google.com/rss/search', {
        q: `(${terms}) when:7d`, hl: 'en-PK', gl: 'PK', ceid: 'PK:en',
      }, undefined, true).then(rows => normalizeArticles(rows, 'rss', now))),
    ];
    if (apiKey) {
      feeds.push(fetchFeed('https://api.apitube.io/v1/news/local', {
        lat: 34.17, lng: 73.22, radius: 50, sort: 'published_at', per_page: 50,
        'published_at.start': new Date(now - lookbackMs).toISOString(),
      }, { 'X-API-Key': apiKey }).then(data => {
        if (!Array.isArray(data.results)) throw new Error('Invalid APITube response');
        return normalizeArticles(data.results, 'apitube', now);
      }));
    }
    const results = await Promise.allSettled(feeds);
    const reachable = results.filter(result => result.status === 'fulfilled');
    if (!reachable.length) throw new Error('News sources unavailable');
    const fresh = reachable.flatMap(result => result.value);
    const saved = cached?.articles.filter(article => Date.parse(article.timestamp) >= now - lookbackMs) || [];
    const articles = deduplicate([...fresh, ...saved]).sort((a, b) => b.timestamp.localeCompare(a.timestamp));
    cached = { articles, previews: new Map(), expiresAt: Date.now() + (reachable.length === feeds.length ? 10 : 2) * 60000 };
    return articles;
  }

  router.post('/', async (req, res) => {
    const area = parseArea(req.body);
    res.set('Cache-Control', 'no-store');
    if (!area) return res.status(400).json({ message: 'Select Abbottabad, Havelian, Mansehra, Haripur, or all areas.' });
    const forArea = articles => articles.filter(article => area === 'all' || article.areas.includes(area));
    try {
      const now = Date.now();
      const refresh = req.body.refresh === true && (lastRefresh === null || now - lastRefresh >= 30000);
      if (!pending && !refresh && cached?.expiresAt > now) {
        return res.json({ articles: forArea(cached.articles) });
      }
      if (!pending) {
        lastRefresh = now;
        pending = load().finally(() => { pending = undefined; });
      }
      return res.json({ articles: forArea(await pending) });
    } catch {
      const saved = forArea(cached?.articles.filter(article => Date.parse(article.timestamp) >= Date.now() - lookbackMs) || []);
      if (saved.length) return res.json({ articles: saved, stale: true });
      return res.status(503).json({ code: 'NEWS_SOURCES_UNAVAILABLE', message: 'Local news sources could not be reached.' });
    }
  });

  router.post('/preview', async (req, res) => {
    const feed = cached;
    const article = feed?.articles.find(item => item.url === req.body?.url);
    if (!article || Date.parse(article.timestamp) < Date.now() - lookbackMs) {
      return res.status(404).json({ summary: '' });
    }
    if (!feed.previews.has(article.url)) {
      feed.previews.set(article.url, publisherPreview(article, fetchNews).catch(() => ''));
    }
    return res.json({ summary: (await feed.previews.get(article.url)) || article.summary });
  });
  return router;
}

module.exports = { createNewsRouter, normalizeArticles, parseArea };
