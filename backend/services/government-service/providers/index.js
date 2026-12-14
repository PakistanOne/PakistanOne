const MockNadraProvider = require('./MockNadraProvider');

// Provider selection lives here, outside the application business logic.
class GovernmentProviderFactory {
  constructor(ProviderClass = MockNadraProvider) {
    this.ProviderClass = ProviderClass;
  }

  create() { return new this.ProviderClass(); }
}

const providerFactory = new GovernmentProviderFactory();
const provider = providerFactory.create();
module.exports = provider;
module.exports.GovernmentProviderFactory = GovernmentProviderFactory;
module.exports.providerFactory = providerFactory;
