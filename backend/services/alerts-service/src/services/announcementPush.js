const Announcement = require('../models/Announcement');
const Device = require('../models/AlertDevice');
const Preferences = require('../models/AlertPreferences');

class AnnouncementPush {
  Announcement = Announcement;
  Device = Device;
  Preferences = Preferences;
  deliveryWindow = 60 * 60 * 1000;
  leaseTime = 5 * 60 * 1000;
  maxAttempts = 4;
  batchSize = 25;
  categoryLabels = {
    accident: 'Accident', 'road-closure': 'Road closure', weather: 'Weather alert',
    safety: 'Safety alert', 'missing-child': 'Missing child', 'missing-person': 'Missing person',
    'lost-item': 'Lost item', 'found-item': 'Found item', fire: 'Fire or hazard',
    medical: 'Medical emergency', harassment: 'Harassment', theft: 'Theft or crime',
    'suspicious-activity': 'Suspicious activity', community: 'Community update',
  };

  recipientQuery(alert, now) {
    const nearby = alert.audience === 'nearby';
    return [
      ...(nearby ? [{
        $match: {
          nearbyExpiresAt: { $gt: now },
          nearbyLocation: { $geoWithin: {
            $centerSphere: [alert.location.coordinates, alert.radiusKm / 6371.0088],
          } },
        },
      }] : []),
      { $lookup: {
        from: this.Preferences.collection.name,
        localField: 'ownerId',
        foreignField: '_id',
        as: 'preferences',
      } },
      { $match: { preferences: { $elemMatch: {
        pushEnabled: true,
        ...(nearby && { locationEnabled: true }),
      } } } },
      { $match: { ownerId: { $ne: alert.ownerId } } },
      { $project: { _id: 1, ownerId: 1 } },
    ];
  }

  notificationData(alert) {
    const description = alert.description.replace(/\s+/g, ' ').trim();
    const summary = Array.from(description);
    return {
      alertId: String(alert._id),
      category: alert.category,
      title: alert.title.replace(/\s+/g, ' ').trim(),
      categoryLabel: this.categoryLabels[alert.category] || 'Community alert',
      body: summary.length > 220 ? `${summary.slice(0, 219).join('')}…` : description,
      location: alert.location?.label || '',
    };
  }

  async sendBatch(auth, devices, data, ttl) {
    const [projectId, accessToken] = await Promise.all([auth.getProjectId(), auth.getAccessToken()]);
    const endpoint = `https://fcm.googleapis.com/v1/projects/${encodeURIComponent(projectId)}/messages:send`;
    const outcomes = await Promise.allSettled(devices.map(async ({ _id, ownerId }) => {
      const response = await fetch(endpoint, {
        method: 'POST',
        headers: { Authorization: `Bearer ${accessToken}`, 'Content-Type': 'application/json' },
        body: JSON.stringify({ message: {
          token: _id, data,
          android: { priority: 'high', ttl: `${Math.floor(ttl / 1000)}s` },
        } }),
        signal: AbortSignal.timeout(12_000),
      });
      const result = await response.json();
      if (response.ok) return true;
      if (result.error?.details?.some(detail => detail.errorCode === 'UNREGISTERED')) {
        await this.Device.deleteOne({ _id, ownerId });
        return false;
      }
      throw new Error(`FCM returned HTTP ${response.status}`);
    }));
    return {
      accepted: outcomes.filter(outcome => outcome.status === 'fulfilled' && outcome.value).length,
      retry: outcomes.some(outcome => outcome.status === 'rejected'),
    };
  }

  async deliverNext(messaging) {
    const now = new Date();
    let lease = new Date(now.getTime() + this.leaseTime);
    const alert = await this.Announcement.findOneAndUpdate(
      {
        status: 'published',
        publishedAt: { $gte: new Date(now.getTime() - this.deliveryWindow) },
        pushAfter: { $lte: now },
        $or: [{ pushAttempts: { $exists: false } }, { pushAttempts: { $lt: this.maxAttempts } }],
      },
      { $set: { pushAfter: lease }, $inc: { pushAttempts: 1 } },
      { sort: { pushAfter: 1 }, returnDocument: 'after' },
    );
    if (!alert) return;
    let retry = false;
    let accepted = 0;
    const flush = async devices => {
      const ttl = alert.publishedAt.getTime() + this.deliveryWindow - Date.now();
      if (ttl <= 0) return false;
      const nextLease = new Date(Date.now() + this.leaseTime);
      const result = await this.Announcement.updateOne(
        { _id: alert._id, status: 'published', pushAfter: lease },
        { $set: { pushAfter: nextLease } },
      );
      if (!result.matchedCount) return false;
      lease = nextLease;
      const delivery = await this.sendBatch(messaging, devices, this.notificationData(alert), ttl);
      accepted += delivery.accepted;
      retry ||= delivery.retry;
      return true;
    };
    try {
      let batch = [];
      for await (const device of this.Device.aggregate(this.recipientQuery(alert, now)).cursor()) {
        batch.push(device);
        if (batch.length < this.batchSize) continue;
        if (!await flush(batch)) break;
        batch = [];
      }
      if (batch.length > 0 && batch.length < this.batchSize) await flush(batch);
    } catch (error) {
      retry = true;
      console.warn('Announcement push request failed:', error.code || error.name);
    }
    const reschedule = retry && alert.pushAttempts < this.maxAttempts;
    await this.Announcement.updateOne(
      { _id: alert._id, pushAfter: lease },
      reschedule
        ? { $set: { pushAfter: new Date(Date.now() + 30_000 * alert.pushAttempts) } }
        : { $unset: { pushAfter: 1 } },
    );
    if (retry && !reschedule) console.warn('Announcement push delivery exhausted its retries:', String(alert._id));
    if (accepted > 0) console.log('Firebase accepted announcement pushes:', String(alert._id), accepted);
  }

  startAnnouncementPush() {
    if (!process.env.GOOGLE_APPLICATION_CREDENTIALS) {
      console.log('Announcement push delivery is disabled until Firebase credentials are configured.');
      return;
    }
    let messaging;
    try {
      const { GoogleAuth } = require('google-auth-library');
      messaging = new GoogleAuth({ scopes: ['https://www.googleapis.com/auth/firebase.messaging'] });
    } catch (error) {
      console.error('Could not initialize Firebase announcement push:', error.name);
      return;
    }
    let running = false;
    let lastCleanup = 0;
    const tick = async () => {
      if (running) return;
      running = true;
      try {
        const now = Date.now();
        if (now - lastCleanup > this.leaseTime) {
          await this.Device.updateMany({
            nearbyExpiresAt: { $lte: new Date(now) },
          }, { $unset: { nearbyLocation: 1, nearbyExpiresAt: 1 } });
          lastCleanup = now;
        }
        await this.deliverNext(messaging);
      } catch (error) {
        console.error('Announcement push worker failed:', error.name);
      } finally {
        running = false;
      }
    };
    setInterval(tick, 5_000).unref();
    void tick();
    console.log('Announcement push delivery is enabled.');
  }
}

const instance = new AnnouncementPush();

module.exports = {
  startAnnouncementPush: instance.startAnnouncementPush.bind(instance),
  recipientQuery: instance.recipientQuery.bind(instance),
  notificationData: instance.notificationData.bind(instance),
  sendBatch: instance.sendBatch.bind(instance),
};
