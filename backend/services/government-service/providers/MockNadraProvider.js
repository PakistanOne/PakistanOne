const { randomUUID } = require('crypto');
const IGovernmentProvider = require('./IGovernmentProvider');

class MockNadraProvider extends IGovernmentProvider {
  constructor() {
    super();
    // Simulation only; references/statuses are lost when this process restarts.
    this.statuses = new Map();
  }

  async submitApplication(serviceId, submittedData) {
    const providerReference = `SIM-NADRA-${randomUUID()}`;
    this.statuses.set(providerReference, 'SUBMITTED');
    return { providerReference, status: 'SUBMITTED' };
  }

  async getStatus(providerReference) {
    const status = this.statuses.get(providerReference);
    return status ? { providerReference, status } : null;
  }
}

module.exports = MockNadraProvider;
