const axios = require('axios');
const cheerio = require('cheerio');
const {
  extractEducationData
} = require('./regex/regexExtractor');
const {
  validateExtractedData
} = require('./regex/extractionValidator');

class GenericWebsiteCrawler {
  extractEducationData = extractEducationData;
  validateExtractedData = validateExtractedData;
  // GENERIC EDUCATION WEBSITE CRAWLER
  //
  // PURPOSE:
  //
  // Use ONE generic crawler for institutes that do not
  // have a dedicated scraper.
  //
  // Supports:
  //
  // Homepage
  //    ↓
  // First-level relevant pages
  //    ↓
  // Selected second-level pages
  //    ↓
  // Regex extraction
  //    ↓
  // Validation
  //
  // IMPORTANT:
  //
  // THIS FILE DOES NOT UPDATE MONGODB.
  // SETTINGS
  CURRENT_YEAR = new Date().getFullYear();
  // Total number of successful pages allowed,
  // including homepage.
  MAX_TOTAL_PAGES = 8;
  // Maximum first-level pages successfully crawled.
  MAX_FIRST_LEVEL_PAGES = 5;
  // Maximum second-level pages successfully crawled.
  MAX_SECOND_LEVEL_PAGES = 2;
  // Maximum detail pages followed from useful
  // second-level listing/announcement pages.
  MAX_DETAIL_PAGES = 2;
  // Minimum visible text required for a page
  // to count as useful.
  MIN_PAGE_TEXT_LENGTH = 100;
  MAX_LINKS_TO_LOG = 10;
  // RELEVANT KEYWORDS
  RELEVANT_KEYWORDS = [
    'admission',
    'admissions',

    'apply',
    'application',

    'deadline',
    'last date',

    'entry test',
    'test',
    'interview',

    'fee',
    'fees',

    'program',
    'programs',
    'programme',
    'programmes',

    'scholarship',
    'scholarships',

    'financial aid',
    'financial-aid',

    'merit',
    'eligibility',

    'announcement',
    'announcements',

    'news'
  ];
  // SECOND-LEVEL HIGH-VALUE KEYWORDS
  //
  // We don't follow every link from every page.
  //
  // Second-level crawling is intentionally stricter.
  //
  // Example:
  //
  // Announcements
  //      ↓
  // Admissions Fall Semester 2026
  //
  SECOND_LEVEL_KEYWORDS = [
    'admission',
    'admissions',

    'announcement',
    'announcements',

    'apply',
    'application',

    'deadline',
    'last date',

    'entry test',
    'test',
    'interview',

    'scholarship',
    'scholarships',

    'fee',
    'fees'
  ];
  // DETAIL-PAGE HIGH-VALUE KEYWORDS
  //
  // Used only for links discovered inside already
  // selected second-level pages.
  //
  // Example:
  //
  // /announcements
  //      ↓
  // Admission Fall 2026
  //
  // This keeps depth 3 controlled instead of
  // allowing unrestricted website crawling.
  DETAIL_PAGE_KEYWORDS = [
    'admission',
    'admissions',
    'apply',
    'application',
    'deadline',
    'last date',
    'entry test',
    'test',
    'interview',
    'scholarship',
    'scholarships',
    'fee',
    'fees'
  ];
  // JUNK URL PATTERNS
  JUNK_URL_PATTERNS = [
    '/cdn-cgi/',
    'email-protection',

    'javascript:',

    'blog-details.html',
    'service-details.html',

    '/wp-admin/',
    '/wp-login',

    '/login',
    '/logout',
    '/register',

    '/privacy',
    'privacy-policy',

    '/terms',

    '/contact',
    '/contact-us',

    'facebook.com',
    'instagram.com',
    'twitter.com',
    'x.com',
    'linkedin.com',
    'youtube.com'
  ];
  // NON-HTML FILE EXTENSIONS
  NON_HTML_EXTENSIONS = [
    '.jpg',
    '.jpeg',
    '.png',
    '.gif',
    '.webp',
    '.svg',
  '.pdf',
    '.zip',
    '.rar',

    '.doc',
    '.docx',

    '.xls',
    '.xlsx',

    '.ppt',
    '.pptx',

    '.mp3',
    '.mp4'
  ];

