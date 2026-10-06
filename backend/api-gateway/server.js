require('dotenv').config();

const express = require('express');
const cors = require('cors');
const { createProxyMiddleware } = require('http-proxy-middleware');

const app = express();

app.use(cors());

// =====================================================
// SERVICE URLS
// =====================================================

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


// =====================================================
// AUTH SERVICE
// =====================================================

app.use(
  '/api/auth',
  createProxyMiddleware({
    target: AUTH_SERVICE_URL,
    changeOrigin: true,
    pathRewrite: (path, req) => req.originalUrl,
  })
);


// =====================================================
// EDUCATION SERVICE
// =====================================================

app.use(
  '/api/institutes',
  createProxyMiddleware({
    target: EDUCATION_SERVICE_URL,
    changeOrigin: true,
    pathRewrite: (path, req) => req.originalUrl,
  })
);


// =====================================================
// IDENTITY SERVICE
// =====================================================

app.use(
  '/identity',
  createProxyMiddleware({
    target: IDENTITY_SERVICE_URL,
    changeOrigin: true,
    pathRewrite: (path, req) => req.originalUrl,
  })
);


// =====================================================
// GOVERNMENT SERVICE
// =====================================================

app.use(
  '/government',
  createProxyMiddleware({
    target: GOVERNMENT_SERVICE_URL,
    changeOrigin: true,
    pathRewrite: (path, req) => req.originalUrl,
  })
);


// =====================================================
// HEALTH SERVICE
// =====================================================

app.use(
  '/api/health',
  createProxyMiddleware({
    target: HEALTH_SERVICE_URL,
    changeOrigin: true,

    // Frontend sends:
    // /api/health/...

    // Health service expects:
    // /health/...
    pathRewrite: (path, req) => {
      return req.originalUrl.replace(/^\/api\/health/, '/health');
    },

    on: {
      error: (err, req, res) => {
        console.error('Health proxy error:', err.message);
      },
    },
  })
);


// =====================================================
// GATEWAY STATUS
// =====================================================

app.get('/api/gateway/status', (req, res) => {
  res.json({
    status: 'API Gateway is running',
  });
});


// =====================================================
// START GATEWAY
// =====================================================

const PORT = process.env.PORT || 3000;

app.listen(PORT, '0.0.0.0', () => {
  console.log(`API Gateway running on port ${PORT}`);
});