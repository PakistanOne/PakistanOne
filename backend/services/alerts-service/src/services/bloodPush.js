const { Profile, BloodRequest } = require('../models/BloodRequest');
const Device = require('../models/AlertDevice');
const { sendBatch } = require('./announcementPush');

class BloodPush {
  Device = Device;
  stages = [
    ['donorAfter', 'donorAttempts', 'broadcast'],
    ['shareAfter', 'shareAttempts', 'share'],
  ];

  recipientQuery(request, stage) {
    if (stage === 'broadcast') {
      return [{ $project: { _id: 1, ownerId: 1 } }];
    }
    const share = stage === 'share';
    return [
      { $match: { ownerId: { $ne: request.owner } } },
      { $lookup: { from: Profile.collection.name, localField: 'ownerId',
        foreignField: '_id', as: 'profile' } },
      { $match: { profile: { $elemMatch: share
        ? { shareAlerts: true, cityKey: request.cityKey, $nor: [
            { group: request.group, donorAlerts: true, available: true },
          ] }
        : { donorAlerts: true, available: true, group: request.group,
            cityKey: stage === 'city' ? request.cityKey : { $nin: [request.cityKey, ''] } },
      } } },
      { $project: { _id: 1, ownerId: 1 } },
    ];
  }

  async deliver(auth, [after, attempts, stage]) {
    const now = new Date();
    const lease = new Date(+now + 300000);
    const request = await BloodRequest.findOneAndUpdate({
      status: 'open', deadline: { $gt: now }, [after]: { $lte: now }, [attempts]: { $lt: 4 },
    }, { $set: { [after]: lease }, $inc: { [attempts]: 1 } }, {
      sort: { [after]: 1 }, returnDocument: 'after',
    }).lean();
    if (!request) return;

    const share = stage === 'share';
    const data = {
      alertId: String(request._id),
      category: share ? 'blood-share' : 'blood-donor',
      categoryLabel: share ? 'Help find a donor' : 'Blood requested',
      title: request.group,
      body: request.hospital + ' needs ' + request.units + ' unit(s). Open the request for details.',
      location: request.city, deadline: request.deadline.toISOString(),
    };
    const active = { _id: request._id, status: 'open', [after]: lease };
    let retry = false;
    let accepted = 0;
    const flush = async batch => {
      const ttl = Math.min(+request.deadline - Date.now(), 3600000);
      if (ttl < 1000 || !await BloodRequest.exists({ ...active, deadline: { $gt: new Date() } })) return false;
      const result = await sendBatch(auth, batch, data, ttl);
      retry ||= result.retry;
      accepted += result.accepted;
      return true;
    };
    try {
      let batch = [];
      for await (const device of this.Device.aggregate(this.recipientQuery(request, stage)).cursor()) {
        batch.push(device);
        if (batch.length < 25) continue;
        const next = batch;
        batch = [];
        if (!await flush(next)) break;
      }
      if (batch.length) await flush(batch);
    } catch (error) {
      retry = true;
      console.warn('Blood request push failed:', error.name);
    }
    await BloodRequest.updateOne(active, retry && request[attempts] < 4
      ? { $set: { [after]: new Date(Date.now() + 30000 * request[attempts]) } }
      : { $unset: { [after]: 1 } });
    if (accepted) console.log('Firebase accepted blood request pushes:', accepted, stage);
  }

  startBloodRequests() {
    const auth = process.env.GOOGLE_APPLICATION_CREDENTIALS
      ? new (require('google-auth-library').GoogleAuth)({ scopes: ['https://www.googleapis.com/auth/firebase.messaging'] })
      : null;
    let running = false;
    const tick = async () => {
      if (running) return;
      running = true;
      try {
        await BloodRequest.updateMany({ status: 'open', deadline: { $lte: new Date() } }, [
          { $set: { status: 'expired', closedAt: '$deadline' } },
          { $unset: ['donorAfter', 'widerAfter', 'shareAfter'] },
        ], { updatePipeline: true });
        if (auth) for (const stage of this.stages) await this.deliver(auth, stage);
      } catch (error) {
        console.warn('Blood request worker failed:', error.name);
      } finally {
        running = false;
      }
    };
    setInterval(tick, 10000).unref();
    void tick();
  }
}

const instance = new BloodPush();

module.exports = {
  startBloodRequests: instance.startBloodRequests.bind(instance),
  recipientQuery: instance.recipientQuery.bind(instance),
};