  // FETCH HTML
  async fetchWebsiteHtml(url) {
    if (
      !url ||
      typeof url !== 'string'
    ) {
      throw new Error(
        'A valid website URL is required.'
      );
    }

    const response =
      await axios.get(
        url,
        {
          timeout: 15000,

          maxRedirects: 5,

          headers: {
            'User-Agent':
              'Mozilla/5.0 EducationCrawler/1.0',

            'Accept':
              'text/html,application/xhtml+xml'
          },

          validateStatus: (status) => {
            return (
              status >= 200 &&
              status < 400
            );
          }
        }
      );

    return response.data;
  }

  // HTML → CLEAN TEXT
  convertHtmlToText(html) {
    if (
      !html ||
      typeof html !== 'string'
    ) {
      return '';
    }

    const $ =
      cheerio.load(html);


    // Remove elements that normally do not contain
    // useful visible educational information.

    $('script').remove();
    $('style').remove();
    $('noscript').remove();
    $('svg').remove();


    // Add line breaks so regex gets more natural text.

    $(
      'p, div, section, article, li, tr, h1, h2, h3, h4, h5, h6, br'
    ).each(
      (index, element) => {
        $(element).prepend('\n');
        $(element).append('\n');
      }
    );


    const text =
      $('body').text();


    return text
      .replace(/\r/g, '')
      .replace(/[ \t]+/g, ' ')
      .replace(/\n[ \t]+/g, '\n')
      .replace(/[ \t]+\n/g, '\n')
      .replace(/\n{3,}/g, '\n\n')
      .trim();
  }

  // NORMALIZE URL
  normalizeUrl(url) {
    try {
      const parsed =
        new URL(url);

      parsed.hash = '';

      let normalized =
        parsed.toString();


      // Remove trailing slash except homepage.

      if (
        parsed.pathname !== '/' &&
        normalized.endsWith('/')
      ) {
        normalized =
          normalized.slice(
            0,
            -1
          );
      }

      return normalized;

    } catch (error) {
      return '';
    }
  }

  // URL KEY
  //
  // Used to compare URLs consistently.
  getUrlKey(url) {
    const normalized =
      this.normalizeUrl(url);

    if (!normalized) {
      return '';
    }

    return normalized.toLowerCase();
  }

  // SAME URL?
  urlsAreSame(firstUrl, secondUrl) {
    const first =
      this.getUrlKey(firstUrl);

    const second =
      this.getUrlKey(secondUrl);

    if (
      !first ||
      !second
    ) {
      return false;
    }

    return first === second;
  }

  // CHECK NON-HTML FILE
  isNonHtmlFile(url) {
    if (!url) {
      return true;
    }

    let pathname;

    try {
      pathname =
        new URL(url)
          .pathname
          .toLowerCase();
    } catch (error) {
      return true;
    }

    return this.NON_HTML_EXTENSIONS.some(
      (extension) =>
        pathname.endsWith(extension)
    );
  }

  // JUNK URL?
  isJunkUrl(url) {
    if (
      !url ||
      typeof url !== 'string'
    ) {
      return true;
    }

    const lowerUrl =
      url.toLowerCase();


    if (
      this.JUNK_URL_PATTERNS.some(
        (pattern) =>
          lowerUrl.includes(
            pattern.toLowerCase()
          )
      )
    ) {
      return true;
    }


    if (
      this.isNonHtmlFile(url)
    ) {
      return true;
    }


    return false;
  }

  // EXTRACT YEARS
  extractYearsFromLink(linkText, href) {
    const combinedText =
      `${linkText || ''} ${href || ''}`;

    const matches =
      combinedText.match(
        /\b20\d{2}\b/g
      );

    if (!matches) {
      return [];
    }

    return [
      ...new Set(
        matches.map(
          (year) =>
            Number(year)
        )
      )
    ];
  }

  // STALE LINK?
  //
  // Current year = 2026:
  //
  // Fall 2026 → allowed
  // Fall 2027 → allowed
  // Fall 2025 → stale
  //
  // Links with no year are not automatically stale.
  isStaleLink(linkText, href) {
    const years =
      this.extractYearsFromLink(
        linkText,
        href
      );


    if (
      years.length === 0
    ) {
      return false;
    }


    const hasCurrentOrFutureYear =
      years.some(
        (year) =>
          year >= this.CURRENT_YEAR
      );


    return !hasCurrentOrFutureYear;
  }

