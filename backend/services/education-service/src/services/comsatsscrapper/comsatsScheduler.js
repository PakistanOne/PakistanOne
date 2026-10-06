const cron = require('node-cron');

const {
  updateComsatsAdmissionData
} = require('./comsatsUpdater');

const startComsatsScheduler = () => {
  // Runs every Sunday at 2:00 AM.
  cron.schedule('0 2 * * 0', async () => {
    console.log(
      'Starting weekly COMSATS admission update...'
    );

    try {
      await updateComsatsAdmissionData();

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
};

module.exports = {
  startComsatsScheduler
};