const { extractHealthImage } = require('./HealthImageExtractor');
const axios = require('axios');
const cheerio = require('cheerio');

class GenericHealthCrawler {
  extractHealthImage = extractHealthImage;
  // REGEX
  PHONE_REGEX = /(?:\+92|0092|0)?[\s-]?\(?\d{2,4}\)?[\s-]?\d{3,4}[\s-]?\d{3,4}/g;
  EMAIL_REGEX = /[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}/gi;
  // USEFUL PAGE WORDS
  USEFUL_PAGE_WORDS = [
    'contact',
    'contact-us',
    'contacts',
    'contacts-v2',
    'about',
    'about-us',
    'service',
    'services',
    'department',
    'departments',
    'clinical',
    'facility',
    'facilities',
    'radiology',
    'diagnostic',
    'pharmacy',
    'emergency'
  ];
  PRIORITY_WORDS = [
    'contact',
    'contacts',
    'clinical',
    'departments',
    'radiology',
    'department',
    'service',
    'about'
  ];

  // HELPERS
  cleanText(value = '') {
    return value
      .replace(/\s+/g, ' ')
      .trim();
  }

  removeDuplicates(items) {
    return [
      ...new Set(
        items
          .map(item => this.cleanText(item))
          .filter(Boolean)
      )
    ];
  }

  slugToName(slug = '') {
    return slug
      .split('-')
      .filter(Boolean)
      .map(
        word =>
          word.charAt(0).toUpperCase() +
          word.slice(1)
      )
      .join(' ')
      .trim();
  }

  // FETCH PAGE
  async fetchPage(url) {
    const response = await axios.get(url, {
      timeout: 30000,
      responseType: 'text',
      maxContentLength: 5 * 1024 * 1024,

      headers: {
        'User-Agent':
          'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36',

        Accept:
          'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',

        'Accept-Language':
          'en-US,en;q=0.9'
      }
    });

    return response.data;
  }

  // PAGE TEXT
  getPageText(html) {
    const $ = cheerio.load(html);

    $('script, style, noscript').remove();

    return this.cleanText(
      $('body').text()
    );
  }

  // VALID DEPARTMENT
  isValidDepartment(value) {
    const text = this.cleanText(value);

    if (!text) {
      return false;
    }

    if (
      text.length < 2 ||
      text.length > 100
    ) {
      return false;
    }

    const lower = text.toLowerCase();

    const invalidExact = [
      'home',
      'about',
      'about us',

      'clinical',
      'clinical department',
      'clinical departments',

      'about clinical department',
      'about clinical departments',

      'department',
      'departments',
      'our departments',

      'service',
      'services',
      'our services',
      'our services :',

      'post navigation',
      'related posts',

      'read more',
      'learn more'
    ];

    if (invalidExact.includes(lower)) {
      return false;
    }

    const invalidPatterns = [
      /^author\s*:/i,
      /success story/i,
      /general impact/i,
      /hospital information management/i,
      /teaching hospital abbottabad/i,
      /post navigation/i,
      /related posts/i
    ];

    if (
      invalidPatterns.some(pattern =>
        pattern.test(text)
      )
    ) {
      return false;
    }

    return true;
  }

  // VALID SERVICE
  isValidService(value) {
    const text = this.cleanText(value);

    if (!text) {
      return false;
    }

    if (
      text.length < 2 ||
      text.length > 120
    ) {
      return false;
    }

    const lower = text.toLowerCase();

    const invalidExact = [
      'service',
      'services',
      'our services',
      'our services :',

      'support services',
      'diagnostic services',
      'clinical services',
      'medical services',

      'important links',
      'important links:',
      'news & events',
      'news and events'
    ];

    if (invalidExact.includes(lower)) {
      return false;
    }

    const invalidPatterns = [
      /\bimportant links\b/i,
      /\bnews\s*(?:&|and)\s*events\b/i,
      /\bmedical college\b/i,
      /\bdental college\b/i,
      /\bcollege of nursing\b/i,
      /\binstitute of learning\b/i,
      /\brehabilitation sciences\b/i,
      /\bpost graduate dental hospital\b/i
    ];

    if (
      invalidPatterns.some(pattern =>
        pattern.test(text)
      )
    ) {
      return false;
    }

    if (
      /soon|not available|unavailable|not operational/i.test(
        text
      )
    ) {
      return false;
    }

    return true;
  }

