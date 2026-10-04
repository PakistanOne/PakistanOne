const DgipPassportCrawler = require('./DgipPassportCrawler');
const StructuredOfficialCrawler = require('./StructuredOfficialCrawler');
const extractors = require('./sourceExtractors');

const officialCrawlerFactories = [
  () => new DgipPassportCrawler(),
  () => new StructuredOfficialCrawler({
    sourceKey: 'nadra-identity', sourceName: 'National Database and Registration Authority',
    allowedHost: 'nadra.gov.pk',
    pages: [
      { url: 'https://www.nadra.gov.pk/identityDocument/cnic', serviceIds: ['cnic-renewal', 'cnic-replacement'] },
      { url: 'https://www.nadra.gov.pk/', serviceIds: ['nicop'] },
    ],
  }),
  () => new StructuredOfficialCrawler({
    sourceKey: 'nadra-frc', sourceName: 'NADRA PakID', allowedHost: 'id.nadra.gov.pk',
    pages: [{ url: 'https://id.nadra.gov.pk/e-frc/', serviceIds: ['frc'] }],
  }),
  () => new StructuredOfficialCrawler({
    sourceKey: 'kp-right-to-services', sourceName: 'Khyber Pakhtunkhwa Right to Public Services Commission',
    allowedHost: 'kprts.gov.pk',
    pages: [
      { url: 'https://www.kprts.gov.pk/services/fresh-issuance-of-a-driver-license/', serviceIds: ['driving-license'], extractor: extractors.drivingRequirements },
      { url: 'https://www.kprts.gov.pk/services/learner-driver-permit/', serviceIds: ['learner-driving-license'], extractor: extractors.drivingRequirements },
      { url: 'https://www.kprts.gov.pk/services/police-clearance-certificate/', serviceIds: ['police-character-certificate'], extractor: extractors.policeClearance },
    ],
  }),
  () => new StructuredOfficialCrawler({
    sourceKey: 'kp-local-government', sourceName: 'KP Local Government, Elections and Rural Development Department',
    allowedHost: 'lgkp.gov.pk',
    pages: [{ url: 'https://www.lgkp.gov.pk/page/registration-bdmd', serviceIds: ['birth-certificate'], extractor: extractors.birthRegistration }],
  }),
  () => new StructuredOfficialCrawler({
    sourceKey: 'kp-e-domicile', sourceName: 'KP Performance Management and Reforms Unit',
    allowedHost: 'pmru.kp.gov.pk',
    pages: [{ url: 'https://pmru.kp.gov.pk/e-domicile.php', serviceIds: ['domicile-certificate'] }],
  }),
  () => new StructuredOfficialCrawler({
    sourceKey: 'fbr-iris', sourceName: 'Federal Board of Revenue IRIS', allowedHost: 'iris.fbr.gov.pk',
    pages: [{ url: 'https://iris.fbr.gov.pk/public/txplogin.xhtml', serviceIds: ['tax-filer-status'] }],
  }),
  () => new StructuredOfficialCrawler({
    sourceKey: 'hec-attestation', sourceName: 'Higher Education Commission', allowedHost: 'hec.gov.pk',
    pages: [{
      url: 'https://www.hec.gov.pk/english/services/students/DAS/Pages/Degree-Attestation.aspx',
      serviceIds: ['degree-attestation'], extractor: extractors.degreeAttestation,
    }],
  }),
];

const createOfficialCrawlers = () => officialCrawlerFactories.map(factory => factory());

module.exports = { createOfficialCrawlers };
