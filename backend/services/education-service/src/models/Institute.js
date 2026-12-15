const mongoose = require('mongoose');

class InstituteModel {
  /*
    Data source schema

    This records where information came from.

    Examples:
      - Official university website
      - Official PDF
      - Web scraping
      - Manual database entry
      - Estimated/dummy data

    This is important because the application should distinguish
    verified official information from estimated information.
  */
  dataSourceSchema = new mongoose.Schema({
    sourceType: {
      type: String,
      enum: [
        'official-website',
        'official-pdf',
        'scraped',
        'manual',
        'estimated',
        'unknown'
      ],
      default: 'unknown'
    },

    sourceTitle: {
      type: String,
      default: '',
      trim: true
    },

    sourceUrl: {
      type: String,
      default: '',
      trim: true
    },

    lastVerifiedAt: {
      type: Date,
      default: null
    },

    notes: {
      type: String,
      default: '',
      trim: true
    }
  }, {
    _id: false
  });
  /*
    University merit formula schema

    Different universities calculate merit differently.

    Example:
      COMSATS:
        Matric       = 10%
        Intermediate = 40%
        Entry Test   = 50%

    Another university may use a different formula.
  */
  meritFormulaSchema = new mongoose.Schema({
    matricWeight: {
      type: Number,
      default: null,
      min: 0,
      max: 100
    },

    intermediateWeight: {
      type: Number,
      default: null,
      min: 0,
      max: 100
    },

    entryTestWeight: {
      type: Number,
      default: null,
      min: 0,
      max: 100
    },

    interviewWeight: {
      type: Number,
      default: null,
      min: 0,
      max: 100
    },

    otherWeight: {
      type: Number,
      default: null,
      min: 0,
      max: 100
    },

    notes: {
      type: String,
      default: '',
      trim: true
    },

    source: {
      type: this.dataSourceSchema,
      default: undefined
    }
  }, {
    _id: false
  });
  /*
    Program fee details

    The existing "fee" field is kept for compatibility.

    This detailed structure allows the application to explain:
      - Normal semester fee
      - One-time admission fee
      - First-semester total
      - Other charges
  */
  feeDetailsSchema = new mongoose.Schema({
    currency: {
      type: String,
      default: 'PKR',
      trim: true
    },

    academicSession: {
      type: String,
      default: '',
      trim: true
    },

    feeFrequency: {
      type: String,
      enum: [
        'per-semester',
        'monthly',
        'annual',
        'one-time',
        'other',
        'unknown'
      ],
      default: 'unknown'
    },

    tuitionFee: {
      type: Number,
      default: null,
      min: 0
    },

    registrationFee: {
      type: Number,
      default: null,
      min: 0
    },

    admissionFee: {
      type: Number,
      default: null,
      min: 0
    },

    securityFee: {
      type: Number,
      default: null,
      min: 0
    },

    otherCharges: {
      type: Number,
      default: null,
      min: 0
    },

    semesterTotal: {
      type: Number,
      default: null,
      min: 0
    },

    firstSemesterTotal: {
      type: Number,
      default: null,
      min: 0
    },

    notes: {
      type: String,
      default: '',
      trim: true
    },

    source: {
      type: this.dataSourceSchema,
      default: undefined
    }
  }, {
    _id: false
  });
  /*
    Previous closing merit

    This allows the Best Option feature to estimate whether the
    user's calculated aggregate is competitive.

    It must be clearly shown as previous merit, not a guarantee.
  */
  closingMeritSchema = new mongoose.Schema({
    academicSession: {
      type: String,
      required: true,
      trim: true
    },

    meritValue: {
      type: Number,
      required: true,
      min: 0,
      max: 100
    },

    meritType: {
      type: String,
      enum: [
        'aggregate-percentage',
        'percentage',
        'test-score',
        'other'
      ],
      default: 'aggregate-percentage'
    },

    listNumber: {
      type: Number,
      default: null,
      min: 1
    },

    notes: {
      type: String,
      default: '',
      trim: true
    },

    source: {
      type: this.dataSourceSchema,
      default: undefined
    }
  }, {
    _id: false
  });
  /*
    Program schema

    This stores university and program requirements.

    The marks entered by the user are not stored here.
    The backend will later compare the user's information
    with these program requirements.
  */
  programSchema = new mongoose.Schema({
    name: {
      type: String,
      required: true,
      trim: true
    },

    /*
      General field of study.

      Examples:
        Computer Science
        Engineering
        Business
        Medical Sciences
        Social Sciences
    */
    field: {
      type: String,
      default: '',
      trim: true
    },

    department: {
      type: String,
      default: '',
      trim: true
    },

    degreeLevel: {
      type: String,
      enum: [
        'undergraduate',
        'graduate',
        'postgraduate',
        'diploma',
        'certificate',
        'unknown'
      ],
      default: 'unknown'
    },

    durationYears: {
      type: Number,
      default: null,
      min: 0
    },

    /*
      Minimum Matric percentage.

      null means the official source did not specify a separate
      minimum Matric percentage.

      Do not use 0 for unknown requirements.
    */
    minMatricPercentage: {
      type: Number,
      default: null,
      min: 0,
      max: 100
    },

    /*
      Minimum Intermediate/HSSC percentage.
    */
    minIntermediatePercentage: {
      type: Number,
      default: null,
      min: 0,
      max: 100
    },

    /*
      Minimum entry-test percentage.

      null means no official fixed minimum score was found.
      The test may still be required and used in merit calculation.
    */
    minEntryTestPercentage: {
      type: Number,
      default: null,
      min: 0,
      max: 100
    },

    /*
      Existing field kept for compatibility with current Atlas data.

      Later, existing values can be migrated into the correct field,
      such as minIntermediatePercentage or previousClosingMerits.
    */
    minMarksRequired: {
      type: Number,
      default: null,
      min: 0,
      max: 100
    },

    /*
      Intermediate groups or backgrounds that can apply.

      Examples:
        FSc Pre-Engineering
        ICS
        FSc Pre-Medical
        FA
        ICom
    */
    eligibleIntermediateGroups: {
      type: [String],
      default: []
    },

    /*
      Required subjects.

      Example:
        Mathematics
        Physics
        Chemistry
        Biology
    */
    requiredSubjects: {
      type: [String],
      default: []
    },

    additionalEligibilityRequirements: {
      type: [String],
      default: []
    },

    /*
      Whether students waiting for their complete result may apply.
    */
    resultAwaitingAllowed: {
      type: Boolean,
      default: false
    },

    /*
      How result-awaiting students should provide marks.

      Example:
        COMSATS may use first-year marks for HSSC
        result-awaiting candidates.
    */
    resultAwaitingRule: {
      type: String,
      enum: [
        'first-year-marks',
        'expected-complete-marks',
        'provisional-result',
        'not-allowed',
        'unknown'
      ],
      default: 'unknown'
    },

    resultAwaitingNotes: {
      type: String,
      default: '',
      trim: true
    },

    /*
      Entry-test information.
    */
    entryTestRequired: {
      type: Boolean,
      default: false
    },

    acceptedEntryTests: {
      type: [String],
      default: []
    },

    entryTestNotes: {
      type: String,
      default: '',
      trim: true
    },

    /*
      University-specific merit formula.
    */
    meritFormula: {
      type: this.meritFormulaSchema,
      default: undefined
    },

    /*
      Previous merit values for estimating eligibility.

      Previous closing merit is not a guarantee of current admission.
    */
    previousClosingMerits: {
      type: [this.closingMeritSchema],
      default: []
    },

    /*
      Existing semester fee field kept for compatibility
      with current Atlas documents.
    */
    fee: {
      type: Number,
      default: null,
      min: 0
    },

    /*
      Detailed fees.
    */
    feeDetails: {
      type: this.feeDetailsSchema,
      default: undefined
    },

    admissionStatus: {
      type: String,
      enum: [
        'open',
        'closed',
        'upcoming',
        'unknown'
      ],
      default: 'unknown'
    },

    admissionOpenDate: {
      type: Date,
      default: null
    },

    lastDateToApplyDate: {
      type: Date,
      default: null
    },

    entryTestDate: {
      type: Date,
      default: null
    },

    meritListDate: {
      type: Date,
      default: null
    },

    applicationLink: {
      type: String,
      default: '',
      trim: true
    },

    /*
      Set false if a program exists in old information
      but is not currently being offered.
    */
    isCurrentlyOffered: {
      type: Boolean,
      default: true
    },

    /*
      Source of program eligibility/admission information.
    */
    source: {
      type: this.dataSourceSchema,
      default: undefined
    }
  }, {
    _id: false
  });
  /*
    Scholarship schema

    Scholarships may be:
      - Merit-based
      - Need-based
      - Sports-based
      - Special category
      - Other
  */
  scholarshipSchema = new mongoose.Schema({
    name: {
      type: String,
      required: true,
      trim: true
    },

    description: {
      type: String,
      default: '',
      trim: true
    },

    type: {
      type: String,
      enum: [
        'merit',
        'need-based',
        'sports',
        'special',
        'other'
      ],
      default: 'other'
    },

    eligibilityCriteria: {
      type: [String],
      default: []
    },

    minMatricPercentage: {
      type: Number,
      default: null,
      min: 0,
      max: 100
    },

    minIntermediatePercentage: {
      type: Number,
      default: null,
      min: 0,
      max: 100
    },

    minAggregatePercentage: {
      type: Number,
      default: null,
      min: 0,
      max: 100
    },

    maxFamilyIncome: {
      type: Number,
      default: null,
      min: 0
    },

    /*
      Existing field kept for compatibility.
    */
    minPercentage: {
      type: Number,
      default: null,
      min: 0,
      max: 100
    },

    awardType: {
      type: String,
      enum: [
        'percentage-discount',
        'fixed-amount',
        'full-tuition',
        'partial-tuition',
        'stipend',
        'other',
        'unknown'
      ],
      default: 'unknown'
    },

    awardValue: {
      type: Number,
      default: null,
      min: 0
    },

    /*
      Existing fields kept for compatibility.
    */
    discountType: {
      type: String,
      enum: [
        'percentage',
        'fixed',
        'full',
        'other'
      ],
      default: 'other'
    },

    discountValue: {
      type: Number,
      default: null,
      min: 0
    },

    coverageDetails: {
      type: String,
      default: '',
      trim: true
    },

    /*
      Empty array means the scholarship may apply
      to all programs.
    */
    applicablePrograms: {
      type: [String],
      default: []
    },

    applicationLink: {
      type: String,
      default: '',
      trim: true
    },

    applicationProcedure: {
      type: String,
      default: '',
      trim: true
    },

    deadline: {
      type: Date,
      default: null
    },

    isAvailable: {
      type: Boolean,
      default: true
    },

    source: {
      type: this.dataSourceSchema,
      default: undefined
    }
  }, {
    _id: false
  });
  /*
    Fee structure for schools, colleges, and coaching centers.

    Schools:
      junior, middle, high

    Colleges:
      intermediate, bachelor, bsPrograms

    Coaching centers:
      matric, fsc, entryTest
  */
  feeStructureSchema = new mongoose.Schema({
    junior: {
      type: String,
      default: ''
    },

    middle: {
      type: String,
      default: ''
    },

    high: {
      type: String,
      default: ''
    },

    intermediate: {
      type: String,
      default: ''
    },

    bachelor: {
      type: String,
      default: ''
    },

    bsPrograms: {
      type: String,
      default: ''
    },

    matric: {
      type: String,
      default: ''
    },

    fsc: {
      type: String,
      default: ''
    },

    entryTest: {
      type: String,
      default: ''
    }
  }, {
    _id: false
  });
  /*
    Coaching-center session timings.
  */
  sessionTimingSchema = new mongoose.Schema({
    months: {
      type: String,
      default: ''
    },

    shift: {
      type: String,
      default: ''
    },

    classTime: {
      type: String,
      default: ''
    },

    singleClassDuration: {
      type: String,
      default: ''
    }
  }, {
    _id: false
  });
  timingsSchema = new mongoose.Schema({
    regularSession: {
      type: this.sessionTimingSchema,
      default: undefined
    },

    vacationSession: {
      type: this.sessionTimingSchema,
      default: undefined
    }
  }, {
    _id: false
  });
  /*
    Admission update schema

    Scraped or manually entered admission notices can be stored here.
  */
  admissionUpdateSchema = new mongoose.Schema({
    updateType: {
      type: String,
      enum: [
        'admission-open',
        'application-deadline',
        'entry-test',
        'merit-list',
        'scholarship',
        'general-notice',
        'other'
      ],
      default: 'other'
    },

    title: {
      type: String,
      required: true,
      trim: true
    },

    description: {
      type: String,
      default: '',
      trim: true
    },

    eventDate: {
      type: Date,
      default: null
    },

    sourceUrl: {
      type: String,
      default: '',
      trim: true
    },

    fetchedAt: {
      type: Date,
      default: null
    },

    isActive: {
      type: Boolean,
      default: true
    }
  }, {
    _id: false
  });
  /*
    Web-scraping metadata

    This can be enabled only for COMSATS initially.
  */
  scrapingMetadataSchema = new mongoose.Schema({
    enabled: {
      type: Boolean,
      default: false
    },

    sourceUrls: {
      type: [String],
      default: []
    },

    lastScrapedAt: {
      type: Date,
      default: null
    },

    lastScrapeStatus: {
      type: String,
      enum: [
        'success',
        'failed',
        'never-run'
      ],
      default: 'never-run'
    },

    lastScrapeMessage: {
      type: String,
      default: '',
      trim: true
    }
  }, {
    _id: false
  });
  /*
    Main institute schema
  */
  instituteSchema = new mongoose.Schema({
    name: {
      type: String,
      required: true,
      trim: true
    },

    category: {
      type: String,
      required: true,
      enum: [
        'school',
        'college',
        'university',
        'coaching'
      ],
      lowercase: true,
      trim: true
    },

    address: {
      type: String,
      default: '',
      trim: true
    },

    area: {
      type: String,
      default: '',
      trim: true
    },

    city: {
      type: String,
      default: 'Abbottabad',
      trim: true
    },

    province: {
      type: String,
      default: 'Khyber Pakhtunkhwa',
      trim: true
    },

    country: {
      type: String,
      default: 'Pakistan',
      trim: true
    },

    contact: {
      type: String,
      default: '',
      trim: true
    },

    admissionsContact: {
      type: String,
      default: '',
      trim: true
    },

    website: {
      type: String,
      default: '',
      trim: true
    },
    imageUrl: {
    type: String,
    default: '',
    trim: true
  },

    email: {
      type: String,
      default: '',
      trim: true,
      lowercase: true
    },

    /*
      Institute coordinates stored in MongoDB.

      The user's coordinates will come from the mobile phone.
    */
    latitude: {
      type: Number,
      required: true,
      min: -90,
      max: 90
    },

    longitude: {
      type: Number,
      required: true,
      min: -180,
      max: 180
    },

    programs: {
      type: [this.programSchema],
      default: []
    },

    scholarships: {
      type: [this.scholarshipSchema],
      default: []
    },

    admissionInfo: {
      type: String,
      default: '',
      trim: true
    },

    /*
      Human-readable fee description kept for normal display.
    */
    feeRange: {
      type: String,
      default: '',
      trim: true
    },

    /*
      Existing text field kept for compatibility with current data.
    */
    lastDateToApply: {
      type: String,
      default: '',
      trim: true
    },

    admissionOpenDate: {
      type: Date,
      default: null
    },

    lastDateToApplyDate: {
      type: Date,
      default: null
    },

    entryTestDate: {
      type: Date,
      default: null
    },

    meritListDate: {
      type: Date,
      default: null
    },

    admissionStatus: {
      type: String,
      enum: [
        'open',
        'closed',
        'upcoming',
        'unknown'
      ],
      default: 'unknown'
    },

    applicationPortalUrl: {
      type: String,
      default: '',
      trim: true
    },

    /*
      Notices obtained through scraping or manual updates.
    */
    admissionUpdates: {
      type: [this.admissionUpdateSchema],
      default: []
    },

    /*
      Mainly used for schools, colleges, and coaching centres.
      It remains undefined for universities unless required.
    */
    feeStructure: {
      type: this.feeStructureSchema,
      default: undefined
    },

    coursesOffered: {
      type: [String],
      default: []
    },

    timings: {
      type: this.timingsSchema,
      default: undefined
    },

    /*
      Web scraping can initially be enabled only for COMSATS.
    */
    scrapingMetadata: {
      type: this.scrapingMetadataSchema,
      default: undefined
    },

    /*
      General source for the institute's basic information.
    */
    source: {
      type: this.dataSourceSchema,
      default: undefined
    }
  }, {
    timestamps: true
  });

  configureIndexes() {
    this.instituteSchema.index({
      category: 1,
      city: 1
    });
    this.instituteSchema.index({
      name: 1
    });
    this.instituteSchema.index({
      'programs.name': 1
    });
  }

  register() {
    this.configureIndexes();
    return mongoose.model('Institute', this.instituteSchema);
  }
}

const instance = new InstituteModel();

module.exports = instance.register();
