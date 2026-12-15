require('dotenv').config();
const express = require('express');
const cors = require('cors');
const connectDB = require('./config/db');
const healthRoutes = require('./routes/healthRoutes');

class HealthApplication {
  connectDB = connectDB;
  healthRoutes = healthRoutes;
  app = express();
  PORT = process.env.PORT || 5005;

  constructor() {
    this.app.use(cors());
    this.app.use(express.json());
    this.app.use('/health', this.healthRoutes);
  }

  async startServer() {
    try {
      await this.connectDB();

      const server = this.app.listen(this.PORT, () => {
        console.log(`Health service running on port ${this.PORT}`);
      });

      server.on('error', error => {
        console.error('Server failed to start:', error.code);
        process.exit(1);
      });
    } catch (error) {
      console.error('Database connection failed:', error.name);
      process.exit(1);
    }
  }
}

const instance = new HealthApplication();

instance.startServer();