  // CONTAINS RELEVANT KEYWORD?
  containsKeyword(linkText, href, keywords) {
    const combined =
      `${linkText || ''} ${href || ''}`
        .toLowerCase();


    return keywords.some(
      (keyword) =>
        combined.includes(
          keyword.toLowerCase()
        )
    );
  }

  // SCORE LINK
  scoreLink(linkText, href, depth = 1) {
    const text =
      `${linkText || ''} ${href || ''}`
        .toLowerCase();

    let score = 0;


    // ------------------------------------------------
    // ADMISSIONS
    // ------------------------------------------------

    if (
      text.includes('admission')
    ) {
      score += 50;
    }

    if (
      text.includes('apply')
    ) {
      score += 35;
    }

    if (
      text.includes('application')
    ) {
      score += 30;
    }


    // ------------------------------------------------
    // DEADLINES
    // ------------------------------------------------

    if (
      text.includes('deadline')
    ) {
      score += 35;
    }

    if (
      text.includes('last date')
    ) {
      score += 35;
    }


    // ------------------------------------------------
    // TEST / INTERVIEW
    // ------------------------------------------------

    if (
      text.includes('entry test')
    ) {
      score += 30;
    }

    if (
      text.includes('interview')
    ) {
      score += 20;
    }


    // ------------------------------------------------
    // SCHOLARSHIPS
    // ------------------------------------------------

    if (
      text.includes('scholarship')
    ) {
      score += 30;
    }

    if (
      text.includes('financial aid') ||
      text.includes('financial-aid')
    ) {
      score += 25;
    }


    // ------------------------------------------------
    // FEES
    // ------------------------------------------------

    if (
      text.includes('fee')
    ) {
      score += 25;
    }


    // ------------------------------------------------
    // PROGRAMS
    // ------------------------------------------------

    if (
      text.includes('program') ||
      text.includes('programme')
    ) {
      score += 15;
    }


    // ------------------------------------------------
    // ELIGIBILITY
    // ------------------------------------------------

    if (
      text.includes('eligibility')
    ) {
      score += 20;
    }


    // ------------------------------------------------
    // MERIT
    // ------------------------------------------------

    if (
      text.includes('merit')
    ) {
      score += 15;
    }


    // ------------------------------------------------
    // ANNOUNCEMENTS
    // ------------------------------------------------

    if (
      text.includes('announcement')
    ) {
      score += 80;
    }


    // ------------------------------------------------
    // NEWS
    // ------------------------------------------------

    if (
      text.includes('news')
    ) {
      score += 10;
    }


    // ------------------------------------------------
    // CURRENT / FUTURE YEAR
    // ------------------------------------------------

    const years =
      this.extractYearsFromLink(
        linkText,
        href
      );


    if (
      years.includes(
        this.CURRENT_YEAR
      )
    ) {
      score += 100;
    }


    if (
      years.some(
        (year) =>
          year > this.CURRENT_YEAR
      )
    ) {
      score += 80;
    }


    // ------------------------------------------------
    // SECOND-LEVEL BONUS
    // ------------------------------------------------
    //
    // A specific admission announcement containing
    // the current year is extremely useful.
    // ------------------------------------------------

   if (
    depth === 2 &&
    text.includes('admission')
  ) {
    score += 30;
  }


  // ------------------------------------------------
  // SECOND-LEVEL LOW-VALUE PAGE PENALTY
  // ------------------------------------------------
  //
  // Some university websites generate hundreds of
  // individual merit/program pages.
  //
  // Example:
  //
  // /merits-by-program/13
  // /merits-by-program/14
  // /dpt-merit/25
  //
  // These pages should not be preferred over useful
  // admission announcements and deadline pages.
  // ------------------------------------------------

  if (
    depth === 2 &&
    (
      href.includes('/merits-by-program/') ||
      href.includes('/dpt-merit/') ||
      href.includes('/program/')
    )
  ) {
    score -= 100;
  }



  // ------------------------------------------------
  // DETAIL-PAGE BONUS
  // ------------------------------------------------
  //
  // At depth 3 we are looking for specific current
  // admission-related detail pages.
  //
  // Current-year admission pages should therefore
  // receive the strongest preference.
  // ------------------------------------------------

  if (
    depth === 3 &&
    text.includes('admission')
  ) {
    score += 50;
  }

  if (
    depth === 3 &&
    years.includes(this.CURRENT_YEAR)
  ) {
    score += 50;
  }
  return score;
  }

