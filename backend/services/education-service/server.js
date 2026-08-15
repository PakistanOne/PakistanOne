// 1. Import packages
const {
  startComsatsScheduler
} = require('./src/services/comsatsScheduler');
const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
require('dotenv').config();

// 2. Import routes
const educationRoutes = require('./src/routes/educationRoutes');
const connectDB = require('./src/config/db');

// 3. Create app
const app = express();

// 4. Middleware
app.use(cors());
app.use(express.json());

// Show every request in terminal
app.use((req, res, next) => {
  console.log('Request:', req.method, req.originalUrl);
  next();
});

// 5. Test route
app.get('/api/test', (req, res) => {
  res.json({ message: 'Server is alive and working' });
});

// 6. Institute routes
app.use('/api/institutes', educationRoutes);

// 7. 404 route checker
app.use((req, res) => {
  res.status(404).json({
    message: 'Route not found',
    method: req.method,
    url: req.originalUrl
  });
});

// 8. Connect MongoDB and Start server
const startServer = async () => {
  try {
    await connectDB();
    const PORT = process.env.PORT || 5001;
    app.listen(PORT, () => {
      console.log(`Server is running on port ${PORT}`);
      startComsatsScheduler();
    });
  } catch (error) {
    console.error('Failed to start server:', error);
    process.exit(1);
  }
};

startServer();