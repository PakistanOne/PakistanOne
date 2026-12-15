class HospitalDirectoryData {
  hccDistrict = 'https://hcc.kp.gov.pk/licensed-hces/?dir=asc&sort=district';
  hccLicence = 'https://hcc.kp.gov.pk/licensed-hces/page/2/?dir=asc&sort=licence_no';
  hccAbbottabad = 'https://hcc.kp.gov.pk/licensed-hces/page/34/?dir=desc&sort=district';
  entries = new Map([
    ['ayub-teaching-hospital-abbottabad', {
      ownership: 'government',
      ownershipSourceUrl: 'https://ntp.gov.pk/wp-content/uploads/2023/03/Annex-A-Public-Health-Facilities.pdf#page=25',
    }],
    ['abbottabad-medical-complex', {
      ownership: 'private',
      ownershipSourceUrl: 'https://pmdc.pk/Documents/Others/Recognised%20Institutes%20with%20attached%20Hospitals%20%28Final%20List%20%29%20%2007-11-2025%20for%20web%20-.pdf#page=1',
    }],
    ...[
      ['al-falah-international-hospital-abbottabad', this.hccDistrict],
      ['bach-christian-hospital-abbottabad', this.hccDistrict],
      ['chinar-hospital-and-dialysis-center-abbottabad', this.hccDistrict],
      ['jinnah-international-hospital-abbottabad', this.hccDistrict],
      ['al-azam-hospital-abbottabad', this.hccLicence],
      ['al-rasheed-hospital-and-kidney-center-abbottabad', this.hccLicence],
      ['shahina-jamil-teaching-hospital-abbottabad', this.hccLicence],
      ['abbott-surgical-hospital-abbottabad', this.hccAbbottabad],
      ['pakistan-kidney-center-a-project-of-pakistan-welfare-society-islamabad-abbottabad', this.hccAbbottabad],
      ['valley-medical-complex-abbottabad', 'https://hcc.kp.gov.pk/licensed-hces/page/18/'],
      ['abdur-rauf-medical-center-abbottabad', this.hccLicence, 'Near INOR Gate, Mansehra Road, Mirpur, Abbottabad'],
      ['ehsun-general-hospital-abbottabad', this.hccAbbottabad, 'Time Square Plaza, opposite Ayub Medical Complex, Abbottabad'],
      ['nighat-medical-center-abbottabad', this.hccAbbottabad, 'Jora Mar, Havelian, Abbottabad'],
    ].map(([id, ownershipSourceUrl, address]) => [
      id, { ownership: 'private', ownershipSourceUrl, ...(address ? { address } : {}) },
    ]),
  ]);
  // Named Google Maps listings checked against the directory's facility and address.
  verifiedPins = new Map([
    ['abbott-surgical-hospital-abbottabad', 34.2057693, 73.2402714, 'Abbott Surgical Hospital Abbottabad'],
    ['abbottabad-medical-complex', 34.2287586, 73.2413891, 'Abbottabad Medical Complex'],
    ['abdur-rauf-medical-center-abbottabad', 34.2072793, 73.2400248, 'Abdur Rauf Khan Medical Center Abbottabad'],
    ['al-azam-hospital-abbottabad', 33.8877499, 73.2817667, 'Al Azam Hospital Lora Abbottabad'],
    ['al-falah-international-hospital-abbottabad', 34.1506875, 73.2268125, 'Al Falah International Hospital Abbottabad'],
    ['al-rasheed-hospital-and-kidney-center-abbottabad', 34.2181425, 73.2446614, 'Al Rasheed Hospital and Kidney Center Abbottabad'],
    ['ayub-teaching-hospital-abbottabad', 34.2026867, 73.2394649, 'Ayub Teaching Hospital Abbottabad'],
    ['bach-christian-hospital-abbottabad', 34.2645193, 73.2355073, 'Bach Christian Hospital Abbottabad'],
    ['chinar-hospital-and-dialysis-center-abbottabad', 34.2150327, 73.2435912, 'Chinar Hospital and Dialysis Center Abbottabad'],
    ['ehsun-general-hospital-abbottabad', 34.2060453, 73.2403731, 'Ehsun Hospital Surgical Centre Abbottabad'],
    ['jinnah-international-hospital-abbottabad', 34.1604454, 73.263007, 'Jinnah International Hospital Abbottabad'],
    ['nighat-medical-center-abbottabad', 34.0742058, 73.1584897, 'Nighat Medical Center Havelian'],
    ['pakistan-kidney-center-a-project-of-pakistan-welfare-society-islamabad-abbottabad', 34.097286, 73.1687166, 'Pakistan Kidney Center Havelian Interchange'],
    ['shahina-jamil-teaching-hospital-abbottabad', 34.2274475, 73.2450552, 'Shahina Jamil Teaching Hospital Abbottabad'],
    ['valley-medical-complex-abbottabad', 34.2110447, 73.2421991, 'Valley Medical Complex Abbottabad'],
    ['al-mehmood-clinic-dr-muhammad-ismail-abbottabad', 34.0547178, 73.1572103, 'Al Mehmood Clinic Havelian'],
    ['al-shifa-maternity-home-dr-touseef-ur-rehman-gp-clinic-abbottabad', 34.0539633, 73.1495188, 'Al Shifa Maternity Home Havelian'],
    ['asia-dental-clinic-dr-syed-aaqib-shah-abbottabad', 34.1937165, 73.2348922, 'Asia Dental Clinic Abbottabad'],
    ['ayub-dental-clinic-abbottabad', 34.1451452, 73.2124193, 'Ayub Dental Clinic Abbottabad'],
    ['dr-sher-afzal-clinic-dr-sher-afzal-khan-abbottabad', 34.1441472, 73.2147824, 'Dr Sher Afzal Clinic Abbottabad'],
    ['qureshi-dental-clinic-dr-yasir-fareed-abbottabad', 34.183873, 73.2309099, 'Qureshi Dental Clinic Jhangi Abbottabad'],
    ['zaib-dental-clinic-dr-zainab-farooq-abbottabad', 34.1961222, 73.2350155, 'Zaib Dental Clinic Abbottabad'],
  ].map(([id, latitude, longitude, query]) => [id, {
    latitude,
    longitude,
    locationSourceUrl: 'https://www.google.com/maps/search/?api=1&query=' + encodeURIComponent(query),
  }]));

  addFacilityDirectoryData(facility) {
    const { address, ...ownership } = this.entries.get(facility.facilityId) || {};
    return {
      ...facility,
      ...ownership,
      ...this.verifiedPins.get(facility.facilityId),
      address: facility.address?.trim() || address || '',
    };
  }
}

const instance = new HospitalDirectoryData();

module.exports = {
  addFacilityDirectoryData: instance.addFacilityDirectoryData.bind(instance),
};
