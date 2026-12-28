require('dotenv').config();
const express = require('express');
const connectDB = require('./src/config/db');
const financeRoutes = require('./src/routes/financeRoutes');
const paymentPlacesRoutes = require('./src/routes/paymentPlacesRoutes');

class FinanceServer {
  constructor({
    expressLibrary = express,
    databaseConnector = connectDB,
    financeRouter = financeRoutes,
    paymentPlacesRouter = paymentPlacesRoutes,
    environment = process.env,
  } = {}) {
    this.express = expressLibrary;
    this.connectDB = databaseConnector;
    this.financeRoutes = financeRouter;
    this.paymentPlacesRoutes = paymentPlacesRouter;
    this.environment = environment;
    this.app = this.createApp();
  }

  createApp() {
    const app = this.express();
    app.use(this.express.json());
    app.get('/', this.healthCheck.bind(this));
    this.mountFinanceRoutes(app, '/api/finance');
    this.mountFinanceRoutes(app, '/api/auth/finance');
    return app;
  }

  mountFinanceRoutes(app, basePath) {
    app.use(`${basePath}/payment-places`, this.paymentPlacesRoutes);
    app.use(basePath, this.financeRoutes);
  }

  healthCheck(_req, res) {
    return res.send('Finance API is running...');
  }

  async start() {
    try {
      await this.connectDB();
      const port = this.environment.PORT || 5008;
      return this.app.listen(port, () => {
        console.log(`Finance service running on port ${port}`);
      });
    } catch (error) {
      console.error('Failed to start the finance service:', error);
      process.exit(1);
    }
  }
}

const financeServer = new FinanceServer();

if (require.main === module) {
  financeServer.start();
}

module.exports = financeServer.app;
module.exports.FinanceServer = FinanceServer;
module.exports.financeServer = financeServer;
