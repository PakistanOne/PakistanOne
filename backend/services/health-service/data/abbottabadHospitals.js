class AbbottabadHospitals {
  // ABBOTTABAD HOSPITALS
  //
  // Purpose:
  // This file contains the hospitals that will be passed
  // to our reusable GenericHealthCrawler.
  //
  // IMPORTANT:
  // website: null means:
  // "Hospital exists, but official website has not yet
  // been verified."
  //
  // We DO NOT put guessed URLs here.
  abbottabadHospitals = [
    {
      facilityId: 'abbottabad-medical-complex',
      name: 'Abbottabad Medical Complex',
      city: 'Abbottabad',
      category: 'hospital',
      website: 'https://aimi.edu.pk/amc/',
    },

    {
      facilityId: 'ayub-teaching-hospital-abbottabad',
      name: 'Ayub Teaching Hospital Abbottabad',
      city: 'Abbottabad',
      category: 'hospital',
      website: 'https://ath.gov.pk/',
    },

    {
      facilityId: 'jinnah-international-hospital-abbottabad',
      name: 'Jinnah International Hospital',
      city: 'Abbottabad',
      category: 'hospital',
      website: 'https://jinnahhosp.com/',
    },

    {
      facilityId: 'al-falah-international-hospital-abbottabad',
      name: 'Al Falah International Hospital',
      city: 'Abbottabad',
      category: 'hospital',
      website: null,
      address: 'Link Road Aram Bagh Abbottabad',
    },

    {
      facilityId: 'chinar-hospital-and-dialysis-center-abbottabad',
      name: 'Chinar Hospital & Dialysis Center',
      city: 'Abbottabad',
      category: 'hospital',
      website: null,
      address: 'Mansehra Road Kala Pul Abbottabad',
    },

  {
    facilityId: 'bach-christian-hospital-abbottabad',
    name: 'Bach Christian Hospital',
    city: 'Abbottabad',
    category: 'hospital',
    website: 'https://bachchristianhospital.com/',
    address: 'Qalandarabad Abbottabad',
  },

    {
      facilityId: 'abdur-rauf-medical-center-abbottabad',
      name: 'Abdur Rauf Medical Center',
      city: 'Abbottabad',
      category: 'hospital',
      website: null,
      address: 'Near INOR Gate Mansehra Road Mirpur Abbottabad',
    },

    {
      facilityId: 'al-azam-hospital-abbottabad',
      name: 'Al Azam Hospital',
      city: 'Abbottabad',
      category: 'hospital',
      website: null,
      address: 'Lora Tehsil Lora Abbottabad',
    },
  {
    facilityId: 'al-rasheed-hospital-and-kidney-center-abbottabad',
    name: 'Al Rasheed Hospital & Kidney Center',
    city: 'Abbottabad',
    category: 'hospital',
    website: 'https://www.arh.com.pk/',
    address: 'Main Mansehra Road, Abbottabad',
  },

    {
      facilityId: 'shahina-jamil-teaching-hospital-abbottabad',
      name: 'Shahina Jamil Teaching Hospital',
      city: 'Abbottabad',
      category: 'hospital',
      website: null,
      address:
        'Abbottabad Public School, Main Mansehra Road, Abbottabad',
    },
  ];

  // HELPER FUNCTIONS
  // All hospitals
  getAllAbbottabadHospitals() {
    return this.abbottabadHospitals;
  }

  // Only hospitals whose official website is known
  getHospitalsWithWebsites() {
    return this.abbottabadHospitals.filter(
      (hospital) =>
        hospital.website &&
        hospital.website.trim() !== ''
    );
  }

  // Hospitals whose official website still needs discovery
  getHospitalsWithoutWebsites() {
    return this.abbottabadHospitals.filter(
      (hospital) =>
        !hospital.website ||
        hospital.website.trim() === ''
    );
  }
}

const instance = new AbbottabadHospitals();

module.exports = {
  abbottabadHospitals: instance.abbottabadHospitals,
  getAllAbbottabadHospitals: instance.getAllAbbottabadHospitals.bind(instance),
  getHospitalsWithWebsites: instance.getHospitalsWithWebsites.bind(instance),
  getHospitalsWithoutWebsites: instance.getHospitalsWithoutWebsites.bind(instance),
};
