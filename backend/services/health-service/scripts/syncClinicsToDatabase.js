require('dotenv').config();
const mongoose = require('mongoose');
const connectDB = require('../config/db');
const HealthFacility = require('../models/HealthFacility');
const {
  crawlKPHCCClinics,
  toHealthFacilityData,
} = require('../crawlers/KPHCCClinicCrawler');
const {
  discoverClinicSources,
} = require('../crawlers/ClinicSourceDiscovery');
const {
  upsertHealthFacility,
  findFacilityById,
} = require('../repositories/healthFacilityRepository');

class SyncClinicsToDatabase {
  connectDB = connectDB;
  HealthFacility = HealthFacility;
  crawlKPHCCClinics = crawlKPHCCClinics;
  toHealthFacilityData = toHealthFacilityData;
  discoverClinicSources = discoverClinicSources;
  upsertHealthFacility = upsertHealthFacility;
  findFacilityById = findFacilityById;
  // CONFIG
  CITY = 'Abbottabad';
  MAX_PAGES = 30;
  /*
   * IMPORTANT
   *
   * false = ACTUAL DATABASE WRITE
   *
   * Ab hum dry-run successfully test kar chuke hain,
   * isliye ab write mode enable hai.
   */
  DRY_RUN = false;

  // HELPERS
  unique(values = []) {
    return [
      ...new Set(
        values.filter(Boolean)
      ),
    ];
  }

  normalize(value) {
    return String(value || '')
      .trim()
      .toLowerCase();
  }

  // SAFETY VALIDATION
  validateClinicBeforeSave(clinic) {

    if (!clinic) {
      throw new Error(
        'Clinic record is missing.'
      );
    }

    if (!clinic.facilityId) {
      throw new Error(
        'facilityId is missing.'
      );
    }

    if (!clinic.name) {
      throw new Error(
        'Clinic name is missing.'
      );
    }

    if (
      this.normalize(clinic.city) !==
      this.normalize(this.CITY)
    ) {
      throw new Error(
        `Rejected because city is "${clinic.city}", not "${this.CITY}".`
      );
    }

    if (
      this.normalize(clinic.category) !==
      'clinic'
    ) {
      throw new Error(
        `Rejected because category is "${clinic.category}", not "clinic".`
      );
    }

    return true;
  }

