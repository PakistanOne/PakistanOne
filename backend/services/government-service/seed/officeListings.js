// User-supplied map pins are location leads, not official service confirmations.
// Approximate entries remain navigable for the prototype and are labelled clearly.
const nadraServices = ['cnic-renewal', 'cnic-replacement', 'frc', 'nicop'];
const rows = [
  ['nadra-white-rock', 'NADRA Services Center Abbottabad', 'NADRA', 34.1727807, 73.2270299,
    nadraServices, 'White Rock Plaza, near Chenone Supply, Sarban Colony Hassan Town', 'user-supplied',
    'https://www.google.com/maps?q=34.1727807,73.2270299'],
  // The nearby "Nadra Office" pin (34.1731894, 73.2268227) is retained as a
  // source lead in documentation; it may duplicate White Rock and is not counted twice.
  ['nadra-n35', 'NADRA Head Office, N-35', 'NADRA', 34.1413175, 73.2134557,
    nadraServices, 'N-35, Abbottabad; confirm the public service counter before visiting', 'user-supplied',
    'https://www.google.com/maps?q=34.1413175,73.2134557'],
  ['nadra-south', 'NADRA — Abbottabad', 'NADRA', 34.1382043, 73.209095,
    nadraServices, 'Abbottabad; exact street address awaiting confirmation', 'user-supplied',
    'https://www.google.com/maps?q=34.1382043,73.209095'],
  ['nadra-registration', 'NADRA Registration Center Abbottabad', 'NADRA', 34.1343425, 73.2032558,
    nadraServices, 'Abbottabad; exact street address awaiting confirmation', 'user-supplied',
    'https://www.google.com/maps?q=34.1343425,73.2032558'],
  ['passport-abbottabad', 'Passport Office Abbottabad', 'Directorate General of Immigration & Passports (DGI&P)',
    34.1820515, 73.2790282, ['passport-renewal'], 'Abbottabad; user-supplied office pin', 'user-supplied',
    'https://www.google.com/maps?q=34.1820515,73.2790282'],
  ['licensing-abbottabad', 'Driving License Office Abbottabad', 'Khyber Pakhtunkhwa Traffic Police',
    34.1498195, 73.2122486, ['driving-license', 'learner-driving-license'], 'Abbottabad; user-supplied office pin', 'user-supplied',
    'https://www.google.com/maps?q=34.1498195,73.2122486'],
  ['dc-abbottabad', 'Deputy Commissioner Office Abbottabad', 'District Administration / Assistant Commissioner',
    34.14267, 73.21112, ['domicile-certificate'], 'Near the courts, Abbottabad; confirm the domicile counter', 'source-listed',
    'https://www.openstreetmap.org/way/516038706'],
  ['council-abbottabad-approx', 'Local Council — Abbottabad area', 'Local Government / Relevant Village or Neighbourhood Council',
    34.1642, 73.2227, ['birth-certificate'], 'Approximate area marker, not a confirmed council building. Apply to the council with jurisdiction over your birth registration.', 'approximate',
    'https://www.lgkp.gov.pk/page/village-neighbourhood-councils'],
  ['police-abbottabad-approx', 'Police Assistance — Abbottabad area', 'Khyber Pakhtunkhwa Police',
    34.1705, 73.2188, ['police-character-certificate'], 'Approximate area marker. Confirm the current Police Assistance Lines office before visiting.', 'approximate',
    'https://abbottabadpolice.kp.gov.pk/'],
];
module.exports = rows.map(([listingKey, name, department, lat, lng, servicesSupported, address, locationStatus, sourceUrl]) => ({
  listingKey, name, department, location: { lat, lng }, servicesSupported, address, locationStatus, sourceUrl,
  city: 'Abbottabad', district: 'Abbottabad', province: 'Khyber Pakhtunkhwa',
  active: true, dataSource: 'seed', serviceAvailabilityConfirmed: false,
  checkedAt: new Date('2026-10-05T00:00:00Z'), openingHours: [], accessibilityFeatures: [],
  insiderTip: `${locationStatus === 'approximate' ? 'Approximate location. ' : 'Map listing; service availability not yet confirmed. '}Confirm the service and opening hours before visiting. Share feedback after your visit.`,
}));
