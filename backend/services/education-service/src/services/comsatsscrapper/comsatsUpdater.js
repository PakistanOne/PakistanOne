const Institute = require('../../models/Institute');
const {
  scrapeComsatsAbbottabad
} = require('./comsatsScraper');

class ComsatsUpdater {
  Institute = Institute;
  scrapeComsatsAbbottabad = scrapeComsatsAbbottabad;

  async updateComsatsAdmissionData() {
    // Get the latest information from COMSATS.
    const scrapedData =
      await this.scrapeComsatsAbbottabad();

    const admissionOpenDate =
      scrapedData.admissionOpenDate
        ? new Date(scrapedData.admissionOpenDate)
        : null;

    const applicationDeadline =
      scrapedData.applicationDeadline
        ? new Date(scrapedData.applicationDeadline)
        : null;

    // Use the first NAT test as the main entry-test date.
    const natTest = scrapedData.entryTests.find(
      (test) => test.testType.startsWith('NAT')
    );

    const entryTestDate =
      natTest && natTest.testDate
        ? new Date(natTest.testDate)
        : null;

    let admissionStatus = 'unknown';

    if (applicationDeadline) {
      admissionStatus =
        new Date() <= applicationDeadline
          ? 'open'
          : 'closed';
    }

    const updatedInstitute =
      await this.Institute.findOneAndUpdate(
        {
          name: {
            $regex:
              '^COMSATS University Islamabad, Abbottabad Campus$',
            $options: 'i'
          }
        },
        {
          $set: {
            admissionOpenDate,
            lastDateToApplyDate:
              applicationDeadline,
            entryTestDate,
            admissionStatus,

            // Also keep a readable string version.
            lastDateToApply:
              applicationDeadline
                ? applicationDeadline.toISOString()
                : ''
          }
        },
        {
          new: true,
          runValidators: true
        }
      );

    if (!updatedInstitute) {
      throw new Error(
        'COMSATS Abbottabad record was not found in MongoDB.'
      );
    }

    console.log(
      'COMSATS admission data saved to MongoDB successfully.'
    );

    return {
      scrapedData,
      updatedInstitute
    };
  }
}

const instance = new ComsatsUpdater();

module.exports = {
  updateComsatsAdmissionData: instance.updateComsatsAdmissionData.bind(instance),
};