  // ADDRESS VALIDATION
  isValidAddress(value) {
    const text = this.cleanText(value);

    if (!text) {
      return false;
    }

    if (
      text.length < 8 ||
      text.length > 250
    ) {
      return false;
    }

    const lower = text.toLowerCase();

    const badWords = [
      'important links',
      'news & events',
      'news and events',
      'read more',
      'learn more',
      'our services',
      'departments'
    ];

    if (
      badWords.some(word =>
        lower === word
      )
    ) {
      return false;
    }

    return true;
  }

  // ADDRESS EXTRACTION
  extractAddress(html) {
    const $ = cheerio.load(html);

    const candidates = [];

    function add(value) {
      let text = this.cleanText(value);

      text = text.replace(
        /^(hospital address|address|our location|location)\s*:?\s*/i,
        ''
      );

      if (this.isValidAddress(text)) {
        candidates.push(text);
      }
    }


    // ---------------------------------------------------
    // JSON-LD ADDRESS
    // ---------------------------------------------------

    $('script[type="application/ld+json"]').each(
      (_, element) => {
        try {
          const raw = $(element).html();

          if (!raw) {
            return;
          }

          const data = JSON.parse(raw);

          function inspect(value) {
            if (!value) {
              return;
            }

            if (Array.isArray(value)) {
              value.forEach(inspect);
              return;
            }

            if (typeof value !== 'object') {
              return;
            }

            if (value.address) {
              if (
                typeof value.address ===
                'string'
              ) {
                add(value.address);
              } else {
                const address =
                  value.address;

                const parts = [
                  address.streetAddress,
                  address.addressLocality,
                  address.addressRegion,
                  address.postalCode,
                  address.addressCountry
                ].filter(Boolean);

                if (parts.length) {
                  add(parts.join(', '));
                }
              }
            }

            if (value['@graph']) {
              inspect(value['@graph']);
            }
          }

          inspect(data);

        } catch (error) {
          // Invalid JSON-LD ignore
        }
      }
    );


    // ---------------------------------------------------
    // NORMAL ADDRESS TAG
    // ---------------------------------------------------

    $('address').each(
      (_, element) => {
        add(
          $(element).text()
        );
      }
    );


    // ---------------------------------------------------
    // ADDRESS CLASSES
    // ---------------------------------------------------

    $('[class*="address"], [id*="address"]').each(
      (_, element) => {
        const block =
          $(element);

        const paragraph =
          this.cleanText(
            block
              .find('p')
              .first()
              .text()
          );

        if (paragraph) {
          add(paragraph);
        } else {
          add(block.text());
        }
      }
    );


    // ---------------------------------------------------
    // LOCATION CLASSES
    // ---------------------------------------------------

    $('[class*="location"], [id*="location"]').each(
      (_, element) => {
        const block =
          $(element);

        const paragraph =
          this.cleanText(
            block
              .find('p')
              .first()
              .text()
          );

        if (paragraph) {
          add(paragraph);
        }
      }
    );


    // ---------------------------------------------------
    // LABEL BASED ADDRESS
    // ---------------------------------------------------

    $(
      'h1, h2, h3, h4, h5, h6, span, strong, b, label'
    ).each((_, element) => {

      const block =
        $(element);

      const label =
        this.cleanText(
          block.text()
        );

      if (
        /^(address|hospital address|our location|location)$/i.test(
          label
        )
      ) {

        const nextText =
          this.cleanText(
            block
              .next()
              .text()
          );

        if (nextText) {
          add(nextText);
        }

        const parentText =
          this.cleanText(
            block
              .parent()
              .text()
          );

        if (parentText) {
          add(
            parentText.replace(
              label,
              ''
            )
          );
        }
      }
    });


    // ---------------------------------------------------
    // AYUB AIO BLOCK
    // ---------------------------------------------------

    $('.aio-ibd-block').each(
      (_, element) => {

        const block =
          $(element);

        const heading =
          this.cleanText(
            block
              .find(
                'h1, h2, h3, h4, .aio-icon-title'
              )
              .first()
              .text()
          );

        if (
          /^(address|hospital address|our location|location)$/i.test(
            heading
          )
        ) {

          const description =
            block
              .find(
                '.aio-icon-description'
              )
              .first()
              .clone();

          description
            .find('br')
            .replaceWith(' ');

          add(
            description.text()
          );
        }
      }
    );

    const unique =
      this.removeDuplicates(
        candidates
      );

    return unique.length
      ? unique[0]
      : null;
  }

