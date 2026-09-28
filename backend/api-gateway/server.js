require('dotenv').config();
const express = require('express');
const cors = require('cors');
const { createProxyMiddleware } = require('http-proxy-middleware');

const app = express();

app.use(cors());

// The gateway only routes requests, it doesn't parse body so proxy can pass it as-is
// Exception: if you need to do something with the body, but for simple proxying, leave it raw.

const AUTH_SERVICE_URL = process.env.AUTH_SERVICE_URL || 'http://localhost:5000';
const EDUCATION_SERVICE_URL = process.env.EDUCATION_SERVICE_URL || 'http://localhost:5001';
const IDENTITY_SERVICE_URL = process.env.IDENTITY_SERVICE_URL || 'http://localhost:5002';
const GOVERNMENT_SERVICE_URL = process.env.GOVERNMENT_SERVICE_URL || 'http://localhost:5003';

// Proxy /api/auth to Auth Service
app.use('/api/auth', createProxyMiddleware({
  target: AUTH_SERVICE_URL,
  changeOrigin: true,
  pathRewrite: (path, req) => req.originalUrl,
}));

// Proxy /api/institutes to Education Service
app.use('/api/institutes', createProxyMiddleware({
  target: EDUCATION_SERVICE_URL,
  changeOrigin: true,
  pathRewrite: (path, req) => req.originalUrl,
}));

// Proxy /identity to Identity Service (User-facing only)
app.use('/identity', createProxyMiddleware({
  target: IDENTITY_SERVICE_URL,
  changeOrigin: true,
  pathRewrite: (path, req) => req.originalUrl,
}));

// Proxy /government to Government Service (User-facing only).
// Includes services, offices/nearby, applications and the future assistant/query.
app.use('/government', createProxyMiddleware({
  target: GOVERNMENT_SERVICE_URL,
  changeOrigin: true,
  pathRewrite: (path, req) => req.originalUrl,
}));

// Health check
app.get('/api/gateway/status', (req, res) => {
  res.json({ status: 'API Gateway is running' });
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`API Gateway running on port ${PORT}`);
});
