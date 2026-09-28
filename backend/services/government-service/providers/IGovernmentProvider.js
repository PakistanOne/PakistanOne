class IGovernmentProvider {
  async submitApplication(serviceId, submittedData) {
    throw new Error('submitApplication must be implemented by the provider.');
  }

  async getStatus(providerReference) {
    throw new Error('getStatus must be implemented by the provider.');
  }
}

module.exports = IGovernmentProvider;
