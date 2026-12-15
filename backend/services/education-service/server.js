const {
  startComsatsScheduler
} = require('./src/services/comsatsscrapper/comsatsScheduler');
const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
require('dotenv').config();
const educationRoutes = require('./src/routes/educationRoutes');
const educationAIRoutes = require('./src/routes/educationAIRoutes');
const connectDB = require('./src/config/db');

class EducationApplication {
  startComsatsScheduler = startComsatsScheduler;
  educationRoutes = educationRoutes;
  educationAIRoutes = educationAIRoutes;
  connectDB = connectDB;
  app = express();

  constructor() {
    this.app.use(cors());
    this.app.use(express.json());
    this.app.use(this.logRequest);
    this.app.get('/api/test', this.healthCheck);
    this.app.use('/api/institutes', this.educationRoutes);
    this.app.use('/api/education/ai', this.educationAIRoutes);
    this.app.use(this.notFound);
  }

  logRequest(req, res, next) {
    console.log('Request:', req.method, req.originalUrl);
    next();
  }

  healthCheck(req, res) {
    res.json({ message: 'Server is alive and working' });
  }

  notFound(req, res) {
    res.status(404).json({
      message: 'Route not found',
      method: req.method,
      url: req.originalUrl
    });
  }


  async startServer() {
    try {
      await this.connectDB();

      const PORT = process.env.PORT || 5001;

      this.app.listen(PORT, () => {
        console.log(`Server is running on port ${PORT}`);

        this.startComsatsScheduler();
      });

    } catch (error) {
      console.error('Failed to start server:', error);
      process.exit(1);
    }
  }
}

const application = new EducationApplication();

application.startServer();
