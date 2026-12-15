require('dotenv').config();
const express = require('express');
const connectDB = require('./src/config/db');
const alertsRoutes = require('./src/routes/alertsRoutes');
const Announcement = require('./src/models/Announcement');
const AlertInteraction = require('./src/models/AlertInteraction');
const SafetyNetwork = require('./src/models/SafetyNetwork');
const SosSession = require('./src/models/SosSession');
const AlertDevice = require('./src/models/AlertDevice');
const VerificationNetwork = require('./src/models/VerificationNetwork');
const { startAnnouncementPush } = require('./src/services/announcementPush');
const { BloodRequest } = require('./src/models/BloodRequest');
const { startBloodRequests } = require('./src/services/bloodPush');
const mongoose = require('mongoose');

class AlertsApplication {
  connectDB = connectDB;
  alertsRoutes = alertsRoutes;
  Announcement = Announcement;
  AlertInteraction = AlertInteraction;
  SafetyNetwork = SafetyNetwork;
  SosSession = SosSession;
  AlertDevice = AlertDevice;
  VerificationNetwork = VerificationNetwork;
  app = express();

  constructor() {
    this.app.use(express.json());
    this.app.use('/api/alerts', this.alertsRoutes);
    this.app.use((error, _req, res, next) => {
      if (res.headersSent) return next(error);
      if (error.type === 'entity.parse.failed' || error.type === 'entity.too.large') {
        return res.status(error.status).json({ success: false, code: 'INVALID_BODY', message: 'Invalid request body.' });
      }
      console.error('Alerts request failed:', error.name);
      return res.status(503).json({ success: false, code: 'ALERTS_UNAVAILABLE', message: 'Alerts & Safety is temporarily unavailable.' });
    });
  }

  async start() {
    await this.connectDB();
    await Promise.all([this.Announcement.init(), this.AlertInteraction.init(), this.SafetyNetwork.init(), this.SosSession.init(), this.AlertDevice.init(), this.VerificationNetwork.init(), BloodRequest.init()]);
    const port = process.env.PORT || 5007;
    this.app.listen(port, () => console.log(`Alerts Service running on port ${port}`));
    startAnnouncementPush();
    startBloodRequests();
  }
}

const application = new AlertsApplication();

if (require.main === module) {
  application.start().catch(error => {
    console.error('Alerts startup failed:', error.name);
    process.exitCode = 1;
    mongoose.disconnect().catch(() => {});
  });
}

module.exports = application.app;
