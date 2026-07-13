// 1. Import packages
const {
  startComsatsScheduler
} = require('./services/comsatsScheduler');
const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
require('dotenv').config();

// 2. Import routes
const educationRoutes = require('./routes/educationRoutes');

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

// 8. Connect MongoDB
mongoose
  .connect(process.env.MONGO_URI)
  .then(() => console.log('MongoDB connected successfully'))
  .catch((err) => console.log('MongoDB connection error:', err));

// 9. Start server
const PORT = process.env.PORT || 5000;

app.listen(PORT, () => {
  console.log(`Server is running on port ${PORT}`);
  startComsatsScheduler();
});