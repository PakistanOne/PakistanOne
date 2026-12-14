const assert = require('node:assert/strict');
const { test } = require('node:test');
const { createNewsRouter } = require('../src/routes/newsRoutes');
const { normalizeArticles, parseArea } = require('../src/services/nearbyNews');

const area = { lat: 34.17, lng: 73.22, radiusKm: 25 };

class NewsRouteTestClient {
  post(router, body, path = '/') {
    return new Promise((resolve, reject) => {
      const response = { code: 200, set() {}, status(code) { this.code = code; return this; },
        json(data) { resolve({ code: this.code, data }); return this; }, };
      router.handle({ method: 'POST', url: path, headers: {}, body }, response,
        error => reject(error || new Error('Route did not handle the request')));
    });
  }
}

const newsRouteTestClient = new NewsRouteTestClient();
const post = newsRouteTestClient.post.bind(newsRouteTestClient);

test('area filters accept only the four supported cities and all areas', () => {
  for (const city of ['all', 'abbottabad', 'havelian', 'mansehra', 'haripur']) {
    assert.equal(parseArea({ area: city }), city);
  }
  assert.equal(parseArea({ area: 'islamabad' }), null);
  assert.equal(parseArea({ lat: 34.1688, lng: 73.2215 }), 'all');
  assert.equal(parseArea({ ...area, radiusKm: 10000 }), null);
  assert.equal(parseArea({ ...area, lng: '73.22' }), null);
  assert.equal(parseArea({ ...area, lat: Infinity }), null);
});

test('geocoded stories require a supported locality and recent publication date', () => {
  const now = Date.parse('2026-12-08T12:00:00Z');
  const story = (name, distance, extras = {}) => ({
    title: name, href: `https://example.com/${distance}`, published_at: new Date(now - 1000).toISOString(),
    nearest_location: { name: 'Abbottabad', country: 'pk' }, distance_km: distance, ...extras,
  });
  const results = normalizeArticles([
    story('School admissions open', 4.2), story('Road closure announced', 2.34),
    story('Storm near Islamabad', 26, { nearest_location: { name: 'Islamabad', country: 'pk' } }),
    story('Outdated story', 1, { published_at: '2026-11-30' }),
  ], 'apitube', now);
  assert.deepEqual(results.map(item => item.category), ['education', 'traffic']);
  assert.ok(results.every(item => item.place === 'Abbottabad'));
});

test('RSS supplies local stories when the index is down and supports all four cities', async () => {
  const date = new Date(Date.now() - 60000).toUTCString();
  const urls = [];
  const router = createNewsRouter({ getKey: () => '', fetchNews: async url => {
    urls.push(url);
    if (url.hostname !== 'news.google.com') return { ok: false };
    const items = ['Abbottabad', 'Havelian', 'Mansehra', 'Haripur', 'Karak'].map(place =>
      `<item><title>Rain in ${place} - Example</title><link>https://example.com/${place}</link><source>Example</source><pubDate>${date}</pubDate></item>`);
    return { ok: true, text: async () => `<rss><channel>${items.join('')}</channel></rss>` };
  } });
  const result = await post(router, { area: 'all' });
  assert.equal(result.code, 200);
  assert.deepEqual(result.data.articles.map(story => story.place), ['Abbottabad', 'Havelian', 'Mansehra', 'Haripur']);
  assert.equal(result.data.articles[0].headline, 'Rain in Abbottabad');
  assert.equal(result.data.articles[0].timeKind, 'published');
  assert.match(urls.find(url => url.hostname === 'news.google.com').searchParams.get('q'), /Abbottabad/);
  const city = await post(router, { area: 'haripur' });
  assert.deepEqual(city.data.articles.map(story => story.place), ['Haripur']);
  assert.equal(urls.length, 5);
});

test('key stays in the upstream header and errors return a gateway status', async () => {
  const requests = [];
  const router = createNewsRouter({ getKey: () => 'test-key', fetchNews: async (url, options) => {
    requests.push({ url, options });
    return { ok: false };
  } });
  const result = await post(router, area);
  assert.equal(result.code, 503);
  const keyed = requests.find(request => request.url.hostname === 'api.apitube.io');
  assert.equal(keyed.options.headers['X-API-Key'], 'test-key');
  assert.equal(keyed.url.search.includes('test-key'), false);
  assert.ok(requests.filter(request => request !== keyed).every(request => !request.options.headers));
  assert.equal((await post(router, { radiusKm: 25 })).code, 400);
});

