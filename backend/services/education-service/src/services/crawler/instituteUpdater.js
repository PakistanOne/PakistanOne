const Institute = require('../../models/Institute');

class InstituteUpdater {
  Institute = Institute;
  // SIMPLE FIELDS THE CRAWLER MAY EVENTUALLY UPDATE
  ALLOWED_CRAWLER_FIELDS = [
    'admissionOpenDate',
    'lastDateToApplyDate',
    'lastDateToApply',
    'entryTestDate',
    'admissionStatus',
    'feeStructure',
    'timings',
    'contact',
    'admissionsContact',
    'email'
  ];
  // PROTECTED ARRAY FIELDS
  //
  // Generic crawler is NOT allowed to automatically
  // replace these arrays.
  //
  // For now we only detect/report them.
  PROTECTED_ARRAY_FIELDS = [
    'scholarships',
    'programs',
    'coursesOffered'
  ];

  // CHECK WHETHER A VALUE IS USEFUL
  hasUsefulValue(value) {

    if (
      value === undefined ||
      value === null
    ) {
      return false;
    }

    if (
      typeof value === 'string' &&
      value.trim() === ''
    ) {
      return false;
    }

    if (
      Array.isArray(value) &&
      value.length === 0
    ) {
      return false;
    }

    return true;
  }

  // REMOVE EMPTY VALUES
  removeEmptyValues(data) {

    const cleanedData = {};

    if (
      !data ||
      typeof data !== 'object' ||
      Array.isArray(data)
    ) {
      return cleanedData;
    }

    Object.entries(data).forEach(
      ([key, value]) => {

        if (
          this.hasUsefulValue(value)
        ) {
          cleanedData[key] = value;
        }

      }
    );

    return cleanedData;
  }

  // KEEP ONLY SIMPLE ALLOWED FIELDS
  keepAllowedFields(data) {

    const allowedData = {};

    if (
      !data ||
      typeof data !== 'object'
    ) {
      return allowedData;
    }

    Object.entries(data).forEach(
      ([key, value]) => {

        if (
          this.ALLOWED_CRAWLER_FIELDS.includes(
            key
          )
        ) {
          allowedData[key] = value;
        }

      }
    );

    return allowedData;
  }

  // GET PROTECTED ARRAY DATA
  getProtectedArrayData(data) {

    const protectedData = {};

    if (
      !data ||
      typeof data !== 'object'
    ) {
      return protectedData;
    }

    Object.entries(data).forEach(
      ([key, value]) => {

        if (
          this.PROTECTED_ARRAY_FIELDS.includes(
            key
          ) &&
          Array.isArray(value) &&
          value.length > 0
        ) {
          protectedData[key] = value;
        }

      }
    );

    return protectedData;
  }

  // NORMALIZE TEXT
  normalizeText(value) {

    if (
      value === undefined ||
      value === null
    ) {
      return '';
    }

    return String(value)
      .trim()
      .toLowerCase()
      .replace(/\s+/g, ' ');
  }

  // NORMALIZE PHONE
  //
  // Examples:
  //
  // 0992-811720
  // 0992811720
  //
  // both become:
  //
  // 0992811720
  //
  // This helps us understand that formatting
  // differences do not necessarily mean the phone
  // number is actually different.
  normalizePhone(value) {

    if (
      !this.hasUsefulValue(value)
    ) {
      return '';
    }

    return String(value)
      .replace(/\D/g, '');
  }

  // NORMALIZE DATE
  normalizeDate(value) {

    if (
      !this.hasUsefulValue(value)
    ) {
      return '';
    }

    const date =
      new Date(value);

    if (
      Number.isNaN(
        date.getTime()
      )
    ) {
      return this.normalizeText(value);
    }

    return date.toISOString();
  }

