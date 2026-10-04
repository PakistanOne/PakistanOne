require('dotenv').config();
const express = require('express');
const cors = require('cors');
const connectDB = require('./config/db');
const { startDocumentRetentionScheduler } = require('./services/documentRetentionService');

const app = express();

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: false }));

// Basic Health Check Route
app.get('/api/identity/health', (req, res) => {
  res.json({ message: 'Identity Service is running' });
});

// Import Routes
const { identityRouter, internalRouter } = require('./routes/eIdentityRoutes');

// Mount Routes
app.use('/identity', identityRouter);
app.use('/internal/identity', internalRouter);

const PORT = process.env.PORT || 5002;

const startServer = async () => {
  await connectDB();
  startDocumentRetentionScheduler();
  app.listen(PORT, () => {
    console.log(`Identity Service running on port ${PORT}`);
  });
};

startServer();
