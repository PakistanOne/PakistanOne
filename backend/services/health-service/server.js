require('dotenv').config();

const express = require('express');
const cors = require('cors');
const connectDB = require('./config/db');
const healthRoutes = require('./routes/healthRoutes');

const app = express();

app.use(cors());
app.use(express.json());

app.use('/health', healthRoutes);

const PORT = process.env.PORT || 5005;

async function startServer() {
  try {
    await connectDB();

    const server = app.listen(PORT, () => {
      console.log(`Health service running on port ${PORT}`);
    });

    server.on('error', error => {
      console.error('Server failed to start:', error.code);
      process.exit(1);
    });
  } catch (error) {
    console.error('Database connection failed:', error.name);
    process.exit(1);
  }
}

startServer();
