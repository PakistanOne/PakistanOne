const definitions = Object.freeze({
  'cnic-renewal': { documents: [{ type: 'cnic', label: 'Existing CNIC', permanent: true }], fields: [{ key: 'priority', label: 'Processing priority', options: ['Normal', 'Urgent', 'Executive'] }] },
  'cnic-replacement': { documents: [{ type: 'cnic', label: 'Existing CNIC record', permanent: true }], fields: [{ key: 'replacementReason', label: 'Replacement reason', options: ['Lost', 'Stolen', 'Damaged'] }] },
  frc: { documents: [{ type: 'cnic', label: 'Applicant CNIC', permanent: true }], fields: [{ key: 'familyType', label: 'Family composition', options: ['By Birth', 'By Marriage', 'By Adoption', 'Complete family'] }] },
  nicop: { documents: [{ type: 'cnic', label: 'Pakistani identity document', permanent: true }, { type: 'passport', label: 'Passport or overseas residence evidence' }], fields: [{ key: 'applicationCategory', label: 'NICOP application', options: ['New', 'Renewal', 'Replacement'] }] },
  'passport-renewal': { documents: [{ type: 'cnic', label: 'Valid CNIC/NICOP', permanent: true }, { type: 'passport', label: 'Existing passport' }], fields: [{ key: 'priority', label: 'Processing priority', options: ['Normal', 'Urgent', 'Fast Track'] }] },
  'driving-license': { documents: [{ type: 'cnic', label: 'CNIC', permanent: true }, { type: 'learner-permit', label: 'Mature learner permit' }, { type: 'medical-certificate', label: 'Medical certificate' }], fields: [{ key: 'vehicleClass', label: 'Vehicle class', options: ['Motorcycle', 'Motorcar', 'Motorcycle + Motorcar'] }] },
  'learner-driving-license': { documents: [{ type: 'cnic', label: 'CNIC', permanent: true }, { type: 'medical-certificate', label: 'Medical certificate' }], fields: [{ key: 'vehicleClass', label: 'Vehicle class', options: ['Motorcycle', 'Motorcar', 'Motorcycle + Motorcar'] }] },
  'police-character-certificate': { documents: [{ type: 'cnic', label: 'CNIC', permanent: true }, { type: 'affidavit', label: 'Attested affidavit' }, { type: 'passport-photo', label: 'Passport-size photograph' }], fields: [{ key: 'purpose', label: 'Certificate purpose', options: ['Employment', 'Visa / Travel', 'Other official use'] }] },
  'birth-certificate': { documents: [{ type: 'cnic', label: 'Parent or guardian CNIC', permanent: true }, { type: 'birth-proof', label: 'Hospital, immunisation or school birth evidence' }], fields: [{ key: 'registrationTiming', label: 'Registration timing', options: ['Within 90 days', '91 days to 7 years', 'More than 7 years'] }] },
  'domicile-certificate': { documents: [{ type: 'cnic', label: 'CNIC or Form-B', permanent: true }, { type: 'education-certificate', label: 'Matric or birth certificate' }, { type: 'affidavit', label: 'Residence affidavit' }, { type: 'passport-photo', label: 'Passport-size photograph' }], fields: [{ key: 'applicationArea', label: 'Domicile area', placeholder: 'District / tehsil' }] },
  'degree-attestation': { documents: [{ type: 'cnic', label: 'CNIC front and back', permanent: true }, { type: 'degree', label: 'Degree or provisional certificate' }, { type: 'transcript', label: 'Transcript / DMC' }], fields: [{ key: 'attestationDocument', label: 'Document to attest', options: ['Degree', 'Transcript', 'Degree + Transcript', 'Provisional certificate'] }] },
});

class ApplicationRequirements {
  constructor(requirements = definitions) {
    this.definitions = requirements;
    this.defaultRequirements = Object.freeze({
      documents: [{ type: 'cnic', label: 'CNIC', permanent: true }],
      fields: [],
    });
  }

  getRequirements(serviceId) {
    return this.definitions[serviceId] || this.defaultRequirements;
  }
}

const applicationRequirements = new ApplicationRequirements();
module.exports = {
  ApplicationRequirements,
  applicationRequirements,
  getRequirements: applicationRequirements.getRequirements.bind(applicationRequirements),
};
