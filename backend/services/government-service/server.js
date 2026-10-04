require('dotenv').config();
const express = require('express');
const cors = require('cors');
const connectDB = require('./config/db');
const governmentRoutes = require('./routes/governmentRoutes');
const { scheduleGovernmentCrawlers } = require('./crawlers/scheduler');

const app = express();
app.use(cors());
app.use(express.json());
app.use('/government', governmentRoutes);

const PORT = process.env.PORT || 5003;

const startServer = async () => {
  try {
    await connectDB();
    scheduleGovernmentCrawlers();
    app.listen(PORT, () => {
      console.log(`Government Service running on port ${PORT}`);
    });
  } catch {
    console.error('Government database connection failed. Check the local configuration and network access.');
    process.exit(1);
  }
};

startServer();