  // CHECK WHETHER TWO VALUES ARE EQUIVALENT
  valuesAreEquivalent(fieldName, existingValue, crawlerValue) {

    if (
      !this.hasUsefulValue(existingValue) ||
      !this.hasUsefulValue(crawlerValue)
    ) {
      return false;
    }


    // ----------------------------------------------
    // PHONE / CONTACT FIELDS
    // ----------------------------------------------

    if (
      fieldName === 'contact' ||
      fieldName === 'admissionsContact'
    ) {

      const existingPhone =
        this.normalizePhone(
          existingValue
        );

      const crawlerPhone =
        this.normalizePhone(
          crawlerValue
        );


      // Sometimes existing contact text contains
      // words plus the same phone number.
      //
      // Example:
      //
      // "Directorate of Admissions: 0992-811720"
      //
      // vs
      //
      // "0992811720"

      return (
        existingPhone &&
        crawlerPhone &&
        (
          existingPhone === crawlerPhone ||
          existingPhone.includes(
            crawlerPhone
          ) ||
          crawlerPhone.includes(
            existingPhone
          )
        )
      );
    }


    // ----------------------------------------------
    // DATE FIELDS
    // ----------------------------------------------

    if (
      fieldName === 'admissionOpenDate' ||
      fieldName === 'lastDateToApplyDate' ||
      fieldName === 'entryTestDate'
    ) {

      return (
        this.normalizeDate(
          existingValue
        ) ===
        this.normalizeDate(
          crawlerValue
        )
      );
    }


    // ----------------------------------------------
    // NORMAL TEXT
    // ----------------------------------------------

    return (
      this.normalizeText(
        existingValue
      ) ===
      this.normalizeText(
        crawlerValue
      )
    );
  }

  // PREPARE SAFE UPDATE DATA
  //
  // This is kept for the existing COMSATS flow.
  //
  // It prepares approved, non-empty SIMPLE fields.
  //
  // Protected arrays never enter $set here.
  prepareSafeUpdateData(scrapedData) {

    const nonEmptyData =
      this.removeEmptyValues(
        scrapedData || {}
      );

    return this.keepAllowedFields(
      nonEmptyData
    );
  }

  // CREATE SAFE GENERIC CRAWLER PREVIEW
  //
  // IMPORTANT:
  //
  // This function DOES NOT update MongoDB.
  //
  // Each proposed simple field is placed into:
  //
  //
  //    MongoDB has no useful existing value.
  //    The crawler may fill it.
  //
  //
  //    MongoDB already has the same/equivalent value.
  //    Nothing needs changing.
  //
  //
  //    MongoDB already has a useful value,
  //    but crawler found something different.
  //
  //    We DO NOT automatically overwrite it.
  //
  // Protected arrays are placed into arraysDetected
  // for review only.
  createSafeUpdatePreview(existingInstitute, scrapedData) {

    if (
      !existingInstitute
    ) {
      throw new Error(
        'Cannot create preview: existing institute is missing.'
      );
    }


    const nonEmptyData =
      this.removeEmptyValues(
        scrapedData || {}
      );


    const simpleData =
      this.keepAllowedFields(
        nonEmptyData
      );


    const protectedArrays =
      this.getProtectedArrayData(
        nonEmptyData
      );


    const fieldsToAdd = {};
    const fieldsPreserved = {};
    const conflicts = {};


    Object.entries(
      simpleData
    ).forEach(
      ([fieldName, crawlerValue]) => {

        const existingValue =
          existingInstitute[
            fieldName
          ];


        // --------------------------------------------
        // CASE 1:
        // Database does not currently have useful data.
        // --------------------------------------------

        if (
          !this.hasUsefulValue(
            existingValue
          )
        ) {

          fieldsToAdd[
            fieldName
          ] = crawlerValue;

          return;
        }


        // --------------------------------------------
        // CASE 2:
        // Existing value and crawler value agree.
        // --------------------------------------------

        if (
          this.valuesAreEquivalent(
            fieldName,
            existingValue,
            crawlerValue
          )
        ) {

          fieldsPreserved[
            fieldName
          ] = {

            existing:
              existingValue,

            crawler:
              crawlerValue,

            reason:
              'Existing value is already equivalent to crawler value.'
          };

          return;
        }


        // --------------------------------------------
        // CASE 3:
        // Existing useful value is different.
        //
        // Do NOT overwrite automatically.
        // --------------------------------------------

        conflicts[
          fieldName
        ] = {

          existing:
            existingValue,

          crawler:
            crawlerValue,

          reason:
            'Existing useful value differs from crawler value. Automatic overwrite blocked.'
        };

      }
    );


    return {

      fieldsToAdd,

      fieldsPreserved,

      conflicts,

      arraysDetected: {

        scholarships:
          protectedArrays.scholarships ||
          [],

        programs:
          protectedArrays.programs ||
          [],

        coursesOffered:
          protectedArrays.coursesOffered ||
          []

      }

    };
  }

