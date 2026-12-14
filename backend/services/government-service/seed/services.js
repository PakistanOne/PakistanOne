const path = require('path');
const mongoose = require('mongoose');
const GovernmentService = require('../models/GovernmentService');
const connectDB = require('../config/db');

// Official sources checked 2026-09-20; recheck before production use.
// Each officialLink is also a fact-check starting point. This is catalog data,
// not a claim that PakistanOne can submit applications to these authorities.
// Provincial services below use Khyber Pakhtunkhwa authorities and procedures.
// Processing ranges labelled "estimated" are planning estimates, not SLAs.
// District estimates are labelled with the published reference used.
// Workflows summarize the official journey, not implemented provider actions.
const services = [
  // Fees: https://www.nadra.gov.pk/feeStructure (standard CNIC, not Smart NIC).
  {
    serviceId: 'cnic-renewal',
    title: 'CNIC Renewal',
    department: 'NADRA',
    category: 'Identity & NADRA',
    serviceType: 'transactional',
    shortDescription: 'Renew an expired or expiring Pakistani identity card.',
    description: 'Renew an existing CNIC through NADRA. Listed fees and timelines cover standard CNIC only; Smart NIC and delivery charges differ. Confirm the current renewal checklist with NADRA.',
    eligibility: ['Pakistani citizen aged 18 or above with an existing CNIC needing renewal.'],
    // Checklist is indicative: the public page does not expose the renewal tab fully.
    requiredDocuments: ['Existing CNIC or its number.', 'Photograph and biometric capture as requested by NADRA.', 'Supporting records if personal particulars also need correction.'],
    fees: [{ tier: 'Standard CNIC normal', amount: 400, currency: 'PKR' }, { tier: 'Standard CNIC urgent', amount: 1150, currency: 'PKR' }, { tier: 'Standard CNIC executive', amount: 2150, currency: 'PKR' }],
    processingTime: { min: 6, max: 15, unit: 'days (priority-dependent; excludes delivery)' },
    workflow: ['Choose renewal through NADRA/PakID.', 'Confirm records and complete biometric requirements.', 'Pay the applicable fee.', 'Track and receive the renewed card.'],
    officialLink: 'https://www.nadra.gov.pk/identityDocument/cnic',
    tags: ['cnic renewal', 'renew cnic', 'expired cnic', 'identity card renewal', 'nadra', 'cnic expire ho gaya', 'shanakhti card renew', 'cnic ki muddat khatam', 'card tajdeed'],
    dataSource: 'seed',
  },
  // Same official NADRA fee schedule: duplicate standard CNIC.
  {
    serviceId: 'cnic-replacement',
    title: 'CNIC Replacement',
    department: 'NADRA',
    category: 'Identity & NADRA',
    serviceType: 'transactional',
    shortDescription: 'Request a replacement for a lost or damaged CNIC.',
    description: 'Use the NADRA reprint/lost route for an existing identity record. Fees shown are for standard CNIC; Smart NIC and delivery cost extra or have different rates. Confirm case-specific evidence with NADRA.',
    eligibility: ['Existing CNIC holder whose card is lost, stolen or damaged.'],
    // Indicative checklist; do not imply a police FIR is universally mandatory.
    requiredDocuments: ['Existing CNIC number; a copy or damaged card if available.', 'Photograph and biometric capture as required.', 'Any additional evidence specifically requested by NADRA.'],
    fees: [{ tier: 'Standard CNIC normal', amount: 400, currency: 'PKR' }, { tier: 'Standard CNIC urgent', amount: 1150, currency: 'PKR' }, { tier: 'Standard CNIC executive', amount: 2150, currency: 'PKR' }],
    processingTime: { min: 6, max: 15, unit: 'days (priority-dependent; excludes delivery)' },
    workflow: ['Select reprint/lost at NADRA/PakID.', 'Verify the existing record and identity.', 'Pay the duplicate-card fee.', 'Track and receive the replacement.'],
    officialLink: 'https://www.nadra.gov.pk/identityDocument/cnic',
    tags: ['lost cnic', 'duplicate cnic', 'stolen cnic', 'damaged identity card', 'cnic replacement', 'cnic kho gaya', 'shanakhti card replacement', 'card gum ho gaya', 'cnic toot gaya', 'cnic dobara banwana'],
    dataSource: 'seed',
  },
  // Fee: NADRA feeStructure; checklist: https://www.nadra.gov.pk/getDownload/246
  {
    serviceId: 'frc',
    title: 'Family Registration Certificate (FRC)',
    department: 'NADRA',
    category: 'Identity & NADRA',
    serviceType: 'transactional',
    shortDescription: 'Obtain a certificate showing registered family relationships.',
    description: 'Request the appropriate family composition from NADRA records. Missing family links or photos may need correction first. The one-day published timeline assumes a complete, consistent record.',
    eligibility: ['Applicant belongs to a family registered with NADRA.'],
    requiredDocuments: ['Applicant identity document/number.', 'CNIC, NICOP or CRC numbers for relevant family members.', 'Missing family photographs and relationship evidence if NADRA requests corrections.'],
    fees: [{ tier: 'Single family type (Alpha/Beta/Gama)', amount: 1000, currency: 'PKR' }, { tier: 'Both families', amount: 2000, currency: 'PKR' }],
    processingTime: { min: 1, max: 1, unit: 'day (complete records)' },
    workflow: ['Select the family type in PakID or at NADRA.', 'Review family links and photographs.', 'Resolve missing records and pay.', 'Receive the FRC.'],
    officialLink: 'https://id.nadra.gov.pk/e-frc/',
    tags: ['frc', 'family registration certificate', 'family tree', 'family certificate', 'nadra family record', 'khandan ka certificate', 'family ka record', 'frc banwana', 'khandani certificate'],
    dataSource: 'seed',
  },
  // Fee: NADRA feeStructure, NEW Smart NICOP Zone B only (not duplicate fees).
  // Eligibility checklist: NADRA Services Charter 2024, section on NICOP.
  {
    serviceId: 'nicop',
    title: 'National Identity Card for Overseas Pakistanis (NICOP)',
    department: 'NADRA',
    category: 'Identity & NADRA',
    serviceType: 'transactional',
    shortDescription: 'Apply for an overseas Pakistani identity card.',
    description: 'For Pakistani citizens abroad or intending to live abroad. The fee example covers a new Smart NICOP in Zone B (Middle East/Africa), excluding delivery. Other country zones differ; PKR conversion is set at payment.',
    eligibility: ['Pakistani citizen residing abroad or intending to become non-resident; children may also apply.'],
    requiredDocuments: ['Birth certificate or existing Pakistani identity record, as applicable.', 'Parent/blood-relative identity record or other citizenship evidence.', 'Evidence of overseas residence and passport details as applicable.', 'Photograph and biometric information requested for the age/application category.'],
    fees: [{ tier: 'New Smart NICOP Zone B normal', amount: 20, currency: 'USD' }, { tier: 'New Smart NICOP Zone B urgent', amount: 30, currency: 'USD' }, { tier: 'New Smart NICOP Zone B executive', amount: 40, currency: 'USD' }],
    processingTime: { min: 9, max: 31, unit: 'days (priority-dependent; excludes delivery)' },
    workflow: ['Choose the NICOP application category in PakID.', 'Provide citizenship/residence evidence and biometrics.', 'Pay the country-zone fee.', 'Track verification and delivery.'],
    officialLink: 'https://www.nadra.gov.pk/',
    tags: ['nicop', 'overseas identity card', 'smart nicop', 'overseas pakistani', 'nadra overseas', 'bahar mulk shanakhti card', 'nicop banwana', 'bairoon mulk card', 'overseas card'],
    dataSource: 'seed',
  },
  // Fees: https://www.dgip.gov.pk/passport/ordinary-passport.php
  // Online renewal eligibility: https://www.dgip.gov.pk/faq/faq.php
  {
    serviceId: 'passport-renewal',
    title: 'Passport Renewal',
    department: 'Directorate General of Immigration & Passports (DGI&P)',
    category: 'Passport & Immigration',
    serviceType: 'transactional',
    shortDescription: 'Renew an existing Pakistani passport.',
    description: 'Adult ordinary passport renewal example. Online renewal requires the old passport, unchanged particulars and an expired passport or validity up to one year. Fees shown are for a 36-page, five-year machine-readable passport, not an e-passport; delivery and special-counter charges are additional. Processing range is an estimate, not a delivery promise.',
    eligibility: ['Pakistani adult with an existing passport and valid CNIC/NICOP.', 'Online applicants must satisfy the DGI&P renewal conditions; other cases should consult a passport office.'],
    requiredDocuments: ['Existing passport.', 'Valid CNIC/NICOP.', 'Fee payment receipt.', 'Photograph and fingerprints for the selected channel.', 'Departmental NOC where applicable for government personnel.'],
    fees: [{ tier: '36-page / 5-year MRP normal', amount: 4500, currency: 'PKR' }, { tier: '36-page / 5-year MRP urgent', amount: 7500, currency: 'PKR' }, { tier: '36-page / 5-year MRP fast track where available', amount: 12500, currency: 'PKR' }],
    // ESTIMATE: capacity, verification and dispatch can extend this range.
    processingTime: { min: 2, max: 21, unit: 'working days (estimated; excludes delivery)' },
    workflow: ['Application Submitted', 'Under Verification', 'Approved for Production', 'Passport Printing', 'Dispatched', 'Ready for Collection / Delivery', 'Completed'],
    officialLink: 'https://onlinemrp.dgip.gov.pk/',
    tags: ['passport renewal', 'renew passport', 'expired passport', 'pakistani passport', 'passport renew karwana', 'passport expire ho gaya', 'passport ki tajdeed', 'passport dobara'],
    dataSource: 'seed',
  },
  // KP process: https://www.kprts.gov.pk/services/fresh-issuance-of-a-driver-license/
  // Peshawar fee/timing reference: https://ptpkp.gov.pk/license_procedure/
  {
    serviceId: 'driving-license',
    title: 'Regular Driving License (Khyber Pakhtunkhwa)',
    department: 'Khyber Pakhtunkhwa Transport & Mass Transit Department / District Licensing Authority',
    category: 'Driving & Vehicles',
    serviceType: 'transactional',
    shortDescription: 'Apply for a regular motorcycle or motor-car driving licence in Khyber Pakhtunkhwa.',
    description: 'Khyber Pakhtunkhwa fresh driving-licence process for a private motorcycle or motor car. Apply after the learner-permit validity period and pass the traffic-sign and practical driving tests. Budget around PKR 2,500 for the test and card in Abbottabad, based on the Peshawar Traffic Police schedule. Learner and medical charges are separate.',
    eligibility: ['Applicant is at least 18 years old for a private motorcycle or motor car.', 'Hold a learner permit that has matured for the period required by the KP licensing authority (Peshawar Traffic Police currently states 45 days).', 'Applicants whose CNIC belongs to another district may need prior permission from the relevant licensing authority or DPO.'],
    requiredDocuments: ['Valid original CNIC for the concerned district.', 'Mature learner permit and test page/record.', 'Medical certificate signed by an authorized medical officer.', 'Official fee vouchers for the driving test and licence card.', 'Any out-of-district permission required by the licensing authority.'],
    fees: [{ tier: 'Driving test (estimate)', amount: 500, currency: 'PKR' }, { tier: 'Five-year licence card (estimate)', amount: 2000, currency: 'PKR' }],
    processingTime: { min: 3, max: 10, unit: 'working days after passing tests (district-dependent notified target)' },
    workflow: ['Complete the KP learner-permit validity period.', 'Submit the district documents and official fee vouchers.', 'Pass the traffic-sign and practical driving tests.', 'Receive the issuance receipt and collect or track the licence card.'],
    officialLink: 'https://www.kprts.gov.pk/services/fresh-issuance-of-a-driver-license/',
    tags: ['driving license', 'driving licence', 'car license', 'bike license', 'regular license', 'kp license', 'kpk driving license', 'driving test', 'license banwana', 'gari ka license', 'motorcycle ka license', 'pakka license'],
    dataSource: 'seed',
  },
  // KP process: https://www.kprts.gov.pk/services/learner-driver-permit/
  {
    serviceId: 'learner-driving-license',
    title: 'Learner Driving Permit (Khyber Pakhtunkhwa)',
    department: 'Khyber Pakhtunkhwa Transport & Mass Transit Department / District Licensing Authority',
    category: 'Driving & Vehicles',
    serviceType: 'transactional',
    shortDescription: 'Get a KP learner permit before applying for a regular driving licence.',
    description: 'Khyber Pakhtunkhwa computerized learner-permit process. Bring your district CNIC, medical form and payment receipt. Budget around PKR 1,000 for the learner permit in Abbottabad, based on the Peshawar Traffic Police schedule. Medical examination charges are separate.',
    eligibility: ['Applicant is at least 18 years old for a private motorcycle or motor car.', 'A concerned-district CNIC is normally required; an out-of-district applicant may need advance permission from the relevant licensing authority or DPO.'],
    requiredDocuments: ['Valid original CNIC for the concerned district.', 'Medical form signed by an authorized medical officer.', 'Official fee-deposit receipt for the selected vehicle class.', 'Out-of-district permission where the licensing authority requires it.'],
    fees: [{ tier: 'Learner permit (estimate)', amount: 1000, currency: 'PKR' }],
    processingTime: { min: 1, max: 1, unit: 'day (issued after completion of the prescribed steps)' },
    workflow: ['Obtain a token and submit the official fee receipt.', 'Record applicant and medical details.', 'Complete the on-site photograph capture and verify the printed record.', 'Receive the computerized learner permit.'],
    officialLink: 'https://www.kprts.gov.pk/services/learner-driver-permit/',
    tags: ['learner license', 'learner licence', 'learner permit', 'kp learner permit', 'kpk driving license', 'learner banwana', 'kacha license', 'driving seekhna', 'bike learner', 'car learner'],
    dataSource: 'seed',
  },
  // Official IRIS page exposes Online Verifications -> Active Taxpayer List.
  {
    serviceId: 'tax-filer-status',
    title: 'Tax Filer Status (Active Taxpayer List)',
    department: 'Federal Board of Revenue (FBR)',
    category: 'Tax & FBR',
    serviceType: 'informational',
    shortDescription: 'Check income-tax Active Taxpayer List status on FBR IRIS.',
    description: 'Guidance and official-portal link only: PakistanOne does not file a return or change filer status. Use IRIS Online Verifications to check ATL status. No document upload is needed for the public lookup; any tax, filing obligation or surcharge is separate. Lookup timing is an estimate, not an ATL update period.',
    eligibility: ['Have the identifier required for the taxpayer lookup.'],
    requiredDocuments: ['CNIC/NTN or another identifier accepted by IRIS; no uploaded document is required for lookup.'],
    // No lookup payment is presented in IRIS; do not conflate this with filing costs.
    fees: [{ tier: 'Public online status lookup only', amount: 0, currency: 'PKR' }],
    processingTime: { min: 1, max: 5, unit: 'minutes (estimated lookup time)' },
    workflow: ['Open FBR IRIS.', 'Choose income-tax Active Taxpayer List under Online Verifications.', 'Enter the identifier, date and captcha.', 'Read the verification result on FBR.'],
    officialLink: 'https://iris.fbr.gov.pk/public/txplogin.xhtml',
    tags: ['tax filer status', 'filer check', 'active taxpayer list', 'atl', 'fbr', 'iris', 'ntn status', 'non filer', 'filer hoon ya nahi', 'filer check karna', 'tax filer maloom karna', 'mera filer status'],
    dataSource: 'seed',
  },
  // KP Police instructions: https://www.kppolice.gov.pk/detail.php?pid=52
  // KP notified-service timeline: https://www.kprts.gov.pk/services/police-clearance-certificate/
  // April 2025 provincial fee announcement: https://www.express.pk/story/2756407/kpk-police-clearance-certificate-fees-2756407
  {
    serviceId: 'police-character-certificate',
    title: 'Police Clearance Certificate (Khyber Pakhtunkhwa)',
    department: 'Khyber Pakhtunkhwa Police / District Police Office',
    category: 'Police & Safety',
    serviceType: 'transactional',
    shortDescription: 'Request a KP Police clearance certificate for travel, employment or another official purpose.',
    description: 'Apply in the KP district or districts matching the permanent and present addresses on your CNIC. Each relevant police station verifies its address before collection from the designated police office. Budget around PKR 3,000 for travel or visa clearance, based on the provincial fee announcement reported in April 2025. Stamp paper and attestation costs are separate.',
    eligibility: ['Applicant requires police clearance from the relevant Khyber Pakhtunkhwa district.', 'Permanent and present CNIC addresses determine the district and police-station verifications required.'],
    requiredDocuments: ['Application and affidavit on stamp paper attested by an Oath Commissioner.', 'Recent CNIC copy.', 'Recent passport copy for an overseas or travel-related case.', 'Two recent passport-size photographs.', 'For an overseas applicant using a blood relative: the overseas stamp-paper application, relative’s CNIC copy and date of last exit from Pakistan.'],
    fees: [{ tier: 'Travel or visa clearance (estimate)', amount: 3000, currency: 'PKR' }],
    processingTime: { min: 7, max: 7, unit: 'working days (KP notified-service target)' },
    workflow: ['Submit the application and supporting documents through the relevant SP/DPO channel.', 'Obtain verification from the police station or stations covering the CNIC addresses.', 'District police complete inquiry and clearance.', 'Provide the required thumb impression/photo and collect the certificate from the designated police office.'],
    officialLink: 'https://www.kppolice.gov.pk/detail.php?pid=52',
    tags: ['police character certificate', 'police clearance certificate', 'kp police clearance', 'kpk pcc', 'pcc', 'character certificate', 'police verification', 'police ka certificate', 'kirdar certificate', 'character certificate banwana', 'visa police clearance'],
    dataSource: 'seed',
  },
  // Fee schedule: https://kpcode.kp.gov.pk/homepage/RuleDetails/1516
  {
    serviceId: 'birth-certificate',
    title: 'Birth Certificate (Khyber Pakhtunkhwa)',
    department: 'KP Local Government, Elections & Rural Development Department / Village or Neighbourhood Council',
    category: 'Certificates & Records',
    serviceType: 'transactional',
    shortDescription: 'Register a birth or obtain a certificate from the responsible KP Village or Neighbourhood Council.',
    description: 'In Khyber Pakhtunkhwa, birth registration and certification are handled by the relevant Village Council or Neighbourhood Council under the KP civil-registration rules. This is separate from NADRA’s CRC/B-Form. Applications within 90 days follow the general process; registrations from 91 days to seven years require additional evidence and inquiry, while cases older than seven years require Director and health-facility verification.',
    eligibility: ['A parent, guardian, applicant or organization legally entrusted with custody of the child may apply to the concerned council.', 'If parentage or custody is disputed, the council may require an attested court decision.'],
    requiredDocuments: ['Council Form-A completed with signature and thumb impression.', 'Attested CNIC copies of the parent(s) or guardian; passport for a foreigner or residence permit for a refugee.', 'Hospital/health-facility birth certificate or immunization card, or school certificate if available.', 'For registration after 90 days: the affidavit, witness details and other verification evidence required by the KP rules.'],
    fees: [{ tier: 'Birth registration', amount: 0, currency: 'PKR' }, { tier: 'Standard certificate', amount: 100, currency: 'PKR' }, { tier: 'Duplicate certificate', amount: 150, currency: 'PKR' }],
    processingTime: { min: 2, max: 20, unit: 'days (KP timeframe depends on registration age and verification)' },
    workflow: ['Identify the responsible KP Village or Neighbourhood Council.', 'Complete Form-A and submit identity and birth evidence.', 'Council staff check the record and complete any delayed-registration inquiry.', 'Receive the registered birth certificate after approval.'],
    officialLink: 'https://lgkp.gov.pk/pages/registration-bdmd',
    tags: ['birth certificate', 'birth registration', 'village council', 'neighbourhood council', 'kp birth certificate', 'kpk birth registration', 'birth record', 'paidaish certificate', 'paidaishi certificate', 'bache ka birth certificate', 'paidaish ka indraj', 'janam certificate'],
    dataSource: 'seed',
  },
  {
    serviceId: 'domicile-certificate',
    title: 'Domicile Certificate (Khyber Pakhtunkhwa)',
    department: 'Khyber Pakhtunkhwa District Administration / Deputy Commissioner Office',
    category: 'Local Government',
    serviceType: 'transactional',
    shortDescription: 'Apply for a district domicile certificate through a KP Deputy Commissioner office or e-Domicile channel.',
    description: 'Khyber Pakhtunkhwa e-Domicile is implemented through DC offices across the province. Applications may be submitted through the supported online/mobile channel or a district citizen information centre, receive a tracking code, and proceed through residence, patwari and police verification before approval. A person may hold domicile from only one place; disclose and resolve any existing domicile before applying.',
    eligibility: ['Applicant must establish permanent residence in the relevant Khyber Pakhtunkhwa district.', 'A domicile certificate can be made for only one place; any existing domicile must be disclosed and handled under the applicable cancellation or transfer process.'],
    requiredDocuments: ['Signed and attested prescribed application.', 'Attested applicant CNIC, or Form-B for an applicant under 18.', 'Parents’ CNIC copies and affidavit/residence evidence where required.', 'Two passport-size photographs.', 'Attested matric certificate, or an attested birth certificate for an illiterate applicant.', 'Paid official challan and any district-requested supporting record.'],
    fees: [{ tier: 'Blank domicile and Challan Form 32-A (published reference)', amount: 20, currency: 'PKR' }, { tier: 'Government bank challan (published reference)', amount: 200, currency: 'PKR' }],
    processingTime: { min: 5, max: 10, unit: 'working days (KP published procedure/notified limit)' },
    workflow: ['Submit through the KP e-Domicile channel, district citizen information centre or DC office.', 'Receive the transaction/tracking code.', 'District administration completes patwari, police and document verification.', 'Track the decision and collect the approved certificate from the DC office.'],
    officialLink: 'https://pmru.kp.gov.pk/e-domicile.php',
    tags: ['domicile', 'domicile certificate', 'district domicile', 'kp domicile', 'kpk e domicile', 'dc office domicile', 'domicile banwana', 'domicile chahiye', 'domicile apply', 'zila domicile', 'domicile kaisay banay'],
    dataSource: 'seed',
  },
  // Current HEC DAS page lists PKR 3,000/document; older PDFs list other rates.
  // https://www.hec.gov.pk/english/services/students/DAS/Pages/Degree-Attestation.aspx
  {
    serviceId: 'degree-attestation',
    title: 'HEC Degree Attestation',
    department: 'Higher Education Commission (HEC)',
    category: 'Education Verification',
    serviceType: 'transactional',
    shortDescription: 'Request attestation of eligible higher-education documents through HEC.',
    description: 'Apply online for eligible higher-education documents. HEC lists PKR 3,000 per selected document. Processing time depends on verification.',
    eligibility: ['Hold an eligible higher-education document within HEC\'s mandate from a recognized institution/program, or an eligible HEC equivalence letter.'],
    requiredDocuments: ['Clear CNIC front/back scans.', 'Degree and transcript, or the eligible provisional certificate/equivalence letter being submitted.', 'Complete academic details and any supporting records requested by HEC.'],
    fees: [{ tier: 'Attestation per selected document (current DAS page)', amount: 3000, currency: 'PKR' }],
    // ESTIMATE: university verification and application corrections can extend it.
    processingTime: { min: 10, max: 30, unit: 'working days (estimated)' },
    workflow: ['Create/sign in to an HEC e-services account.', 'Enter qualifications and select documents.', 'Upload scans, review and pay the generated invoice.', 'Respond to scrutiny requests and receive the attestation outcome.'],
    officialLink: 'https://eservices.hec.gov.pk/',
    tags: ['degree attestation', 'hec attestation', 'degree verification', 'transcript attestation', 'university degree', 'degree attest karwana', 'degree ki tasdeeq', 'sanad tasdeeq', 'hec degree verify'],
    dataSource: 'seed',
  },
];