  // FIND USEFUL LINKS
  findUsefulLinks(html, startUrl) {
    const $ =
      cheerio.load(html);

    const links =
      new Set();

    const startHost =
      new URL(startUrl)
        .hostname
        .replace(/^www\./, '');

    $('a[href]').each(
      (_, element) => {

        const href =
          $(element).attr('href');

        if (!href) {
          return;
        }

        try {

          const absoluteUrl =
            new URL(
              href,
              startUrl
            );

          const host =
            absoluteUrl
              .hostname
              .replace(
                /^www\./,
                ''
              );

          if (
            host !== startHost
          ) {
            return;
          }

          if (
            ![
              'http:',
              'https:'
            ].includes(
              absoluteUrl.protocol
            )
          ) {
            return;
          }

          const linkText =
            this.cleanText(
              $(element).text()
            ).toLowerCase();

          const path =
            absoluteUrl
              .pathname
              .toLowerCase();

          const useful =
            this.USEFUL_PAGE_WORDS.some(
              word =>
                linkText.includes(word) ||
                path.includes(word)
            );

          if (useful) {
            absoluteUrl.hash = '';

            links.add(
              absoluteUrl.href
            );
          }

        } catch (error) {
          // Invalid URL ignore
        }
      }
    );

    return [...links];
  }

  // PRIORITIZE LINKS
  prioritizeLinks(links) {

    function score(link) {
      const lower =
        link.toLowerCase();

      const index =
        this.PRIORITY_WORDS.findIndex(
          word =>
            lower.includes(word)
        );

      return index === -1
        ? 999
        : index;
    }

    return [...links].sort(
      (a, b) =>
        score(a) -
        score(b)
    );
  }

  // AMC URL STRUCTURE EXTRACTION
  extractFromUrlStructure(links) {

    const departments =
      new Set();

    const services =
      new Set();

    for (const link of links) {

      try {

        const parsed =
          new URL(link);

        const parts =
          parsed
            .pathname
            .split('/')
            .filter(Boolean);

        const serviceIndex =
          parts.indexOf(
            'service'
          );

        if (
          serviceIndex === -1
        ) {
          continue;
        }

        const rest =
          parts.slice(
            serviceIndex + 1
          );


        // AMC CLINICAL DEPARTMENTS

        if (
          rest[0] ===
            'clinical-services' &&
          rest[1] ===
            'medical-services' &&
          rest[2]
        ) {

          const name =
            this.slugToName(
              rest[2]
            );

          if (
            this.isValidDepartment(name)
          ) {
            departments.add(name);
          }
        }


        // AMC SUPPORT SERVICES

        if (
          rest[0] ===
            'clinical-services' &&
          rest[1] ===
            'support-services' &&
          rest[2]
        ) {

          const name =
            this.slugToName(
              rest[2]
            );

          if (
            this.isValidService(name)
          ) {
            services.add(name);
          }
        }


        if (
          rest[0] ===
            'support-services' &&
          rest[1]
        ) {

          const name =
            this.slugToName(
              rest[1]
            );

          if (
            this.isValidService(name)
          ) {
            services.add(name);
          }
        }


        // AMC DIAGNOSTIC SERVICES

        if (
          rest[0] ===
          'diagnostic-services'
        ) {

          rest
            .slice(1)
            .forEach(slug => {

              const name =
                this.slugToName(slug);

              if (
                this.isValidService(name)
              ) {
                services.add(name);
              }
            });
        }

      } catch (error) {
        // Invalid URL ignore
      }
    }

    return {
      departments:
        [...departments],

      services:
        [...services]
    };
  }

  // DEPARTMENT EXTRACTION
  // AYUB + JINNAH + GENERIC
  extractClinicalDepartments(html, pageUrl) {

    const $ =
      cheerio.load(html);

    const departments =
      new Set();

    const lowerUrl =
      pageUrl.toLowerCase();


    const departmentPage =
      lowerUrl.includes(
        '/clinical'
      ) ||
      lowerUrl.includes(
        '/departments'
      );

    if (!departmentPage) {
      return [];
    }


    // ---------------------------------------------------
    // AYUB STYLE
    // ---------------------------------------------------

    $('h3.aio-icon-title').each(
      (_, element) => {

        const text =
          this.cleanText(
            $(element).text()
          );

        if (
          this.isValidDepartment(text)
        ) {
          departments.add(text);
        }
      }
    );


    // ---------------------------------------------------
    // GENERIC DEPARTMENT CLASSES
    // ---------------------------------------------------

    $(
      '.aio-icon-title, .department-title, .department-name'
    ).each((_, element) => {

      const text =
        this.cleanText(
          $(element).text()
        );

      if (
        this.isValidDepartment(text)
      ) {
        departments.add(text);
      }
    });


    // ---------------------------------------------------
    // JINNAH / ELEMENTOR
    // ---------------------------------------------------

    $(
      '.elementor-heading-title, .elementor-icon-box-title'
    ).each((_, element) => {

      let text =
        this.cleanText(
          $(element).text()
        );

      if (!text) {
        return;
      }

      if (
        /\bdepartment\b/i.test(
          text
        )
      ) {

        text =
          text.replace(
            /\s+/g,
            ' '
          );

        if (
          this.isValidDepartment(text)
        ) {
          departments.add(text);
        }
      }
    });


    // ---------------------------------------------------
    // HEADING FALLBACK
    // ---------------------------------------------------

    $('h2, h3, h4').each(
      (_, element) => {

        const text =
          this.cleanText(
            $(element).text()
          );

        if (
          /\bdepartment\b/i.test(
            text
          ) &&
          this.isValidDepartment(text)
        ) {
          departments.add(text);
        }
      }
    );

    return [
      ...departments
    ];
  }