  // PROCESS ONE CLINIC
  async processClinic(clinic) {

    console.log('\n======================================');
    console.log(`PROCESSING: ${clinic.name}`);
    console.log('======================================');

    this.validateClinicBeforeSave(
      clinic
    );


    console.log(
      'Facility ID:',
      clinic.facilityId
    );

    console.log(
      'City:',
      clinic.city
    );

    console.log(
      'Address:',
      clinic.address ||
      'Not available'
    );


    // ===================================================
    // CHECK EXISTING DATABASE RECORD
    // ===================================================

    const existing =
      await this.findFacilityById(
        clinic.facilityId
      );


    if (existing) {

      /*
       * EXTRA SAFETY:
       *
       * If the same facilityId already belongs
       * to a hospital or another category,
       * DO NOT overwrite it.
       */

      if (
        this.normalize(existing.category) !==
        'clinic'
      ) {

        throw new Error(
          `SAFETY BLOCK: facilityId "${clinic.facilityId}" already belongs to category "${existing.category}".`
        );
      }


      console.log(
        'Database action: UPDATE existing clinic'
      );

    } else {

      console.log(
        'Database action: INSERT new clinic'
      );
    }


    // ===================================================
    // AUTOMATIC SOURCE DISCOVERY
    // ===================================================

    let discovery = null;


    try {

      discovery =
        await this.discoverClinicSources(
          clinic
        );

    } catch (error) {

      /*
       * Source discovery failure should NOT
       * destroy the KPHCC clinic record.
       *
       * We can still save trusted KPHCC data.
       */

      console.warn(
        `⚠️ Source discovery failed: ${error.message}`
      );
    }


    const verifiedSources =
      discovery?.verifiedSources || [];

    const verifiedSourceUrls =
      discovery?.verifiedSourceUrls || [];


    // ===================================================
    // SOURCE URLS
    // ===================================================

    const sourceUrls =
      this.unique([
        ...(clinic.sourceUrls || []),
        ...verifiedSourceUrls,
      ]);


    // ===================================================
    // BUILD FINAL DATABASE RECORD
    // ===================================================

    const data = {

      ...clinic,

      /*
       * Explicitly preserve the clinic category.
       */
      category: 'clinic',

      /*
       * Strictly preserve selected city.
       */
      city: this.CITY,

      sourceUrls,

      lastCrawledAt:
        new Date(),
    };


    // ===================================================
    // FINAL SAFETY CHECK
    // ===================================================

    this.validateClinicBeforeSave(
      data
    );


    console.log('\n--------------------------------------');
    console.log('RECORD READY FOR DATABASE');
    console.log('--------------------------------------');

    console.log(
      'Name:',
      data.name
    );

    console.log(
      'Facility ID:',
      data.facilityId
    );

    console.log(
      'Category:',
      data.category
    );

    console.log(
      'City:',
      data.city
    );

    console.log(
      'Address:',
      data.address ||
      'Not available'
    );

    console.log(
      'Phones:',
      data.phones?.length
        ? data.phones
        : 'Not available'
    );

    console.log(
      'Emails:',
      data.emails?.length
        ? data.emails
        : 'Not available'
    );

    console.log(
      'Verified external sources:',
      verifiedSources.length
    );

    console.log(
      'Source URLs:',
      sourceUrls
    );


    // ===================================================
    // OPTIONAL DRY RUN PROTECTION
    // ===================================================

    if (this.DRY_RUN) {

      console.log(
        '\n🧪 DRY RUN: MongoDB NOT changed.'
      );

      return {
        action:
          existing
            ? 'would-update'
            : 'would-insert',

        saved: false,

        verifiedSources:
          verifiedSources.length,
      };
    }


    // ===================================================
    // SAVE / UPDATE DATABASE
    // ===================================================

    const saved =
      await this.upsertHealthFacility(
        data
      );


    if (!saved) {

      throw new Error(
        'upsertHealthFacility returned no record.'
      );
    }


    // ===================================================
    // READ BACK FROM DATABASE
    // ===================================================

    const verified =
      await this.findFacilityById(
        data.facilityId
      );


    if (!verified) {

      throw new Error(
        'Clinic was written but could not be read back from MongoDB.'
      );
    }


    // ===================================================
    // VERIFY SAVED IDENTITY
    // ===================================================

    if (
      verified.facilityId !==
      data.facilityId
    ) {

      throw new Error(
        'Saved facilityId does not match expected facilityId.'
      );
    }


    if (
      this.normalize(verified.category) !==
      'clinic'
    ) {

      throw new Error(
        'Saved record is not category "clinic".'
      );
    }


    if (
      this.normalize(verified.city) !==
      this.normalize(this.CITY)
    ) {

      throw new Error(
        `Saved clinic city is not ${this.CITY}.`
      );
    }


    console.log('\n✅ DATABASE WRITE VERIFIED');

    console.log(
      'MongoDB ID:',
      verified._id
    );

    console.log(
      'Facility ID:',
      verified.facilityId
    );

    console.log(
      'Name:',
      verified.name
    );

    console.log(
      'Category:',
      verified.category
    );

    console.log(
      'City:',
      verified.city
    );


    return {

      action:
        existing
          ? 'updated'
          : 'inserted',

      saved: true,

      verifiedSources:
        verifiedSources.length,

      record:
        verified,
    };
  }

