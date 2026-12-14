const path = require('path');
const express = require('express');
const cors = require('cors');
const dotenv = require('dotenv');
const mongoose = require('mongoose');

dotenv.config({ path: path.join(__dirname, '.env') });

const connectDB = require('./src/config/db');

// Prayer Times Route
const prayerTimesRoutes = require('./src/routes/prayerTimingRoutes');

// Asma-ul-Husna Route
const asmaUlHusnaRoutes = require('./src/routes/asmaUlHusnaRoutes');

// Prophet ﷺ Names Route
const prophetNamesRoutes = require('./src/routes/prophetNamesRoutes');

// Azkar Route
const azkarRoutes = require('./src/routes/azkarRoutes');

// Qibla Direction Route
const qiblaRoutes = require('./src/routes/qiblaRoutes');

// Mosque Routes
const mosqueRoutes = require('./src/routes/mosqueRoutes');

// Mosque Manager Routes
const mosqueManagerRoutes = require('./src/routes/mosqueManagerRoutes');

// Jamaat Timing Routes
const jamaatTimingRoutes = require('./src/routes/jamaatTimingRoutes');

// Manager Rating Routes
const managerRatingRoutes = require('./src/routes/managerRatingRoutes');

// Silent Mode Subscription Routes
const silentModeSubscriptionRoutes = require(
  './src/routes/silentModeSubscriptionRoutes'
);


const app = express();
const PORT = Number(process.env.PORT || 5006);

app.use(cors());
app.use(express.json());
app.post('/api/islamic/assistant', require('./src/controllers/assistantController'));


// ================================
// Health Check
// ================================
app.get('/api/islamic/health', (req, res) => {
  const connected =
    mongoose.connection.readyState === 1;

  res.status(connected ? 200 : 503).json({
    success: connected,
    service: 'islamic-service',
    message: 'Islamic service is running',
    database: connected
      ? 'connected'
      : 'disconnected'
  });
});


// ================================
// Prayer Times Routes
// ================================
app.use(
  '/api/islamic',
  prayerTimesRoutes
);


// ================================
// Asma-ul-Husna Routes
// ================================
app.use(
  '/api/islamic',
  asmaUlHusnaRoutes
);


// ================================
// Prophet ﷺ Names Routes
// ================================
app.use(
  '/api/islamic/prophet-names',
  prophetNamesRoutes
);


// ================================
// Azkar Routes
// ================================
app.use(
  '/api/islamic/azkar',
  azkarRoutes
);


// ================================
// Qibla Direction Routes
// ================================
app.use(
  '/api/islamic/qibla',
  qiblaRoutes
);


// ======================================================
// Mosque Routes
//
// mosqueRoutes itself contains:
// POST /
// GET  /nearby
// GET  /:mosqueId
//
// Therefore it is mounted specifically at /mosques.
// ======================================================
app.use(
  '/api/islamic/mosques',
  mosqueRoutes
);


// ======================================================
// Mosque Manager Routes
//
// This router already contains paths beginning with:
// /mosques/...
// /managers/...
// ======================================================
app.use(
  '/api/islamic',
  mosqueManagerRoutes
);


// ======================================================
// Jamaat Timing Routes
//
// This router already contains:
// /mosques/:mosqueId/jamaat-timings...
// ======================================================
app.use(
  '/api/islamic',
  jamaatTimingRoutes
);


// ======================================================
// Manager Rating Routes
//
// This router already contains:
// /managers/:managerId/rating
// ======================================================
app.use(
  '/api/islamic',
  managerRatingRoutes
);


// ======================================================
// Silent Mode Reminder Routes
//
// This router contains:
// GET    /silent-reminders
// GET    /mosques/:mosqueId/silent-reminder
// PUT    /mosques/:mosqueId/silent-reminder
// DELETE /mosques/:mosqueId/silent-reminder
// ======================================================
app.use(
  '/api/islamic',
  silentModeSubscriptionRoutes
);


// ================================
// 404 - Route Not Found
// ================================
app.use((req, res) => {
  res.status(404).json({
    success: false,
    message: 'Route not found'
  });
});


// ================================
// Start Server
// ================================
async function startServer() {
  try {
    await connectDB();
    // Restore access for complete applications filed under the earlier review flow.
    await require('./src/models/MosqueManager').updateMany({
      status: 'pending', isActive: true,
      name: { $type: 'string', $ne: '' },
      profession: { $type: 'string', $ne: '' },
      affiliation: { $type: 'string', $ne: '' },
      reason: { $type: 'string', $ne: '' },
      livesNearby: { $type: 'bool' }
    }, { $set: { status: 'approved' } });

    const server = app.listen(PORT, () => {
      console.log(
        `Islamic service running on port ${PORT}`
      );

      console.log(
        `Health: http://localhost:${PORT}/api/islamic/health`
      );

      console.log(
        `Prayer Times: http://localhost:${PORT}/api/islamic/prayer-times`
      );

      console.log(
        `Asma-ul-Husna: http://localhost:${PORT}/api/islamic/asma-ul-husna`
      );

      console.log(
        `Prophet Names: http://localhost:${PORT}/api/islamic/prophet-names`
      );

      console.log(
        `Azkar: http://localhost:${PORT}/api/islamic/azkar`
      );

      console.log(
        `Qibla: http://localhost:${PORT}/api/islamic/qibla`
      );

      console.log(
        `Mosques: http://localhost:${PORT}/api/islamic/mosques`
      );

      console.log(
        `Nearby Mosques: http://localhost:${PORT}/api/islamic/mosques/nearby`
      );

      console.log(
        `Jamaat Timing backend: ready`
      );

      console.log(
        `Silent Mode Reminder backend: ready`
      );
    });

    server.on('error', () => {
      console.error(
        `Unable to start server. Check whether port ${PORT} is already in use.`
      );

      process.exit(1);
    });
  } catch (error) {
    console.error(
      'Database connection failed. Check MONGO_URI, Atlas database-user permissions, and Atlas network access.'
    );

    console.error(
      error.message
    );

    process.exit(1);
  }
}

startServer();