  // SERVICE EXTRACTION
  extractServicesFromHtml(html, pageUrl) {

    const $ =
      cheerio.load(html);

    const services =
      new Set();

    const lowerUrl =
      pageUrl.toLowerCase();

    const servicePage =
      lowerUrl.includes('radiology') ||
      lowerUrl.includes('diagnostic') ||
      lowerUrl.includes('/service') ||
      lowerUrl.includes('/services');

    if (!servicePage) {
      return [];
    }


    // ===================================================
    // AYUB STYLE
    // ===================================================

    let insideServices = false;

    $('h2, h3').each(
      (_, element) => {

        const tag =
          element.tagName.toLowerCase();

        const text =
          this.cleanText(
            $(element).text()
          );

        if (!text) {
          return;
        }

        if (
          tag === 'h2' &&
          /^(our )?services\s*:?\s*$/i.test(
            text
          )
        ) {
          insideServices = true;
          return;
        }

        if (
          tag === 'h2' &&
          insideServices
        ) {
          insideServices = false;
          return;
        }

        if (
          insideServices &&
          tag === 'h3' &&
          this.isValidService(text)
        ) {
          services.add(text);
        }
      }
    );


    // ===================================================
    // JINNAH SERVICES PAGE
    // ===================================================

    if (
      lowerUrl.includes('/services')
    ) {

      $('h1, h2, h3, h4').each(
        (_, heading) => {

          const headingText =
            this.cleanText(
              $(heading).text()
            );

          if (
            !/^(our )?services\s*:?\s*$/i.test(
              headingText
            )
          ) {
            return;
          }

          const elementorContainer =
            $(heading).closest(
              '.elementor-element'
            );

          const parentContainer =
            elementorContainer.parent();

          parentContainer
            .find('ul li')
            .each((_, item) => {

              const text =
                this.cleanText(
                  $(item).text()
                );

              if (
                this.isValidService(text)
              ) {
                services.add(text);
              }
            });
        }
      );


      // Elementor lists

      $(
        '.elementor-widget-text-editor ul li'
      ).each((_, item) => {

        const text =
          this.cleanText(
            $(item).text()
          );

        if (
          this.isValidService(text)
        ) {
          services.add(text);
        }
      });


      // Elementor icon list

      $(
        '.elementor-icon-list-item'
      ).each((_, item) => {

        const text =
          this.cleanText(
            $(item).text()
          );

        if (
          this.isValidService(text)
        ) {
          services.add(text);
        }
      });


      // Generic fallback

      if (
        services.size === 0
      ) {

        $(
          'main ul li, article ul li'
        ).each((_, item) => {

          const text =
            this.cleanText(
              $(item).text()
            );

          if (
            text.length >= 3 &&
            text.length <= 80 &&
            this.isValidService(text)
          ) {
            services.add(text);
          }
        });
      }
    }

    return [...services];
  }

