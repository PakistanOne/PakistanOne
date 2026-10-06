const axios = require('axios');
const cheerio = require('cheerio');

class MedicineCrawler {
  constructor() {
    this.baseUrl = 'https://e.dra.gov.pk/public/price';

    // Prototype ke liye 10 common formulas.
    // Baad mein list easily change ho sakti hai.
    this.targetMedicines = [
      'paracetamol',
      'ibuprofen',
      'cetirizine',
      'loratadine',
      'omeprazole',
      'metformin',
      'diclofenac',
      'azithromycin',
      'amoxicillin',
      'ciprofloxacin',
    ];

    // Har formula ke maximum 5 products.
    this.maxPerMedicine = 5;

    this.client = axios.create({
      timeout: 20000,
      headers: {
        'User-Agent':
          'Mozilla/5.0 (Windows NT 10.0; Win64; x64) ' +
          'AppleWebKit/537.36 (KHTML, like Gecko) ' +
          'Chrome/120.0 Safari/537.36',
        Accept: 'text/html,application/xhtml+xml',
      },
    });
  }

  cleanText(value = '') {
    return value.replace(/\s+/g, ' ').trim();
  }

  parsePrice(value = '') {
    const cleaned = value
      .replace(/Rs\.?/gi, '')
      .replace(/,/g, '')
      .trim();

    const number = Number.parseFloat(cleaned);

    return Number.isNaN(number) ? null : number;
  }

  parseMedicines(html, sourceUrl) {
    const $ = cheerio.load(html);
    const medicines = [];

    $('table tbody tr').each((index, element) => {
      const columns = $(element).find('td');

      if (columns.length < 7) {
        return;
      }

      const productName = this.cleanText(
        $(columns[0]).text(),
      );

      if (!productName) {
        return;
      }

      const registrationNumber = this.cleanText(
        $(columns[1]).text(),
      );

      const manufacturer = this.cleanText(
        $(columns[2]).text(),
      );

      const category = this.cleanText(
        $(columns[3]).text(),
      );

      const packSize = this.cleanText(
        $(columns[4]).text(),
      );

      const priceText = this.cleanText(
        $(columns[5]).text(),
      );

      const effectiveFrom = this.cleanText(
        $(columns[6]).text(),
      );

      medicines.push({
        productName,
        registrationNumber,
        manufacturer,
        category,
        packSize,
        price: this.parsePrice(priceText),
        priceText,
        effectiveFrom,
        source: 'DRAP PharmaPrice Index',
        sourceUrl,
        crawledAt: new Date().toISOString(),
      });
    });

    return medicines;
  }

  async fetchPage(page) {
    const url =
      page === 1
        ? this.baseUrl
        : `${this.baseUrl}?page=${page}`;

    const response = await this.client.get(url);

    return {
      url,
      medicines: this.parseMedicines(
        response.data,
        url,
      ),
    };
  }

  createResultsObject() {
    const results = {};

    for (const medicine of this.targetMedicines) {
      results[medicine] = [];
    }

    return results;
  }

  allTargetsComplete(results) {
    return this.targetMedicines.every(
      (medicine) =>
        results[medicine].length >= this.maxPerMedicine,
    );
  }

  alreadyExists(results, formula, medicine) {
    return results[formula].some(
      (existing) =>
        existing.registrationNumber ===
          medicine.registrationNumber &&
        existing.packSize === medicine.packSize,
    );
  }

  async crawlAll({
    maxPages = 1078,
  } = {}) {
    const results = this.createResultsObject();

    console.log('\n========================================');
    console.log('DRAP Multi-Medicine Crawler');
    console.log('========================================');
    console.log(
      `Target formulas: ${this.targetMedicines.length}`,
    );
    console.log(
      `Maximum products per formula: ${this.maxPerMedicine}`,
    );
    console.log(`Maximum pages: ${maxPages}`);
    console.log('========================================\n');

    for (let page = 1; page <= maxPages; page += 1) {
      console.log(`Checking DRAP page ${page}...`);

      try {
        const { medicines } = await this.fetchPage(page);

        if (medicines.length === 0) {
          console.log(
            `No products found on page ${page}. Stopping.`,
          );
          break;
        }

        for (const medicine of medicines) {
          const productText =
            medicine.productName.toLowerCase();

          for (const formula of this.targetMedicines) {
            if (
              results[formula].length >=
              this.maxPerMedicine
            ) {
              continue;
            }

            if (!productText.includes(formula)) {
              continue;
            }

            if (
              this.alreadyExists(
                results,
                formula,
                medicine,
              )
            ) {
              continue;
            }

            const matchedMedicine = {
              formula,
              ...medicine,
            };

            results[formula].push(matchedMedicine);

            console.log(
              `  ✓ ${formula.toUpperCase()} ` +
              `(${results[formula].length}/${this.maxPerMedicine})`,
            );

            console.log(
              `    ${medicine.productName}`,
            );
          }
        }

        if (this.allTargetsComplete(results)) {
          console.log(
            '\nAll target formulas have enough products.',
          );
          break;
        }

        // Small delay so we do not hit DRAP continuously.
        await new Promise((resolve) =>
          setTimeout(resolve, 150),
        );
      } catch (error) {
        console.error(
          `  Could not crawl page ${page}: ${error.message}`,
        );

        await new Promise((resolve) =>
          setTimeout(resolve, 1000),
        );
      }
    }

    return results;
  }

  printResults(results) {
    console.log('\n\n========================================');
    console.log('FINAL MEDICINE RESULTS');
    console.log('========================================');

    let total = 0;

    for (const formula of this.targetMedicines) {
      const medicines = results[formula];

      console.log(
        `\n${formula.toUpperCase()} — ${medicines.length} products`,
      );

      console.log(
        '----------------------------------------',
      );

      if (medicines.length === 0) {
        console.log('No products found.');
        continue;
      }

      medicines.forEach((medicine, index) => {
        total += 1;

        console.log(
          `\n${index + 1}. ${medicine.productName}`,
        );

        console.log(
          `   Registration: ${medicine.registrationNumber}`,
        );

        console.log(
          `   Manufacturer: ${medicine.manufacturer}`,
        );

        console.log(
          `   Pack Size: ${medicine.packSize}`,
        );

        console.log(
          `   Price: ${medicine.priceText}`,
        );

        console.log(
          `   Effective From: ${medicine.effectiveFrom}`,
        );

        console.log(
          `   Source: ${medicine.sourceUrl}`,
        );
      });
    }

    console.log('\n========================================');
    console.log(`TOTAL PRODUCTS FOUND: ${total}`);
    console.log('========================================\n');
  }
}

async function run() {
  const crawler = new MedicineCrawler();

  const results = await crawler.crawlAll({
    maxPages: 1078,
  });

  crawler.printResults(results);
}

if (require.main === module) {
  run().catch((error) => {
    console.error('\nMedicine crawler failed:');
    console.error(error);
    process.exitCode = 1;
  });
}

module.exports = MedicineCrawler;