  // MAIN
  async run() {

    let databaseConnected = false;


    try {

      console.log('\n======================================');
      console.log('CLINIC DATABASE SYNC');
      console.log('======================================');

      console.log(
        `Mode: ${
          this.DRY_RUN
            ? 'DRY RUN'
            : 'DATABASE WRITE'
        }`
      );

      console.log(
        `City: ${this.CITY}`
      );


      // =================================================
      // 1. FETCH AUTOMATICALLY FROM KPHCC
      // =================================================

      console.log(
        '\nFetching clinics automatically from KPHCC...'
      );


      const rawClinics =
        await this.crawlKPHCCClinics({
          city: this.CITY,
          maxPages: this.MAX_PAGES,
        });


      const clinics =
        rawClinics.map(
          this.toHealthFacilityData
        );


      console.log(
        `\nClinics received from KPHCC: ${clinics.length}`
      );


      if (!clinics.length) {

        console.log(
          'No clinics found. Nothing will be saved.'
        );

        return;
      }


      // =================================================
      // 2. STRICT ABBOTTABAD + CLINIC FILTER
      // =================================================

      const acceptedClinics =
        clinics.filter(
          clinic =>
            this.normalize(clinic.city) ===
              this.normalize(this.CITY) &&
            this.normalize(clinic.category) ===
              'clinic'
        );


      const rejectedCount =
        clinics.length -
        acceptedClinics.length;


      console.log(
        `${this.CITY} clinic records accepted: ${acceptedClinics.length}`
      );

      console.log(
        `Rejected before database: ${rejectedCount}`
      );


      if (!acceptedClinics.length) {

        throw new Error(
          'No valid Abbottabad clinic records passed safety validation.'
        );
      }


      // =================================================
      // 3. CHECK DUPLICATE FACILITY IDs IN CRAWLER RESULT
      // =================================================

      const seenIds =
        new Set();

      const duplicateIds =
        [];


      for (
        const clinic
        of acceptedClinics
      ) {

        if (
          seenIds.has(
            clinic.facilityId
          )
        ) {

          duplicateIds.push(
            clinic.facilityId
          );

        } else {

          seenIds.add(
            clinic.facilityId
          );
        }
      }


      if (
        duplicateIds.length > 0
      ) {

        throw new Error(
          `Duplicate facilityId(s) found before database write: ${this.unique(duplicateIds).join(', ')}`
        );
      }


      console.log(
        '✅ No duplicate facility IDs in crawler result.'
      );


      // =================================================
      // 4. CONNECT MONGODB
      // =================================================

      if (!this.DRY_RUN) {

        console.log(
          '\nConnecting to MongoDB...'
        );


        await this.connectDB();

        await this.HealthFacility.init();

        databaseConnected = true;


        console.log(
          '✅ MongoDB connected'
        );

      } else {

        console.log(
          '\n🧪 DRY RUN: MongoDB connection skipped.'
        );
      }


      // =================================================
      // 5. PROCESS RECORDS
      // =================================================

      let insertedCount = 0;

      let updatedCount = 0;

      let failedCount = 0;

      let verifiedSourceCount = 0;


      for (
        let index = 0;
        index < acceptedClinics.length;
        index++
      ) {

        const clinic =
          acceptedClinics[index];


        console.log('\n\n######################################');

        console.log(
          `CLINIC ${index + 1} OF ${acceptedClinics.length}`
        );

        console.log(
          '######################################'
        );


        try {

          const result =
            await this.processClinic(
              clinic
            );


          if (
            result.action ===
            'inserted'
          ) {

            insertedCount++;
          }


          if (
            result.action ===
            'updated'
          ) {

            updatedCount++;
          }


          if (
            result.verifiedSources > 0
          ) {

            verifiedSourceCount++;
          }

        } catch (error) {

          failedCount++;


          console.error(
            `\n❌ ${clinic.name} FAILED`
          );

          console.error(
            error.message
          );
        }
      }


      // =================================================
      // 6. DATABASE VERIFICATION
      // =================================================

      let databaseClinicCount =
        null;


      if (!this.DRY_RUN) {

        databaseClinicCount =
          await this.HealthFacility.countDocuments({
            category: 'clinic',
            city: this.CITY,
          });


        console.log(
          `\nClinics currently in MongoDB for ${this.CITY}: ${databaseClinicCount}`
        );
      }


      // =================================================
      // FINAL SUMMARY
      // =================================================

      console.log('\n======================================');

      console.log(
        'CLINIC DATABASE SYNC SUMMARY'
      );

      console.log(
        '======================================'
      );


      console.log(
        `KPHCC records received: ${clinics.length}`
      );

      console.log(
        `Valid ${this.CITY} clinics: ${acceptedClinics.length}`
      );

      console.log(
        `Rejected before write: ${rejectedCount}`
      );

      console.log(
        `Inserted: ${insertedCount}`
      );

      console.log(
        `Updated: ${updatedCount}`
      );

      console.log(
        `Failed: ${failedCount}`
      );

      console.log(
        `Clinics with verified external source: ${verifiedSourceCount}`
      );


      if (
        databaseClinicCount !== null
      ) {

        console.log(
          `${this.CITY} clinics now in MongoDB: ${databaseClinicCount}`
        );
      }


      if (
        failedCount === 0
      ) {

        console.log(
          '\n✅ CLINIC DATABASE SYNC COMPLETED SUCCESSFULLY'
        );

      } else {

        console.log(
          '\n⚠️ SYNC COMPLETED WITH SOME FAILURES'
        );
      }


    } finally {

      if (
        databaseConnected &&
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

const instance = new SyncClinicsToDatabase();

// START
instance.run().catch(error => {

  console.error(
    '\n❌ Clinic database sync failed.'
  );

  console.error(
    'Error:',
    error.stack ||
    error.message
  );

  process.exitCode = 1;
});
