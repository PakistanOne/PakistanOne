require('dotenv').config();

const express = require('express');
const cors = require('cors');
const { createProxyMiddleware } = require('http-proxy-middleware');

const app = express();

app.use(cors());

// Proxied routes leave request bodies intact for the downstream services.

const AUTH_SERVICE_URL =
  process.env.AUTH_SERVICE_URL || 'http://localhost:5000';

const EDUCATION_SERVICE_URL =
  process.env.EDUCATION_SERVICE_URL || 'http://localhost:5001';

const IDENTITY_SERVICE_URL =
  process.env.IDENTITY_SERVICE_URL || 'http://localhost:5002';

const GOVERNMENT_SERVICE_URL =
  process.env.GOVERNMENT_SERVICE_URL || 'http://localhost:5003';

const HEALTH_SERVICE_URL =
  process.env.HEALTH_SERVICE_URL || 'http://localhost:5005';

// Islamic Service
const ISLAMIC_SERVICE_URL =
  process.env.ISLAMIC_SERVICE_URL || 'http://localhost:5006';
const ALERTS_SERVICE_URL =
  process.env.ALERTS_SERVICE_URL || 'http://localhost:5007';
const FINANCE_SERVICE_URL =
  process.env.FINANCE_SERVICE_URL || 'http://localhost:5008';
const NEWS_SERVICE_URL =
  process.env.NEWS_SERVICE_URL || 'http://localhost:5009';

app.use('/api/news', createProxyMiddleware({
  target: NEWS_SERVICE_URL,
  changeOrigin: true,
  pathRewrite: (_path, req) => req.originalUrl,
  on: {
    error: (_error, _req, res) => {
      if (res.headersSent) return;
      res.writeHead(503, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({
        code: 'NEWS_SERVICE_UNAVAILABLE',
        message: 'Local news sources could not be reached.',
      }));
    },
  },
}));

app.use('/api/finance', createProxyMiddleware({
  target: FINANCE_SERVICE_URL,
  changeOrigin: true,
  pathRewrite: (_path, req) => req.originalUrl,
}));

// Backward-compatible alias for mobile builds that used Auth's old finance path.
app.use('/api/auth/finance', createProxyMiddleware({
  target: FINANCE_SERVICE_URL,
  changeOrigin: true,
  pathRewrite: (_path, req) => req.originalUrl,
}));

// ======================================================
// Proxy /api/auth to Auth Service
// ======================================================
app.use('/api/auth', createProxyMiddleware({
  target: AUTH_SERVICE_URL,
  changeOrigin: true,
  pathRewrite: (path, req) => req.originalUrl,
}));


// ======================================================
// Proxy /api/institutes to Education Service
// ======================================================
app.use('/api/institutes', createProxyMiddleware({
  target: EDUCATION_SERVICE_URL,
  changeOrigin: true,
  pathRewrite: (path, req) => req.originalUrl,
}));


// ======================================================
// Proxy /api/education to Education Service
// Used by the Education AI assistant
// ======================================================
app.use('/api/education', createProxyMiddleware({
  target: EDUCATION_SERVICE_URL,
  changeOrigin: true,
  pathRewrite: (path, req) => req.originalUrl,
}));


// ======================================================
// Proxy /identity to Identity Service
// ======================================================
app.use('/identity', createProxyMiddleware({
  target: IDENTITY_SERVICE_URL,
  changeOrigin: true,
  pathRewrite: (path, req) => req.originalUrl,
}));


// ======================================================
// Proxy /government to Government Service
// ======================================================
app.use('/government', createProxyMiddleware({
  target: GOVERNMENT_SERVICE_URL,
  changeOrigin: true,
  pathRewrite: (path, req) => req.originalUrl,
}));

// Health service uses /health/... internally while the mobile app uses the
// consistent gateway route /api/health/....
app.use('/api/health', createProxyMiddleware({
  target: HEALTH_SERVICE_URL,
  changeOrigin: true,
  pathRewrite: (_path, req) =>
    req.originalUrl.replace(/^\/api\/health/, '/health'),
  on: {
    error: (_error, _req, res) => {
      if (res.headersSent) return;
      res.writeHead(503, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({
        success: false,
        message: 'Health services are temporarily unavailable.',
      }));
    },
  },
}));


// ======================================================
// Proxy /api/islamic to Islamic Service
//
// Examples:
//
// Gateway:
// http://localhost:3000/api/islamic/prayer-times
//
// becomes:
//
// Islamic Service:
// http://localhost:5006/api/islamic/prayer-times
//
// The same applies to:
// - Asma-ul-Husna
// - Prophet Names
// - Azkar
// - Qibla
// - Mosques
// - Mosque Managers
// - Jamaat Timings
// - Manager Ratings
// ======================================================
app.use('/api/islamic', createProxyMiddleware({
  target: ISLAMIC_SERVICE_URL,
  changeOrigin: true,
  pathRewrite: (path, req) => req.originalUrl,
  on: {
    error: (_error, _req, res) => {
      if (res.headersSent) return;
      res.writeHead(503, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({
        success: false,
        message: 'Islamic services are temporarily unavailable.',
      }));
    },
  },
}));


// ======================================================
// Health check
// ======================================================
app.get('/api/gateway/status', (req, res) => {
  res.json({
    status: 'API Gateway is running',
  });
});

app.use('/api/alerts', createProxyMiddleware({
  target: ALERTS_SERVICE_URL,
  changeOrigin: true,
  pathRewrite: (_path, req) => req.originalUrl,
  on: {
    error: (_error, _req, res) => {
      if (res.headersSent) return;
      res.writeHead(503, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({
        success: false,
        code: 'ALERTS_UNAVAILABLE',
        message: 'Alerts & Safety is temporarily unavailable.',
      }));
    },
  },
}));


const PORT = process.env.PORT || 3000;

if (require.main === module) {
  app.listen(PORT, () => console.log(`API Gateway running on port ${PORT}`));
}

module.exports = app;