  // GENERIC CRAWLER
  async crawlHealthWebsite(url) {

    console.log(
      '\n================================='
    );

    console.log(
      'Generic Health Crawler'
    );

    console.log(
      '================================='
    );

    console.log(
      `Website: ${url}`
    );

    try {

      // =================================================
      // HOMEPAGE
      // =================================================

      const homepageHtml =
        await this.fetchPage(url);

      const $ =
        cheerio.load(
          homepageHtml
        );

      const title =
        this.cleanText(
          $('title')
            .first()
            .text()
        );


      // =================================================
      // LINKS
      // =================================================

      const usefulLinks =
        this.findUsefulLinks(
          homepageHtml,
          url
        );

      const priorityLinks =
        this.prioritizeLinks(
          usefulLinks
        );

      console.log(
        '\nUseful pages found:'
      );

      priorityLinks.forEach(
        link =>
          console.log(link)
      );


      // =================================================
      // DATA
      // =================================================

      const allPageTexts = [];

      const addresses = [];

      const departments =
        new Set();

      const services =
        new Set();


      // =================================================
      // AMC URL STRUCTURE
      // =================================================

      const urlData =
        this.extractFromUrlStructure(
          priorityLinks
        );

      urlData.departments.forEach(
        item =>
          departments.add(item)
      );

      urlData.services.forEach(
        item =>
          services.add(item)
      );


      // =================================================
      // HOMEPAGE DATA
      // =================================================

      allPageTexts.push(
        this.getPageText(
          homepageHtml
        )
      );

      const homepageAddress =
        this.extractAddress(
          homepageHtml
        );

      if (homepageAddress) {
        addresses.push(
          homepageAddress
        );
      }


      // =================================================
      // CRAWL USEFUL PAGES
      // =================================================

      const linksToCrawl =
        priorityLinks.slice(
          0,
          20
        );

      for (
        const link of linksToCrawl
      ) {

        if (link === url) {
          continue;
        }

        try {

          console.log(
            `Crawling: ${link}`
          );

          const html =
            await this.fetchPage(link);


          // TEXT

          allPageTexts.push(
            this.getPageText(html)
          );


          // ADDRESS

          const pageAddress =
            this.extractAddress(html);

          if (pageAddress) {
            addresses.push(
              pageAddress
            );
          }


          // DEPARTMENTS

          const pageDepartments =
            this.extractClinicalDepartments(
              html,
              link
            );

          pageDepartments.forEach(
            item =>
              departments.add(item)
          );


          // SERVICES

          const pageServices =
            this.extractServicesFromHtml(
              html,
              link
            );

          pageServices.forEach(
            item =>
              services.add(item)
          );

        } catch (error) {

          console.log(
            `Skipped: ${link}`
          );

        }
      }


      // =================================================
      // COMBINED TEXT
      // =================================================

      const combinedText =
        allPageTexts.join(' ');


      // =================================================
      // PHONES
      // =================================================

      const phones =
        combinedText.match(
          this.PHONE_REGEX
        ) || [];

      const uniquePhones =
        this.removeDuplicates(
          phones
        );


      // =================================================
      // EMAILS
      // =================================================

      const emails =
        combinedText.match(
          this.EMAIL_REGEX
        ) || [];

      const uniqueEmails =
        this.removeDuplicates(
          emails.map(
            email =>
              email.toLowerCase()
          )
        );


      // =================================================
      // ADDRESS
      // =================================================

      const uniqueAddresses =
        this.removeDuplicates(
          addresses
        );

      const address =
        uniqueAddresses.length
          ? uniqueAddresses[0]
          : null;


      // =================================================
      // CLEAN DEPARTMENTS
      // =================================================

      const finalDepartments =
        this.removeDuplicates(
          [...departments].filter(
            this.isValidDepartment.bind(this)
          )
        );


      // =================================================
      // CLEAN SERVICES
      // =================================================

      const finalServices =
        this.removeDuplicates(
          [...services].filter(
            this.isValidService.bind(this)
          )
        );


      // =================================================
      // RESULT
      // =================================================

      const result = {
        ...this.extractHealthImage(homepageHtml, url),

        website: url,

        title,

        address,

        phones:
          uniquePhones,

        emails:
          uniqueEmails,

        departments:
          finalDepartments,

        services:
          finalServices,

        crawledPages: [
          url,

          ...linksToCrawl.filter(
            link =>
              link !== url
          )
        ]
      };


      // =================================================
      // OUTPUT
      // =================================================

      console.log(
        '\nRESULT'
      );

      console.log(
        '-----------------------------'
      );

      console.log(
        'Title:'
      );

      console.log(
        result.title
      );

      console.log(
        '\nAddress:'
      );

      console.log(
        result.address
      );

      console.log(
        '\nPhones:'
      );

      console.log(
        result.phones
      );

      console.log(
        '\nEmails:'
      );

      console.log(
        result.emails
      );

      console.log(
        '\nDepartments:'
      );

      console.log(
        result.departments
      );

      console.log(
        '\nServices:'
      );

      console.log(
        result.services
      );

      console.log(
        '\nPages Crawled:'
      );

      console.log(
        result.crawledPages
      );

      console.log(
        '-----------------------------\n'
      );

      return result;

    } catch (error) {

      console.error(
        'Crawler failed.'
      );

      console.error(
        error.message
      );

      throw error;
    }
  }
}

const instance = new GenericHealthCrawler();

module.exports = {
  crawlHealthWebsite: instance.crawlHealthWebsite.bind(instance),
};