  // EXISTING SAFE UPDATE FUNCTION
  //
  // IMPORTANT:
  //
  // Keep this function for the existing COMSATS
  // dedicated scraper flow.
  //
  // It accepts approved simple data and performs
  // the existing $set behavior.
  //
  // Generic crawler data should NOT use this function.
  // Generic data should use:
  //
  // updateGenericInstituteSafely()
  //
  // below.
  async updateInstituteSafely(instituteId, scrapedData) {

    if (
      !instituteId
    ) {
      throw new Error(
        'Cannot update institute: institute ID is missing.'
      );
    }


    const safeData =
      this.prepareSafeUpdateData(
        scrapedData
      );


    const fieldsToUpdate =
      Object.keys(
        safeData
      );


    if (
      fieldsToUpdate.length === 0
    ) {

      console.log(
        'No safe/useful simple data found. Existing MongoDB data was left unchanged.'
      );

      return null;
    }


    console.log(
      `Fields approved for update: ${fieldsToUpdate.join(', ')}`
    );


    const updatedInstitute =
      await this.Institute.findByIdAndUpdate(
        instituteId,

        {
          $set: safeData
        },

        {
          returnDocument: 'after',
          runValidators: true
        }
      );


    if (
      !updatedInstitute
    ) {
      throw new Error(
        'Institute was not found in MongoDB.'
      );
    }


    console.log(
      `Safely updated: ${updatedInstitute.name}`
    );


    return updatedInstitute;
  }