class GovernmentServiceSeeder {
  constructor({ model = GovernmentService, databaseConnector = connectDB, database = mongoose,
    environment = process.env, catalog = services } = {}) {
    this.model = model;
    this.connectDB = databaseConnector;
    this.mongoose = database;
    this.environment = environment;
    this.services = catalog;
  }

  configureEnvironment() {
    require('dotenv').config({ path: path.join(__dirname, '..', '.env') });
    if (!this.environment.MONGO_URI) throw new Error('MONGO_URI is required for the government database.');
  }

  validateCatalog() {
    return Promise.all(this.services.map(service => new this.model(service).validate()));
  }

  async upsertCatalog() {
    await this.model.init();
    for (const service of this.services) {
      await this.model.updateOne(
        { serviceId: service.serviceId },
        { $set: service },
        { upsert: true, runValidators: true },
      );
    }
  }

  async seed() {
    this.configureEnvironment();
    await this.validateCatalog();
    try {
      await this.connectDB();
      await this.upsertCatalog();
      console.log(`Seeded ${this.services.length} government services (upserted by serviceId).`);
    } finally {
      await this.mongoose.disconnect();
    }
  }
}

const governmentServiceSeeder = new GovernmentServiceSeeder();
const seedServices = governmentServiceSeeder.seed.bind(governmentServiceSeeder);
if (require.main === module) {
  seedServices().catch(() => {
    console.error('Government seed failed. Check database configuration, connectivity and schema validation.');
    process.exitCode = 1;
  });
}

module.exports = { GovernmentServiceSeeder, governmentServiceSeeder, services, seedServices };
