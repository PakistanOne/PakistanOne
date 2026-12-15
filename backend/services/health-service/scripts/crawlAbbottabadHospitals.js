const dns = require('dns');
dns.setServers([
  '1.1.1.1',
  '8.8.8.8',
]);
require('dotenv').config();
const mongoose = require('mongoose');
const {
  getAllAbbottabadHospitals,
} = require('../data/abbottabadHospitals');
const {
  crawlHealthWebsite,
} = require('../crawlers/GenericHealthCrawler');
const HealthFacility =
  require('../models/HealthFacility');

class CrawlAbbottabadHospitals {
  getAllAbbottabadHospitals = getAllAbbottabadHospitals;
  crawlHealthWebsite = crawlHealthWebsite;
  HealthFacility = HealthFacility;

  // DATABASE CONNECTION
  async connectDatabase() {
    const mongoUri =
      process.env.MONGO_URI ||
      process.env.MONGODB_URI;

    if (!mongoUri) {
      throw new Error(
        'MongoDB connection string was not found in .env'
      );
    }

    await mongoose.connect(mongoUri, {
      dbName: 'pakistanone_health',
      serverSelectionTimeoutMS: 10000,
    });

    console.log(
      'Health database connected successfully.'
    );
  }

  // WEBSITE DISCOVERY
  //
  // IMPORTANT:
  //
  // For now this function does NOT guess a website.
  //
  // If a website is already verified in our hospital
  // record, it returns it.
  //
  // Hospitals without websites are skipped until our
  // automatic source-discovery layer finds a verified
  // official source.
  //
  // We will connect the discovery crawler in the next step.
  async discoverHospitalWebsite(hospital) {
    if (
      hospital.website &&
      hospital.website.trim() !== ''
    ) {
      return hospital.website.trim();
    }

    return null;
  }

  // CLEAN ARRAY
  cleanArray(value) {
    if (!Array.isArray(value)) {
      return [];
    }

    return [
      ...new Set(
        value
          .map(item =>
            typeof item === 'string'
              ? item.trim()
              : item
          )
          .filter(Boolean)
      ),
    ];
  }

  // PROCESS ONE HOSPITAL
  async processHospital(hospital) {
    console.log(
      '\n======================================'
    );

    console.log(
      `Processing: ${hospital.name}`
    );

    console.log(
      '======================================'
    );


    // ---------------------------------------------------
    // STEP 1: Find website
    // ---------------------------------------------------

    const website =
      await this.discoverHospitalWebsite(hospital);


    if (!website) {
      console.log(
        '⚠️ No verified official website available.'
      );

      console.log(
        'Hospital will not be guessed or crawled.'
      );

      return {
        status: 'no-website',
        hospital: hospital.name,
      };
    }


    console.log(
      `Website: ${website}`
    );


    // ---------------------------------------------------
    // STEP 2: Generic crawler
    // ---------------------------------------------------

    let crawledData;

    try {
      crawledData =
        await this.crawlHealthWebsite(website);
    } catch (error) {
      console.log(
        `❌ Generic crawler failed for ${hospital.name}`
      );

      console.log(
        `Reason: ${error.message}`
      );

      return {
        status: 'crawl-failed',
        hospital: hospital.name,
        error: error.message,
      };
    }


    // ---------------------------------------------------
    // STEP 3: Prepare DB update
    // ---------------------------------------------------

    const updateData = {
      facilityId:
        hospital.facilityId,

      category:
        hospital.category || 'hospital',

      name:
        hospital.name,

      city:
        hospital.city || 'Abbottabad',

      website,

      lastCrawledAt:
        new Date(),
    };


    // IMPORTANT:
    // Only replace existing DB data when crawler actually
    // found something.
    //
    // This prevents empty crawler results from deleting
    // useful existing information.


    if (crawledData.address) {
      updateData.address =
        crawledData.address;
    } else if (hospital.address) {
      updateData.address =
        hospital.address;
    }


    const phones =
      this.cleanArray(crawledData.phones);

    if (phones.length > 0) {
      updateData.phones =
        phones;
    }


    const emails =
      this.cleanArray(crawledData.emails);

    if (emails.length > 0) {
      updateData.emails =
        emails;
    }


    const departments =
      this.cleanArray(
        crawledData.departments
      );

    if (departments.length > 0) {
      updateData.departments =
        departments;
    }


    const services =
      this.cleanArray(
        crawledData.services
      );

    if (services.length > 0) {
      updateData.services =
        services;
    }


    const sourceUrls =
      this.cleanArray(
        crawledData.crawledPages
      );

    if (sourceUrls.length > 0) {
      updateData.sourceUrls =
        sourceUrls;
    }


    // ---------------------------------------------------
    // STEP 4: Save/update
    // ---------------------------------------------------

    const saved =
      await this.HealthFacility.findOneAndUpdate(
        {
          facilityId:
            hospital.facilityId,
        },

        {
          $set: updateData,
        },

        {
          upsert: true,
          new: true,
          runValidators: true,
          setDefaultsOnInsert: true,
        }
      );


    console.log(
      `✅ Saved: ${saved.name}`
    );

    console.log(
      `Phones: ${saved.phones?.length || 0}`
    );

    console.log(
      `Emails: ${saved.emails?.length || 0}`
    );

    console.log(
      `Departments: ${saved.departments?.length || 0}`
    );

    console.log(
      `Services: ${saved.services?.length || 0}`
    );


    return {
      status: 'success',
      hospital: hospital.name,
    };
  }