  // GENERIC CRAWLER SAFE UPDATE
  //
  // THIS is the function the generic regex crawler
  // should use.
  //
  // Safety rule:
  //
  // - Missing MongoDB value
  //      → crawler may add it.
  //
  // - Existing equivalent value
  //      → preserve existing value.
  //
  // - Existing different useful value
  //      → preserve existing value.
  //      → report conflict.
  //      → DO NOT overwrite.
  //
  // - Protected arrays
  //      → NEVER automatically write.
  //
  // Therefore the MongoDB $set contains ONLY
  // preview.fieldsToAdd.
  async updateGenericInstituteSafely(instituteId, crawlerData) {

      if (
        !instituteId
      ) {
        throw new Error(
          'Cannot update generic institute: institute ID is missing.'
        );
      }


      // ------------------------------------------------
      // LOAD CURRENT DATABASE RECORD
      // ------------------------------------------------

      const existingInstitute =
        await this.Institute.findById(
          instituteId
        );


      if (
        !existingInstitute
      ) {
        throw new Error(
          'Cannot update generic institute: institute was not found in MongoDB.'
        );
      }


      // ------------------------------------------------
      // CREATE COMPARISON
      // ------------------------------------------------

      const preview =
        this.createSafeUpdatePreview(
          existingInstitute,
          crawlerData
        );


      console.log(
        '\n======================================'
      );

      console.log(
        'GENERIC SAFE UPDATE CHECK'
      );

      console.log(
        '======================================'
      );


      console.log(
        JSON.stringify(
          preview,
          null,
          2
        )
      );


      // ------------------------------------------------
      // REPORT CONFLICTS
      // ------------------------------------------------

      const conflictFields =
        Object.keys(
          preview.conflicts
        );


      if (
        conflictFields.length > 0
      ) {

        console.log(
          '\nConflicting existing fields preserved:'
        );

        console.log(
          conflictFields.join(', ')
        );

      }


      // ------------------------------------------------
      // REPORT PROTECTED ARRAYS
      // ------------------------------------------------

      const detectedArrayFields =
        Object.entries(
          preview.arraysDetected
        )
          .filter(
            ([, value]) =>
              Array.isArray(value) &&
              value.length > 0
          )
          .map(
            ([fieldName]) =>
              fieldName
          );


      if (
        detectedArrayFields.length > 0
      ) {

        console.log(
          '\nProtected arrays detected but NOT automatically updated:'
        );

        console.log(
          detectedArrayFields.join(', ')
        );

      }


      // ------------------------------------------------
      // ONLY MISSING FIELDS MAY BE WRITTEN
      // ------------------------------------------------

      const fieldsToAdd =
        preview.fieldsToAdd;


      const fieldNames =
        Object.keys(
          fieldsToAdd
        );


      if (
        fieldNames.length === 0
      ) {

        console.log(
          '\nNo missing MongoDB fields need to be added.'
        );

        console.log(
          'Existing institute data was left unchanged.'
        );


        return {
          updated: false,
          institute:
            existingInstitute,
          preview
        };
      }


      console.log(
        '\nFields approved for generic update:'
      );

      console.log(
        fieldNames.join(', ')
      );


      // ------------------------------------------------
      // DATABASE UPDATE
      // ------------------------------------------------
      //
      // CRITICAL:
      //
      // We write ONLY fieldsToAdd.
      //
      // We do NOT write:
      //
      // fieldsPreserved
      // conflicts
      // arraysDetected
      //
      // ------------------------------------------------

      const updatedInstitute =
        await this.Institute.findByIdAndUpdate(
          instituteId,

          {
            $set:
              fieldsToAdd
          },

          {
            returnDocument:
              'after',

            runValidators:
              true
          }
        );


      if (
        !updatedInstitute
      ) {
        throw new Error(
          'Generic update failed: institute was not found in MongoDB.'
        );
      }


      console.log(
        `\nGeneric institute safely updated: ${updatedInstitute.name}`
      );


      console.log(
        `Fields added: ${fieldNames.join(', ')}`
      );


      return {
        updated: true,
        institute:
          updatedInstitute,
        fieldsAdded:
          fieldNames,
        preview
      };
    }
}

const instance = new InstituteUpdater();

module.exports = {
  ALLOWED_CRAWLER_FIELDS: instance.ALLOWED_CRAWLER_FIELDS,
  PROTECTED_ARRAY_FIELDS: instance.PROTECTED_ARRAY_FIELDS,
  hasUsefulValue: instance.hasUsefulValue.bind(instance),
  removeEmptyValues: instance.removeEmptyValues.bind(instance),
  keepAllowedFields: instance.keepAllowedFields.bind(instance),
  getProtectedArrayData: instance.getProtectedArrayData.bind(instance),
  normalizeText: instance.normalizeText.bind(instance),
  normalizePhone: instance.normalizePhone.bind(instance),
  normalizeDate: instance.normalizeDate.bind(instance),
  valuesAreEquivalent: instance.valuesAreEquivalent.bind(instance),
  prepareSafeUpdateData: instance.prepareSafeUpdateData.bind(instance),
  createSafeUpdatePreview: instance.createSafeUpdatePreview.bind(instance),
  updateInstituteSafely: instance.updateInstituteSafely.bind(instance),
  updateGenericInstituteSafely: instance.updateGenericInstituteSafely.bind(instance),
};
