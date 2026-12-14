require('dotenv').config();
const express = require('express');
const connectDB = require('./src/config/db');
const authRoutes = require('./src/routes/authRoutes');

class AuthServer {
  constructor({
    expressLibrary = express,
    databaseConnector = connectDB,
    authRouter = authRoutes,
    environment = process.env,
  } = {}) {
    this.express = expressLibrary;
    this.connectDB = databaseConnector;
    this.authRoutes = authRouter;
    this.environment = environment;
    this.app = this.createApp();
  }

  createApp() {
    const app = this.express();
    app.use(this.express.json());
    app.get('/', this.healthCheck.bind(this));
    app.use('/api/auth', this.authRoutes);
    return app;
  }

  healthCheck(_req, res) {
    return res.send('API is running...');
  }

  async start() {
    try {
      await this.connectDB();
      const port = this.environment.PORT || 5000;
      return this.app.listen(port, () => {
        console.log(`Server is running in ${this.environment.NODE_ENV || 'development'} mode on port ${port}`);
      });
    } catch (error) {
      console.error('Failed to start the server:', error);
      process.exit(1);
    }
  }
}

const authServer = new AuthServer();

if (require.main === module) {
  authServer.start();
}

module.exports = authServer.app;
module.exports.AuthServer = AuthServer;
module.exports.authServer = authServer;