  // BUILD LINK OBJECT
  buildLinkObject({
    href,
    linkText,
    pageUrl,
    rootHostname,
    depth
  }) {

    if (!href) {
      return null;
    }


    const lowerHref =
      href
        .trim()
        .toLowerCase();


    // ------------------------------------------------
    // IGNORE NON-PAGE HREFS
    // ------------------------------------------------

    if (
      lowerHref.startsWith('#') ||
      lowerHref.startsWith('mailto:') ||
      lowerHref.startsWith('tel:') ||
      lowerHref.startsWith('javascript:')
    ) {
      return null;
    }


    // ------------------------------------------------
    // ABSOLUTE URL
    // ------------------------------------------------

    let absoluteUrl;

    try {
      absoluteUrl =
        new URL(
          href,
          pageUrl
        );
    } catch (error) {
      return null;
    }


    // ------------------------------------------------
    // HTTP / HTTPS ONLY
    // ------------------------------------------------

    if (
      absoluteUrl.protocol !== 'http:' &&
      absoluteUrl.protocol !== 'https:'
    ) {
      return null;
    }


    // ------------------------------------------------
    // SAME DOMAIN ONLY
    // ------------------------------------------------

    if (
      absoluteUrl.hostname !==
      rootHostname
    ) {
      return null;
    }


    absoluteUrl.hash = '';


    const cleanUrl =
      this.normalizeUrl(
        absoluteUrl.toString()
      );


    if (!cleanUrl) {
      return null;
    }


    // ------------------------------------------------
    // JUNK
    // ------------------------------------------------

    if (
      this.isJunkUrl(cleanUrl)
    ) {
      return {
        rejected: true,
        rejectionReason: 'junk',
        url: cleanUrl
      };
    }


    // ------------------------------------------------
    // STALE
    // ------------------------------------------------

    if (
      this.isStaleLink(
        linkText,
        cleanUrl
      )
    ) {
      return {
        rejected: true,
        rejectionReason: 'stale',
        url: cleanUrl
      };
    }


    // ------------------------------------------------
    // RELEVANCE
    // ------------------------------------------------

    let keywords = this.RELEVANT_KEYWORDS;

  if (depth === 2) {
    keywords = this.SECOND_LEVEL_KEYWORDS;
  }

  if (depth === 3) {
    keywords = this.DETAIL_PAGE_KEYWORDS;
  }


    if (
      !this.containsKeyword(
        linkText,
        cleanUrl,
        keywords
      )
    ) {
      return null;
    }


    return {
      rejected: false,

      url:
        cleanUrl,

      linkText:
        (linkText || '')
          .replace(/\s+/g, ' ')
          .trim(),

      score:
        this.scoreLink(
          linkText,
          cleanUrl,
          depth
        ),

      depth
    };
  }

  // DISCOVER LINKS
  discoverRelevantLinks(html, pageUrl, rootUrl, depth = 1) {

    if (
      !html ||
      !pageUrl ||
      !rootUrl
    ) {
      return [];
    }


    const $ =
      cheerio.load(html);


    let root;

    try {
      root =
        new URL(rootUrl);
    } catch (error) {
      return [];
    }


    const discovered =
      [];


    $('a[href]').each(
      (index, element) => {

        const href =
          $(element)
            .attr('href');


        const linkText =
          $(element)
            .text()
            .trim();


        const link =
          this.buildLinkObject({
            href,
            linkText,
            pageUrl,
            rootHostname:
              root.hostname,
            depth
          });


        if (!link) {
          return;
        }


        if (link.rejected) {

          if (
            link.rejectionReason ===
            'junk'
          ) {
            console.log(
              `[GENERIC CRAWLER] Ignoring junk page: ${link.url}`
            );
          }


          if (
            link.rejectionReason ===
            'stale'
          ) {
            console.log(
              `[GENERIC CRAWLER] Ignoring stale page: ${link.url}`
            );
          }


          return;
        }


        discovered.push(link);
      }
    );


    // ------------------------------------------------
    // REMOVE DUPLICATES
    // ------------------------------------------------

    const unique =
      new Map();


    discovered.forEach(
      (link) => {

        const key =
          this.getUrlKey(
            link.url
          );


        if (!key) {
          return;
        }


        const existing =
          unique.get(key);


        if (
          !existing ||
          link.score >
            existing.score
        ) {
          unique.set(
            key,
            link
          );
        }
      }
    );


    // ------------------------------------------------
    // SORT
    // ------------------------------------------------

    return Array.from(
      unique.values()
    ).sort(
      (a, b) =>
        b.score - a.score
    );
  }

