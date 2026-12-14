require('dotenv').config();
const express = require('express');
const cors = require('cors');
const connectDB = require('./config/db');
const governmentRoutes = require('./routes/governmentRoutes');
const { scheduleGovernmentCrawlers } = require('./crawlers/scheduler');

class GovernmentServer {
  constructor({
    expressLibrary = express,
    corsMiddleware = cors,
    databaseConnector = connectDB,
    routes = governmentRoutes,
    crawlerScheduler = scheduleGovernmentCrawlers,
    environment = process.env,
  } = {}) {
    this.express = expressLibrary;
    this.cors = corsMiddleware;
    this.connectDB = databaseConnector;
    this.governmentRoutes = routes;
    this.scheduleGovernmentCrawlers = crawlerScheduler;
    this.environment = environment;
    this.port = this.environment.PORT || 5003;
    this.app = this.createApp();
  }

  createApp() {
    const app = this.express();
    app.use(this.cors());
    app.use(this.express.json());
    app.use('/government', this.governmentRoutes);
    return app;
  }

  async start() {
    try {
      await this.connectDB();
      this.scheduleGovernmentCrawlers();
      return this.app.listen(this.port, () => {
        console.log(`Government Service running on port ${this.port}`);
      });
    } catch {
      console.error('Government database connection failed. Check the local configuration and network access.');
      process.exit(1);
      return null;
    }
  }
}

const governmentServer = new GovernmentServer();
governmentServer.start();

module.exports = { GovernmentServer, governmentServer };
