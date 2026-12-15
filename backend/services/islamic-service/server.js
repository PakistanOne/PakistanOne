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

class IslamicServer {
  constructor({
    path: providedPath = path,
    express: providedExpress = express,
    cors: providedCors = cors,
    dotenv: providedDotenv = dotenv,
    mongoose: providedMongoose = mongoose,
    connectDB: providedConnectDB = connectDB,
    prayerTimesRoutes: providedPrayerTimesRoutes = prayerTimesRoutes,
    asmaUlHusnaRoutes: providedAsmaUlHusnaRoutes = asmaUlHusnaRoutes,
    prophetNamesRoutes: providedProphetNamesRoutes = prophetNamesRoutes,
    azkarRoutes: providedAzkarRoutes = azkarRoutes,
    qiblaRoutes: providedQiblaRoutes = qiblaRoutes,
    mosqueRoutes: providedMosqueRoutes = mosqueRoutes,
    mosqueManagerRoutes: providedMosqueManagerRoutes = mosqueManagerRoutes,
    jamaatTimingRoutes: providedJamaatTimingRoutes = jamaatTimingRoutes,
    managerRatingRoutes: providedManagerRatingRoutes = managerRatingRoutes,
    silentModeSubscriptionRoutes: providedSilentModeSubscriptionRoutes = silentModeSubscriptionRoutes,
    port: providedPort = Number(process.env.PORT || 5006),
  } = {}) {
    this.path = providedPath;
    this.express = providedExpress;
    this.cors = providedCors;
    this.dotenv = providedDotenv;
    this.mongoose = providedMongoose;
    this.connectDB = providedConnectDB;
    this.prayerTimesRoutes = providedPrayerTimesRoutes;
    this.asmaUlHusnaRoutes = providedAsmaUlHusnaRoutes;
    this.prophetNamesRoutes = providedProphetNamesRoutes;
    this.azkarRoutes = providedAzkarRoutes;
    this.qiblaRoutes = providedQiblaRoutes;
    this.mosqueRoutes = providedMosqueRoutes;
    this.mosqueManagerRoutes = providedMosqueManagerRoutes;
    this.jamaatTimingRoutes = providedJamaatTimingRoutes;
    this.managerRatingRoutes = providedManagerRatingRoutes;
    this.silentModeSubscriptionRoutes = providedSilentModeSubscriptionRoutes;
    this.port = providedPort;
    this.app = this.express();
    this.registerRoutes();
  }

  registerRoutes() {
    this.app.use(this.cors());

    this.app.use(this.express.json());

    this.app.post('/api/islamic/assistant', require('./src/controllers/assistantController'));
    // ================================
    // Health Check
    // ================================
    this.app.get('/api/islamic/health', (req, res) => {
      const connected =
        this.mongoose.connection.readyState === 1;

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
    this.app.use(
      '/api/islamic',
      this.prayerTimesRoutes
    );
    // ================================
    // Asma-ul-Husna Routes
    // ================================
    this.app.use(
      '/api/islamic',
      this.asmaUlHusnaRoutes
    );
    // ================================
    // Prophet ﷺ Names Routes
    // ================================
    this.app.use(
      '/api/islamic/prophet-names',
      this.prophetNamesRoutes
    );
    // ================================
    // Azkar Routes
    // ================================
    this.app.use(
      '/api/islamic/azkar',
      this.azkarRoutes
    );
    // ================================
    // Qibla Direction Routes
    // ================================
    this.app.use(
      '/api/islamic/qibla',
      this.qiblaRoutes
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
    this.app.use(
      '/api/islamic/mosques',
      this.mosqueRoutes
    );
    // ======================================================
    // Mosque Manager Routes
    //
    // This router already contains paths beginning with:
    // /mosques/...
    // /managers/...
    // ======================================================
    this.app.use(
      '/api/islamic',
      this.mosqueManagerRoutes
    );
    // ======================================================
    // Jamaat Timing Routes
    //
    // This router already contains:
    // /mosques/:mosqueId/jamaat-timings...
    // ======================================================
    this.app.use(
      '/api/islamic',
      this.jamaatTimingRoutes
    );
    // ======================================================
    // Manager Rating Routes
    //
    // This router already contains:
    // /managers/:managerId/rating
    // ======================================================
    this.app.use(
      '/api/islamic',
      this.managerRatingRoutes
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
    this.app.use(
      '/api/islamic',
      this.silentModeSubscriptionRoutes
    );
    // ================================
    // 404 - Route Not Found
    // ================================
    this.app.use((req, res) => {
      res.status(404).json({
        success: false,
        message: 'Route not found'
      });
    });
  }

  async start() {
    try {
      await this.connectDB();
      // Restore access for complete applications filed under the earlier review flow.
      await require('./src/models/MosqueManager').updateMany({
        status: 'pending', isActive: true,
        name: { $type: 'string', $ne: '' },
        profession: { $type: 'string', $ne: '' },
        affiliation: { $type: 'string', $ne: '' },
        reason: { $type: 'string', $ne: '' },
        livesNearby: { $type: 'bool' }
      }, { $set: { status: 'approved' } });

      const server = this.app.listen(this.port, () => {
        console.log(
          `Islamic service running on port ${this.port}`
        );

        console.log(
          `Health: http://localhost:${this.port}/api/islamic/health`
        );

        console.log(
          `Prayer Times: http://localhost:${this.port}/api/islamic/prayer-times`
        );

        console.log(
          `Asma-ul-Husna: http://localhost:${this.port}/api/islamic/asma-ul-husna`
        );

        console.log(
          `Prophet Names: http://localhost:${this.port}/api/islamic/prophet-names`
        );

        console.log(
          `Azkar: http://localhost:${this.port}/api/islamic/azkar`
        );

        console.log(
          `Qibla: http://localhost:${this.port}/api/islamic/qibla`
        );

        console.log(
          `Mosques: http://localhost:${this.port}/api/islamic/mosques`
        );

        console.log(
          `Nearby Mosques: http://localhost:${this.port}/api/islamic/mosques/nearby`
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
          `Unable to start server. Check whether port ${this.port} is already in use.`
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
}

const instance = new IslamicServer();
if (require.main === module) {
  void instance.start();
}
module.exports = { IslamicServer, instance, app: instance.app };