  // MERGE EXTRACTED DATA
  //
  // Higher-priority / earlier values are preserved.
  //
  // We do not blindly overwrite an extracted value
  // just because another page produced another value.
  mergeExtractedData(currentData, newData) {

    const merged = {
      ...currentData
    };


    if (
      !newData ||
      typeof newData !== 'object'
    ) {
      return merged;
    }


    Object.entries(
      newData
    ).forEach(
      ([key, value]) => {

        const hasNewValue =
          value !== undefined &&
          value !== null &&
          value !== '';


        const existingValue =
          merged[key];


        const existingMissing =
          existingValue === undefined ||
          existingValue === null ||
          existingValue === '';


        if (
          hasNewValue &&
          existingMissing
        ) {
          merged[key] =
            value;
        }
      }
    );


    return merged;
  }

  // CRAWL ONE PAGE
  async crawlSinglePage(url) {

    console.log(
      `[GENERIC CRAWLER] Visiting: ${url}`
    );


    const html =
      await this.fetchWebsiteHtml(
        url
      );


    const websiteText =
      this.convertHtmlToText(
        html
      );


    console.log(
      `[GENERIC CRAWLER] Extracted ${websiteText.length} characters of text.`
    );


    const rawExtractedData =
      this.extractEducationData(
        websiteText
      );


    const validatedData =
      this.validateExtractedData(
        rawExtractedData
      );


    return {
      url,
      html,
      websiteText,
      rawExtractedData,
      validatedData
    };
  }

