const axios = require('axios');
const cheerio = require('cheerio');

class ComsatsScraper {
  COMSATS_KEY_DATES_URL = 'https://admissions.comsats.edu.pk/Home/Keydates';

  // Convert COMSATS date text into a JavaScript Date.
  parseComsatsDate(dateText, timeText = null) {
    if (!dateText) {
      return null;
    }

    const datePart = dateText.split(' ')[0];

    const [month, day, year] = datePart
      .split('/')
      .map(Number);

    if (!month || !day || !year) {
      return null;
    }

    let hours = 0;
    let minutes = 0;

    if (timeText) {
      const timeParts = timeText.split(':');

      hours = Number(timeParts[0]) || 0;
      minutes = Number(timeParts[1]) || 0;
    } else {
      const isPm = dateText
        .toLowerCase()
        .includes('pm');

      const fullTimePart = dateText
        .split(' ')[1];

      if (fullTimePart) {
        const parts = fullTimePart.split(':');

        hours = Number(parts[0]) || 0;
        minutes = Number(parts[1]) || 0;

        if (isPm && hours !== 12) {
          hours += 12;
        }

        if (!isPm && hours === 12) {
          hours = 0;
        }
      }
    }

    return new Date(
      year,
      month - 1,
      day,
      hours,
      minutes
    );
  }

  async scrapeComsatsAbbottabad() {
    try {
      const response = await axios.get(
        this.COMSATS_KEY_DATES_URL,
        {
          timeout: 15000,
          headers: {
            'User-Agent':
              'Mozilla/5.0 PakistanOne Education Project'
          }
        }
      );

      const $ = cheerio.load(response.data);

      let admissionOpenDateText = '';
      let applicationDeadlineText = '';

      const uniqueTests = new Map();

      $('table tr').each((index, row) => {
        const cells = [];

        $(row)
          .find('th, td')
          .each((cellIndex, cell) => {
            const text = $(cell)
              .text()
              .replace(/\s+/g, ' ')
              .trim();

            cells.push(text);
          });

        if (
          cells.length === 0 ||
          cells[0].toLowerCase() !== 'abbottabad'
        ) {
          return;
        }

        if (cells.length === 3) {
          admissionOpenDateText = cells[1];
          applicationDeadlineText = cells[2];
        }

        if (cells.length === 5) {
          const test = {
            testType: cells[1],
            testDateText: cells[2],
            testTime: cells[3],
            testLocation: cells[4]
          };

          const uniqueKey = [
            test.testType,
            test.testDateText,
            test.testTime,
            test.testLocation
          ].join('|');

          uniqueTests.set(uniqueKey, test);
        }
      });

      const entryTests = Array.from(
        uniqueTests.values()
      ).map((test) => {
        const parsedDate = this.parseComsatsDate(
          test.testDateText,
          test.testTime
        );

        return {
          testType: test.testType,
          testDate:
            parsedDate
              ? parsedDate.toISOString()
              : null,
          testTime: test.testTime,
          testLocation: test.testLocation
        };
      });

      const admissionOpenDate = this.parseComsatsDate(
        admissionOpenDateText
      );

      const applicationDeadline = this.parseComsatsDate(
        applicationDeadlineText
      );

      const scrapedData = {
        campus: 'Abbottabad',

        admissionOpenDate:
          admissionOpenDate
            ? admissionOpenDate.toISOString()
            : null,

        applicationDeadline:
          applicationDeadline
            ? applicationDeadline.toISOString()
            : null,

        entryTests,

        sourceUrl: this.COMSATS_KEY_DATES_URL,
        scrapedAt: new Date().toISOString()
      };

      console.log(
        JSON.stringify(scrapedData, null, 2)
      );

      return scrapedData;
    } catch (error) {
      console.error(
        'Unable to scrape COMSATS page:',
        error.message
      );

      throw error;
    }
  }
}

const instance = new ComsatsScraper();

if (require.main === module) {
  instance.scrapeComsatsAbbottabad();
}

module.exports = {
  scrapeComsatsAbbottabad: instance.scrapeComsatsAbbottabad.bind(instance),
};
