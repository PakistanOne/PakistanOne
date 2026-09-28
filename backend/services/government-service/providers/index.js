const MockNadraProvider = require('./MockNadraProvider');

// Provider selection lives here, outside the application business logic.
module.exports = new MockNadraProvider();