  // MAIN CRAWLER
  async crawlWebsite(startUrl) {

    if (
      !startUrl ||
      typeof startUrl !== 'string'
    ) {
      throw new Error(
        'A valid website URL is required.'
      );
    }


    console.log(
      '\n[GENERIC CRAWLER] Starting website crawl.'
    );

    console.log(
      `[GENERIC CRAWLER] Start URL: ${startUrl}`
    );

    console.log(
      `[GENERIC CRAWLER] Current year: ${this.CURRENT_YEAR}`
    );


    // ------------------------------------------------
    // TRACKING
    // ------------------------------------------------

    const visitedUrls =
      new Set();


    const crawledPages =
      [];


    const firstLevelSuccessfulPages =
      [];


    const secondLevelSuccessfulPages =
      [];
      const detailSuccessfulPages =
    [];


    let combinedRawData = {};

    let combinedValidatedData = {};


    // ==================================================
    // HELPER: RECORD SUCCESSFUL PAGE
    // ==================================================

    const recordSuccessfulPage = (
      page,
      depth
    ) => {

      const key =
        this.getUrlKey(
          page.url
        );


      if (key) {
        visitedUrls.add(key);
      }


      crawledPages.push({
        url:
          page.url,

        depth
      });


      combinedRawData =
        this.mergeExtractedData(
          combinedRawData,
          page.rawExtractedData
        );


      combinedValidatedData =
        this.mergeExtractedData(
          combinedValidatedData,
          page.validatedData
        );
    };


    try {

      // ==================================================
      // STEP 1 — HOMEPAGE
      // ==================================================

      const homePage =
        await this.crawlSinglePage(
          startUrl
        );


      recordSuccessfulPage(
        homePage,
        0
      );


      // ==================================================
      // STEP 2 — DISCOVER FIRST-LEVEL LINKS
      // ==================================================

      const firstLevelLinks =
        this.discoverRelevantLinks(
          homePage.html,
          startUrl,
          startUrl,
          1
        )
        .filter(
          (link) =>
            !this.urlsAreSame(
              link.url,
              startUrl
            )
        );


      console.log(
        `[GENERIC CRAWLER] First-level relevant links discovered: ${firstLevelLinks.length}`
      );


      if (
        firstLevelLinks.length > 0
      ) {

        console.log(
          '[GENERIC CRAWLER] First-level link priority:'
        );


        firstLevelLinks
    .slice(0, this.MAX_LINKS_TO_LOG)
    .forEach(
      (link, index) => {
        console.log(
          `${index + 1}. Score ${link.score} -> ${link.url}`
        );
      }
    );

  if (
    firstLevelLinks.length >
    this.MAX_LINKS_TO_LOG
  ) {
    console.log(
      `... ${firstLevelLinks.length - this.MAX_LINKS_TO_LOG} more links hidden from log.`
    );
  }
      }


      // ==================================================
      // STEP 3 — CRAWL FIRST LEVEL
      // ==================================================

      let firstLevelAttempted = 0;


      for (
        const link of firstLevelLinks
      ) {

        if (
          firstLevelSuccessfulPages.length >=
          this.MAX_FIRST_LEVEL_PAGES
        ) {
          break;
        }


        if (
          crawledPages.length >=
          this.MAX_TOTAL_PAGES
        ) {
          break;
        }


        const key =
          this.getUrlKey(
            link.url
          );


        if (
          !key ||
          visitedUrls.has(key)
        ) {
          continue;
        }


        // Mark attempted so duplicate candidates
        // don't repeatedly hit the same failed URL.

        visitedUrls.add(key);

        firstLevelAttempted += 1;


        try {

          const page =
            await this.crawlSinglePage(
              link.url
            );


          if (
            !page.websiteText ||
            page.websiteText.length <
              this.MIN_PAGE_TEXT_LENGTH
          ) {

            console.log(
              `[GENERIC CRAWLER] Skipped page because it contains too little useful text: ${link.url}`
            );

            continue;
          }


          firstLevelSuccessfulPages.push(
            page
          );


          recordSuccessfulPage(
            page,
            1
          );


        } catch (error) {

          console.log(
            `[GENERIC CRAWLER] Skipped page: ${link.url}`
          );

          console.log(
            `[GENERIC CRAWLER] Reason: ${error.message}`
          );

        }
      }


      // ==================================================
      // STEP 4 — DISCOVER SECOND-LEVEL LINKS
      // ==================================================
      //
      // Search inside the useful first-level pages.
      //
      // Example:
      //
      // /announcements
      //      ↓
      // /announcements/20
      //
      // ==================================================

      let secondLevelCandidates = [];


      for (
        const page of firstLevelSuccessfulPages
      ) {

        const links =
          this.discoverRelevantLinks(
            page.html,
            page.url,
            startUrl,
            2
          );


        secondLevelCandidates.push(
          ...links
        );
      }


      // ------------------------------------------------
      // REMOVE VISITED + DUPLICATES
      // ------------------------------------------------

      const secondLevelUnique =
        new Map();


      secondLevelCandidates.forEach(
        (link) => {

          const key =
            this.getUrlKey(
              link.url
            );


          if (
            !key ||
            visitedUrls.has(key)
          ) {
            return;
          }


          const existing =
            secondLevelUnique.get(
              key
            );


          if (
            !existing ||
            link.score >
              existing.score
          ) {
            secondLevelUnique.set(
              key,
              link
            );
          }
        }
      );


      secondLevelCandidates =
        Array.from(
          secondLevelUnique.values()
        )
        .sort(
          (a, b) =>
            b.score - a.score
        );


      console.log(
        `[GENERIC CRAWLER] Second-level relevant links discovered: ${secondLevelCandidates.length}`
      );


     if (
    secondLevelCandidates.length > 0
  ) {

    console.log(
      '[GENERIC CRAWLER] Second-level link priority:'
    );


    secondLevelCandidates
      .slice(0, this.MAX_LINKS_TO_LOG)
      .forEach(
        (link, index) => {

          console.log(
            `${index + 1}. Score ${link.score} -> ${link.url}`
          );

        }
      );


    if (
      secondLevelCandidates.length >
      this.MAX_LINKS_TO_LOG
    ) {

      console.log(
        `... ${secondLevelCandidates.length - this.MAX_LINKS_TO_LOG} more links hidden from log.`
      );

    }
  }


      // ==================================================
      // STEP 5 — CRAWL SECOND LEVEL
      // ==================================================

      let secondLevelAttempted = 0;


      for (
        const link of secondLevelCandidates
      ) {

        if (
          secondLevelSuccessfulPages.length >=
          this.MAX_SECOND_LEVEL_PAGES
        ) {
          break;
        }


        if (
          crawledPages.length >=
          this.MAX_TOTAL_PAGES
        ) {
          break;
        }


        const key =
          this.getUrlKey(
            link.url
          );


        if (
          !key ||
          visitedUrls.has(key)
        ) {
          continue;
        }


        visitedUrls.add(key);

        secondLevelAttempted += 1;


        try {

          const page =
            await this.crawlSinglePage(
              link.url
            );


          if (
            !page.websiteText ||
            page.websiteText.length <
              this.MIN_PAGE_TEXT_LENGTH
          ) {

            console.log(
              `[GENERIC CRAWLER] Skipped second-level page because it contains too little useful text: ${link.url}`
            );

            continue;
          }


          secondLevelSuccessfulPages.push(
            page
          );


          recordSuccessfulPage(
            page,
            2
          );


        } catch (error) {

          console.log(
            `[GENERIC CRAWLER] Skipped second-level page: ${link.url}`
          );

          console.log(
            `[GENERIC CRAWLER] Reason: ${error.message}`
          );

        }
      }
  // ==================================================
  // STEP 6 — DISCOVER CONTROLLED DETAIL PAGES
  // ==================================================
  //
  // We only discover these links from second-level
  // pages that were already selected by the crawler.
  //
  // Example:
  //
  // Homepage
  //    ↓
  // admissions / useful page
  //    ↓
  // announcements
  //    ↓
  // Admission Fall 2026
  //
  // We DO NOT continue crawling beyond this level.
  // ==================================================

  let detailCandidates = [];

  for (
    const page of secondLevelSuccessfulPages
  ) {

    const links =
      this.discoverRelevantLinks(
        page.html,
        page.url,
        startUrl,
        3
      );

    detailCandidates.push(
      ...links
    );
  }


  // ------------------------------------------------
  // REMOVE VISITED + DUPLICATES
  // ------------------------------------------------

  const detailUnique =
    new Map();


  detailCandidates.forEach(
    (link) => {

      const key =
        this.getUrlKey(
          link.url
        );


      if (
        !key ||
        visitedUrls.has(key)
      ) {
        return;
      }


      const existing =
        detailUnique.get(
          key
        );


      if (
        !existing ||
        link.score >
          existing.score
      ) {
        detailUnique.set(
          key,
          link
        );
      }
    }
  );


  detailCandidates =
    Array.from(
      detailUnique.values()
    )
      .sort(
        (a, b) =>
          b.score - a.score
      );


  console.log(
    `[GENERIC CRAWLER] Detail-page relevant links discovered: ${detailCandidates.length}`
  );


  if (
    detailCandidates.length > 0
  ) {

    console.log(
      '[GENERIC CRAWLER] Detail-page link priority:'
    );


    detailCandidates
      .slice(0, this.MAX_LINKS_TO_LOG)
      .forEach(
        (link, index) => {

          console.log(
            `${index + 1}. Score ${link.score} -> ${link.url}`
          );

        }
      );


    if (
      detailCandidates.length >
      this.MAX_LINKS_TO_LOG
    ) {

      console.log(
        `... ${detailCandidates.length - this.MAX_LINKS_TO_LOG} more links hidden from log.`
      );

    }
  }


  // ==================================================
  // STEP 7 — CRAWL CONTROLLED DETAIL PAGES
  // ==================================================

  let detailAttempted = 0;


  for (
    const link of detailCandidates
  ) {

    if (
      detailSuccessfulPages.length >=
        this.MAX_DETAIL_PAGES
    ) {
      break;
    }


    if (
      crawledPages.length >=
        this.MAX_TOTAL_PAGES
    ) {
      break;
    }


    const key =
      this.getUrlKey(
        link.url
      );


    if (
      !key ||
      visitedUrls.has(key)
    ) {
      continue;
    }


    visitedUrls.add(key);

    detailAttempted += 1;


    try {

      const page =
        await this.crawlSinglePage(
          link.url
        );


      if (
        !page.websiteText ||
        page.websiteText.length <
          this.MIN_PAGE_TEXT_LENGTH
      ) {

        console.log(
          `[GENERIC CRAWLER] Skipped detail page because it contains too little useful text: ${link.url}`
        );

        continue;
      }


      detailSuccessfulPages.push(
        page
      );


      recordSuccessfulPage(
        page,
        3
      );


    } catch (error) {

      console.log(
        `[GENERIC CRAWLER] Skipped detail page: ${link.url}`
      );

      console.log(
        `[GENERIC CRAWLER] Reason: ${error.message}`
      );

    }
  }

      // ==================================================
      // STEP 6 — SUMMARY
      // ==================================================

      console.log(
        `[GENERIC CRAWLER] First-level pages attempted: ${firstLevelAttempted}`
      );


      console.log(
        `[GENERIC CRAWLER] First-level pages successfully crawled: ${firstLevelSuccessfulPages.length}`
      );


      console.log(
        `[GENERIC CRAWLER] Second-level pages attempted: ${secondLevelAttempted}`
      );


      console.log(
        `[GENERIC CRAWLER] Second-level pages successfully crawled: ${secondLevelSuccessfulPages.length}`
      );

  console.log(
    `[GENERIC CRAWLER] Detail pages attempted: ${detailAttempted}`
  );

  console.log(
    `[GENERIC CRAWLER] Detail pages successfully crawled: ${detailSuccessfulPages.length}`
  );
      console.log(
        `[GENERIC CRAWLER] Total successful pages: ${crawledPages.length}`
      );


      console.log(
        '[GENERIC CRAWLER] Website crawl completed.'
      );


      // ==================================================
      // RETURN
      // ==================================================

      return {

        sourceUrl:
          startUrl,


        crawledPages,


        rawExtractedData:
          combinedRawData,


        extractedData:
          combinedValidatedData,


        crawlStats: {

          firstLevelCandidates:
            firstLevelLinks.length,

          firstLevelAttempted,

          firstLevelSuccessful:
            firstLevelSuccessfulPages.length,


          secondLevelCandidates:
            secondLevelCandidates.length,

          secondLevelAttempted,

          secondLevelSuccessful:
            secondLevelSuccessfulPages.length,
  detailCandidates:
    detailCandidates.length,

  detailAttempted,

  detailSuccessful:
    detailSuccessfulPages.length,

          totalSuccessfulPages:
            crawledPages.length
        },


        crawledAt:
          new Date()
      };


    } catch (error) {

      console.error(
        `[GENERIC CRAWLER] Failed to crawl ${startUrl}:`,
        error.message
      );

      throw error;
    }
  }
}

