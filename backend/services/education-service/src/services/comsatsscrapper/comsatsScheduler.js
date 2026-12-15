const cron = require('node-cron');
const {
  updateComsatsAdmissionData
} = require('./comsatsUpdater');

class ComsatsScheduler {
  updateComsatsAdmissionData = updateComsatsAdmissionData;

  startComsatsScheduler() {
    // Runs every Sunday at 2:00 AM.
    cron.schedule('0 2 * * 0', async () => {
      console.log(
        'Starting weekly COMSATS admission update...'
      );

      try {
        await this.updateComsatsAdmissionData();

        console.log(
          'Weekly COMSATS update completed.'
        );
      } catch (error) {
        console.error(
          'Weekly COMSATS update failed:',
          error.message
        );
      }
    });

    console.log(
      'COMSATS weekly scheduler started.'
    );
  }
}

const instance = new ComsatsScheduler();

module.exports = {
  startComsatsScheduler: instance.startComsatsScheduler.bind(instance),
};
