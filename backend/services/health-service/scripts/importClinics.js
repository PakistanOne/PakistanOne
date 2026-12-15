require('dotenv').config();
const mongoose = require('mongoose');
const connectDB = require('../config/db');
const {
  upsertHealthFacility,
} = require('../repositories/healthFacilityRepository');

class ImportClinics {
  connectDB = connectDB;
  upsertHealthFacility = upsertHealthFacility;

  // VALIDATION
  cleanText(value) {
    return String(value || '').trim();
  }

  validateClinicForImport(clinic) {
    const missing = [];

    if (!this.cleanText(clinic.facilityId)) {
      missing.push('facilityId');
    }

    if (!this.cleanText(clinic.name)) {
      missing.push('name');
    }

    if (!this.cleanText(clinic.city)) {
      missing.push('city');
    }

    if (!this.cleanText(clinic.address)) {
      missing.push('address');
    }

    if (
      !Array.isArray(clinic.phones) ||
      clinic.phones.length === 0
    ) {
      missing.push('phones');
    }

    if (
      !Array.isArray(clinic.services) ||
      clinic.services.length === 0
    ) {
      missing.push('services');
    }

    if (!this.cleanText(clinic.openingHours)) {
      missing.push('openingHours');
    }

    if (
      clinic.latitude == null ||
      clinic.longitude == null
    ) {
      missing.push('coordinates');
    }

    return {
      valid: missing.length === 0,
      missing,
    };
  }

  // SAFETY CHECKS
  hasSuspiciousData(clinic) {
    const website =
      this.cleanText(clinic.website).toLowerCase();

    const openingHours =
      this.cleanText(clinic.openingHours).toLowerCase();

    const emails =
      Array.isArray(clinic.emails)
        ? clinic.emails.map(email =>
            this.cleanText(email).toLowerCase()
          )
        : [];

    // Do not mistake third-party profiles
    // for official clinic websites.
    const blockedWebsiteDomains = [
      'instacare.pk',
      'lookup.pk',
      'marham.pk',
      'oladoc.com',
      'healthwire.pk',
      'facebook.com',
      'instagram.com',
      'twitter.com',
      'x.com',
      'linkedin.com',
    ];

    if (
      website &&
      blockedWebsiteDomains.some(domain =>
        website.includes(domain)
      )
    ) {
      return {
        suspicious: true,
        reason:
          'Third-party/social URL found in website field.',
      };
    }

    // Platform email must not become clinic email.
    const blockedEmailDomains = [
      '@instacare.pk',
      '@lookup.pk',
      '@marham.pk',
      '@oladoc.com',
      '@healthwire.pk',
    ];

    if (
      emails.some(email =>
        blockedEmailDomains.some(domain =>
          email.endsWith(domain)
        )
      )
    ) {
      return {
        suspicious: true,
        reason:
          'Platform email found in clinic email field.',
      };
    }

    // Reject obviously broken timing values.
    if (
      openingHours.includes('best pulmonologist') ||
      openingHours.includes('best doctor')
    ) {
      return {
        suspicious: true,
        reason:
          'Opening hours contain unrelated page content.',
      };
    }

    return {
      suspicious: false,
      reason: null,
    };
  }

  // IMPORT ONE CLINIC
  async saveClinic(clinic) {
    // Force category so this script cannot
    // accidentally create a hospital record.
    const clinicData = {
      ...clinic,
      category: 'clinic',
    };

    const validation =
      this.validateClinicForImport(clinicData);

    if (!validation.valid) {
      console.log(
        `⏭️ SKIPPED: ${clinicData.name}`
      );

      console.log(
        `   Missing: ${validation.missing.join(', ')}`
      );

      return {
        status: 'skipped',
      };
    }

    const safety =
      this.hasSuspiciousData(clinicData);

    if (safety.suspicious) {
      console.log(
        `🚫 REJECTED: ${clinicData.name}`
      );

      console.log(
        `   Reason: ${safety.reason}`
      );

      return {
        status: 'rejected',
      };
    }

    await this.upsertHealthFacility(
      clinicData
    );

    console.log(
      `✅ SAVED: ${clinicData.name}`
    );

    return {
      status: 'saved',
    };
  }

  // FINAL IMPORT
  async importClinics(clinics = []) {
    console.log(
      '\n======================================'
    );
    console.log('CLINIC DATABASE IMPORT');
    console.log(
      '======================================'
    );

    if (!Array.isArray(clinics)) {
      throw new Error(
        'Clinic list must be an array.'
      );
    }

    if (clinics.length === 0) {
      console.log(
        '\nNo validated clinics supplied.'
      );

      console.log(
        'MongoDB will NOT be changed.'
      );

      return;
    }

    await this.connectDB();

    let saved = 0;
    let skipped = 0;
    let rejected = 0;
    let failed = 0;

    try {
      for (const clinic of clinics) {
        try {
          const result =
            await this.saveClinic(clinic);

          if (
            result.status === 'saved'
          ) {
            saved++;
          } else if (
            result.status === 'rejected'
          ) {
            rejected++;
          } else {
            skipped++;
          }
        } catch (error) {
          failed++;

          console.error(
            `❌ FAILED: ${
              clinic?.name ||
              'Unknown clinic'
            }`
          );

          console.error(
            `   ${error.message}`
          );
        }
      }

      console.log(
        '\n======================================'
      );
      console.log('IMPORT SUMMARY');
      console.log(
        '======================================'
      );

      console.log(`Saved:    ${saved}`);
      console.log(`Skipped:  ${skipped}`);
      console.log(`Rejected: ${rejected}`);
      console.log(`Failed:   ${failed}`);

      console.log(
        '======================================'
      );
    } finally {
      await mongoose.connection.close();

      console.log(
        '\nMongoDB connection closed.'
      );
    }
  }
}

const instance = new ImportClinics();

module.exports = {
  importClinics: instance.importClinics.bind(instance),
  saveClinic: instance.saveClinic.bind(instance),
  validateClinicForImport: instance.validateClinicForImport.bind(instance),
  hasSuspiciousData: instance.hasSuspiciousData.bind(instance),
};

// IMPORTANT
//
// Do NOT put raw crawler output directly here.
//
// Later we will pass only clinics that have
// successfully completed enrichment + validation.
//
// Running this file by itself currently performs
// a SAFE EMPTY IMPORT and changes nothing.
//
if (require.main === module) {
  instance.importClinics([])
    .catch(error => {
      console.error(
        '\nClinic import failed:',
        error.message
      );

      process.exit(1);
    });
}