test('publisher descriptions make readable previews and headline-only duplicates do not hide them', async () => {
  const now = new Date(Date.now() - 60000);
  const title = 'Road work announced in Abbottabad';
  const router = createNewsRouter({ getKey: () => '', fetchNews: async url => {
    if (url.hostname === 'api.gdeltproject.org') {
      return { ok: true, json: async () => ({ articles: [] }) };
    }
    const publisher = url.hostname === 'tribune.com.pk';
    const items = publisher
      ? `<item><title>${title}</title><link>https://tribune.com.pk/story/1</link><source>Example</source><pubDate>${now.toUTCString()}</pubDate><description><![CDATA[<p>Crews will repair two bridges.</p><p>Work starts at 8 a.m. &amp; ends at noon.</p>]]></description></item>`
      : `<item><title>${title} - Example</title><link>https://news.google.com/1</link><source>Example</source><pubDate>${now.toUTCString()}</pubDate><description>&lt;a&gt;${title}&lt;/a&gt; Example</description></item>
         <item><title>Rain in Haripur - Example</title><link>https://news.google.com/2</link><source>Example</source><pubDate>${now.toUTCString()}</pubDate><description>Rain in Haripur Example</description></item>`;
    return { ok: true, text: async () => `<rss><channel>${items}</channel></rss>` };
  } });
  const { data } = await post(router, { area: 'all' });
  assert.equal(data.articles.length, 2);
  const story = data.articles.find(article => article.place === 'Abbottabad');
  assert.equal(story.summary, 'Crews will repair two bridges. Work starts at 8 a.m. & ends at noon.');
  assert.equal(story.url, 'https://tribune.com.pk/story/1');
  assert.equal(data.articles.find(article => article.place === 'Haripur').summary, '');
});

test('loads a preview from known publisher pages, shares it, and skips other URLs', async () => {
  const requests = [];
  const date = new Date(Date.now() - 60000).toISOString();
  const urls = ['https://www.dawn.com/news/12345?utm_source=rss', 'https://example.com/news/934', 'https://www.dawn.com/news/34567'];
  const router = createNewsRouter({ getKey: () => '', fetchNews: async (url, options) => {
    if (url.hostname === 'api.gdeltproject.org') {
      return { ok: true, json: async () => ({ articles: urls.map((url, index) => ({
        title: ['Road works in Abbottabad', 'Rain in Haripur', 'School opens in Havelian'][index], url, published_at: date,
      })) }) };
    }
    if (url.pathname.startsWith('/news/')) {
      requests.push([url.href, options.redirect]);
      const html = url.pathname.endsWith('/34567')
        ? '<head><meta name="description" content="School opens in Havelian"></head><body><article><p>A new public school opened on Monday and will start accepting applications this week.</p></article></body>'
        : '<head><meta content="Road works in Abbottabad" property="og:description"><meta name="description" content="Bridge repairs start Monday &amp; traffic will divert."></head>';
      return new Response(html, {
        headers: { 'Content-Type': 'text/html; charset=utf-8' },
      });
    }
    return { ok: false };
  } });
  assert.equal((await post(router, { area: 'all' })).data.articles.length, 3);
  const get = url => post(router, { url }, '/preview');
  const results = await Promise.all([get(urls[0]), get(urls[0])]);
  assert.ok(results.every(({ data }) => data.summary === 'Bridge repairs start Monday & traffic will divert.'));
  assert.equal((await get(urls[1])).data.summary, '');
  assert.match((await get(urls[2])).data.summary, /will start accepting applications/);
  assert.equal((await get('https://www.dawn.com/news/99999')).code, 404);
  assert.deepEqual(requests, [
    ['https://www.dawn.com/news/12345', 'error'], ['https://www.dawn.com/news/34567', 'error'],
  ]);
});

test('opening the feed refreshes after 30 seconds and shares concurrent requests', async t => {
  t.mock.timers.enable({ apis: ['Date'], now: Date.now() });
  let refreshes = 0;
  const router = createNewsRouter({ getKey: () => '', fetchNews: async url => {
    if (url.hostname !== 'api.gdeltproject.org') return { ok: false };
    refreshes++;
    return { ok: true, json: async () => ({ articles: [] }) };
  } });
  const openFeed = () => post(router, { area: 'all', refresh: true });
  await openFeed();
  await openFeed();
  assert.equal(refreshes, 1);
  t.mock.timers.tick(30000);
  await Promise.all([openFeed(), openFeed()]);
  assert.equal(refreshes, 2);
});
