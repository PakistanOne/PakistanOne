// Citizen attributes belong in Identity, not Government application payloads.
const identityFields = new Set([
  'name', 'fullname', 'firstname', 'lastname', 'fathername', 'username',
  'cnic', 'nicop', 'passport', 'passportnumber', 'identitynumber',
  'dateofbirth', 'birthdate', 'dob', 'gender', 'nationality',
  'phone', 'phonenumber', 'mobile', 'mobilenumber', 'email',
  'address', 'city', 'district', 'province',
  'personalinfo', 'personaldetails', 'nationalidentity', 'contactinfo',
  'issuedate', 'expirydate', 'userid',
]);

class SubmittedDataValidator {
  constructor(forbiddenFields = identityFields) {
    this.identityFields = forbiddenFields;
    this.identityPattern = /name$|cnic|nicop|passport|dateofbirth|birthdate|dob$|email|phone|address/;
  }

  containsIdentityFields(value) {
    if (!value || typeof value !== 'object') return false;
    return Object.entries(value).some(([key, nested]) => {
      const normalized = key.replace(/[^a-z]/gi, '').toLowerCase();
      return this.identityFields.has(normalized) || this.identityPattern.test(normalized) ||
        this.containsIdentityFields(nested);
    });
  }
}

const submittedDataValidator = new SubmittedDataValidator();
module.exports = {
  SubmittedDataValidator,
  submittedDataValidator,
  containsIdentityFields: submittedDataValidator.containsIdentityFields.bind(submittedDataValidator),
};
