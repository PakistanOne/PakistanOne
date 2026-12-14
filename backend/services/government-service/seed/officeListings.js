// User-supplied map pins remain navigable while visitors contribute corrections.
class OfficeListingCatalog {
  constructor() {
    this.nadraServices = ['cnic-renewal', 'cnic-replacement', 'frc', 'nicop'];
    this.rows = this.createRows();
  }

  createRows() {
    return [
      ['nadra-white-rock', 'NADRA Services Center Abbottabad', 'NADRA', 34.1727807, 73.2270299,
        this.nadraServices, 'White Rock Plaza, near Chenone Supply, Sarban Colony Hassan Town', 'user-supplied',
        'https://www.google.com/maps?q=34.1727807,73.2270299'],
      ['nadra-n35', 'NADRA Head Office, N-35', 'NADRA', 34.1413175, 73.2134557,
        this.nadraServices, 'Shuhada-e-Hazara Chowk, on N-35, Abbottabad', 'source-listed',
        'https://mapcarta.com/N3105253740'],
      ['nadra-south', 'NADRA — Abbottabad', 'NADRA', 34.1382043, 73.209095,
        this.nadraServices, 'Southwest of Shuhada-e-Hazara Chowk, Abbottabad', 'approximate',
        'https://www.google.com/maps?q=34.1382043,73.209095'],
      ['nadra-registration', 'NADRA Registration Center Abbottabad', 'NADRA', 34.1343425, 73.2032558,
        this.nadraServices, 'About 1 km southwest of Shuhada-e-Hazara Chowk, Abbottabad', 'approximate',
        'https://www.google.com/maps?q=34.1343425,73.2032558'],
      ['passport-abbottabad', 'Passport Office Abbottabad', 'Directorate General of Immigration & Passports (DGI&P)',
        34.18169, 73.23091, ['passport-renewal'], 'House No. 878, near PC Hotel, Mansehra Road, Abbottabad', 'approximate',
        'https://www.dgip.gov.pk/contactus/offices.php', 'The map pin marks PC Hotel, the landmark listed by DGI&P.', '0992-385672'],
      ['licensing-abbottabad', 'Driving License Office Abbottabad', 'Khyber Pakhtunkhwa Traffic Police',
        34.1498195, 73.2122486, ['driving-license', 'learner-driving-license'], '1 Club Road, Abbottabad', 'source-listed',
        'https://pk.near-place.com/driving-liscense-office-abbottabad'],
      ['dc-abbottabad', 'Deputy Commissioner Office Abbottabad', 'District Administration / Assistant Commissioner',
        34.14267, 73.21112, ['domicile-certificate'], 'District Courts area, Abbottabad', 'source-listed',
        'https://www.openstreetmap.org/way/516038706'],
      ['council-abbottabad-approx', 'Village or Neighbourhood Council', 'Local Government / Relevant Village or Neighbourhood Council',
        34.1642, 73.2227, ['birth-certificate'], 'Council office for the locality where the birth took place, Abbottabad district', 'approximate',
        'https://lgkp.gov.pk/pages/registration-bdmd', 'The pin shows the Abbottabad service area. The issuing council office depends on the place of birth.'],
      ['police-abbottabad-approx', 'Police Facilitation Centre Abbottabad', 'Khyber Pakhtunkhwa Police',
        34.1418542, 73.2113457, ['police-character-certificate'], 'Around Police Lines, near the District Courts, Abbottabad', 'approximate',
        'https://pk.near-place.com/police-nearby-police-lines-abbottabad-abbottabad', 'The pin marks the Police Lines area.'],
    ];
  }

  toListing([listingKey, name, department, lat, lng, servicesSupported, address, locationStatus,
    sourceUrl, insiderTip = '', phone = '']) {
    return {
      listingKey, name, department, location: { lat, lng }, servicesSupported, address, locationStatus, sourceUrl,
      city: 'Abbottabad', district: 'Abbottabad', province: 'Khyber Pakhtunkhwa',
      active: true, dataSource: 'seed', serviceAvailabilityConfirmed: false,
      checkedAt: new Date('2026-12-08T00:00:00Z'), openingHours: [], accessibilityFeatures: [],
      insiderTip, phone,
    };
  }

  getAll() { return this.rows.map(row => this.toListing(row)); }
}

const officeListingCatalog = new OfficeListingCatalog();
const officeListings = officeListingCatalog.getAll();
officeListings.OfficeListingCatalog = OfficeListingCatalog;
officeListings.officeListingCatalog = officeListingCatalog;
module.exports = officeListings;
