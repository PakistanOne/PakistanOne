require('dotenv').config();
const express = require('express');
const cors = require('cors');
const connectDB = require('./config/db');
const { startDocumentRetentionScheduler } = require('./services/documentRetentionService');
const { identityRouter, internalRouter } = require('./routes/eIdentityRoutes');

class IdentityApplication {
  connectDB = connectDB;
  startDocumentRetentionScheduler = startDocumentRetentionScheduler;
  app = express();
  identityRouter = identityRouter;
  internalRouter = internalRouter;
  PORT = process.env.PORT || 5002;

  constructor() {
    // Middleware
    this.app.use(cors());
    this.app.use(express.json());
    this.app.use(express.urlencoded({ extended: false }));
    // Basic Health Check Route
    this.app.get('/api/identity/health', this.healthCheck);
    // Mount Routes
    this.app.use('/identity', this.identityRouter);
    this.app.use('/internal/identity', this.internalRouter);
  }

  healthCheck(_req, res) {
    res.json({ message: 'Identity Service is running' });
  }

  async startServer() {
    await this.connectDB();
    this.startDocumentRetentionScheduler();
    this.app.listen(this.PORT, () => {
      console.log(`Identity Service running on port ${this.PORT}`);
    });
  }
}

const instance = new IdentityApplication();

instance.startServer();