  // MAIN
  async run() {
    const results = [];

    try {
      console.log(
        '\n======================================'
      );

      console.log(
        'ABBOTTABAD HOSPITAL CRAWLER'
      );

      console.log(
        '======================================'
      );


      // -------------------------------------------------
      // Load hospitals
      // -------------------------------------------------

      const hospitals =
        this.getAllAbbottabadHospitals();


      console.log(
        `\nHospitals to process: ${hospitals.length}`
      );


      // -------------------------------------------------
      // Connect DB
      // -------------------------------------------------

      console.log(
        '\nConnecting to MongoDB...'
      );

      await this.connectDatabase();

      console.log(
        `Database: ${mongoose.connection.name}`
      );

      console.log(
        `Collection: ${this.HealthFacility.collection.name}`
      );


      // -------------------------------------------------
      // Process hospitals
      // -------------------------------------------------

      for (let index = 0;
        index < hospitals.length;
        index++) {

        const hospital =
          hospitals[index];


        console.log(
          `\n[${index + 1}/${hospitals.length}]`
        );


        try {
          const result =
            await this.processHospital(hospital);

          results.push(result);
        } catch (error) {
          console.log(
            `❌ Error processing ${hospital.name}`
          );

          console.log(
            error.message
          );

          results.push({
            status: 'failed',
            hospital: hospital.name,
            error: error.message,
          });
        }
      }


      // -------------------------------------------------
      // Summary
      // -------------------------------------------------

      const successful =
        results.filter(
          result =>
            result.status === 'success'
        );

      const noWebsite =
        results.filter(
          result =>
            result.status === 'no-website'
        );

      const failed =
        results.filter(
          result =>
            result.status === 'failed' ||
            result.status === 'crawl-failed'
        );


      console.log(
        '\n======================================'
      );

      console.log(
        'CRAWL SUMMARY'
      );

      console.log(
        '======================================'
      );

      console.log(
        `Total hospitals: ${hospitals.length}`
      );

      console.log(
        `Successfully crawled: ${successful.length}`
      );

      console.log(
        `No verified website: ${noWebsite.length}`
      );

      console.log(
        `Failed: ${failed.length}`
      );


      if (noWebsite.length > 0) {
        console.log(
          '\nHospitals requiring website discovery:'
        );

        noWebsite.forEach(
          item =>
            console.log(
              `- ${item.hospital}`
            )
        );
      }


      console.log(
        '\n✅ Abbottabad hospital crawl completed.'
      );

    } catch (error) {
      console.error(
        '\n❌ Abbottabad crawler failed.'
      );

      console.error(
        error.stack || error.message
      );

      process.exitCode = 1;

    } finally {
      if (
        mongoose.connection.readyState !== 0
      ) {
        await mongoose.disconnect();

        console.log(
          '\nMongoDB disconnected.'
        );
      }
    }
  }
}

const instance = new CrawlAbbottabadHospitals();

instance.run();