const instance = new GenericWebsiteCrawler();

module.exports = {
  CURRENT_YEAR: instance.CURRENT_YEAR,
  MAX_TOTAL_PAGES: instance.MAX_TOTAL_PAGES,
  MAX_FIRST_LEVEL_PAGES: instance.MAX_FIRST_LEVEL_PAGES,
  MAX_SECOND_LEVEL_PAGES: instance.MAX_SECOND_LEVEL_PAGES,
  MAX_DETAIL_PAGES: instance.MAX_DETAIL_PAGES,
  MIN_PAGE_TEXT_LENGTH: instance.MIN_PAGE_TEXT_LENGTH,
  RELEVANT_KEYWORDS: instance.RELEVANT_KEYWORDS,
  SECOND_LEVEL_KEYWORDS: instance.SECOND_LEVEL_KEYWORDS,
  DETAIL_PAGE_KEYWORDS: instance.DETAIL_PAGE_KEYWORDS,
  JUNK_URL_PATTERNS: instance.JUNK_URL_PATTERNS,
  NON_HTML_EXTENSIONS: instance.NON_HTML_EXTENSIONS,
  fetchWebsiteHtml: instance.fetchWebsiteHtml.bind(instance),
  convertHtmlToText: instance.convertHtmlToText.bind(instance),
  normalizeUrl: instance.normalizeUrl.bind(instance),
  getUrlKey: instance.getUrlKey.bind(instance),
  urlsAreSame: instance.urlsAreSame.bind(instance),
  isNonHtmlFile: instance.isNonHtmlFile.bind(instance),
  isJunkUrl: instance.isJunkUrl.bind(instance),
  extractYearsFromLink: instance.extractYearsFromLink.bind(instance),
  isStaleLink: instance.isStaleLink.bind(instance),
  containsKeyword: instance.containsKeyword.bind(instance),
  scoreLink: instance.scoreLink.bind(instance),
  buildLinkObject: instance.buildLinkObject.bind(instance),
  discoverRelevantLinks: instance.discoverRelevantLinks.bind(instance),
  mergeExtractedData: instance.mergeExtractedData.bind(instance),
  crawlSinglePage: instance.crawlSinglePage.bind(instance),
  crawlWebsite: instance.crawlWebsite.bind(instance),
};
