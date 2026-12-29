# PakistanOne backend guide

This guide describes the maintenance and deployment application. See the [deployment guide](../DEPLOYMENT.md) for Docker configuration and administrator setup. For the class-based university submission, see the [assessment branch](https://github.com/PakistanOne/PakistanOne/tree/fyp100%25).

## Current services

| Component | Default port | Public gateway prefix |
| --- | --- | --- |
| API Gateway | 3000 | — |
| Auth service | 5000 | /api/auth |
| Education service | 5001 | /api/institutes |
| Identity service | 5002 | /identity |
| Government service | 5003 | /government |
| AI service (FastAPI) | 5004 | Internal `/classify` only |
| Health service | 5005 | /api/health |
| Islamic service | 5006 | /api/islamic |
| Alerts service | 5007 | /api/alerts |
| Finance service | 5008 | /api/finance and /api/auth/finance |
| News service | 5009 | /api/news/nearby |

Environment variables can override these defaults. Agree on an unused port for each new service; do not reuse an existing assignment.

Flutter calls the gateway. The gateway forwards each module to its service. For example, it maps the public `/api/health` prefix to `/health` in Health.

## Structure and naming

Existing Auth and Education code lives under each service's `src/`. Identity uses the following layout, which is the template for new services; do not move existing services simply to make their paths identical.

```text
backend/
  api-gateway/
    server.js
    package.json
  services/
    <module>-service/
      config/db.js
      models/
      repositories/
      services/
      controllers/
      middleware/
      routes/
      server.js
      package.json
      package-lock.json
      .env.example
      .gitignore
```

Use CommonJS and the existing Express conventions. Service folders use kebab-case, JavaScript functions and controller/service/repository files use camelCase, and model classes use PascalCase.

Follow routes → controllers → services → repositories → models. Keep HTTP handling in controllers, business rules in services, and database access in repositories. Add only the files and dependencies required by the feature. Connect to MongoDB before listening.

## MongoDB ownership

A teammate does not need a separate Atlas account or cluster. The owner's existing Atlas cluster can host separate databases for different services.

Each service has its own MONGO_URI and connection, selecting its assigned database. Confirm the actual database names with the owner; examples are placeholders. Prefer a dedicated database user with only the access needed for development. Atlas website access is separate from database-user credentials.

Do not import another service's models, use cross-service populate, or read its collections directly. Use HTTP APIs for cross-service data.

## Environment setup

Copy the .env.example in each service/gateway to a local .env and fill in real values privately. Never commit those values.

- Gateway: PORT, AUTH_SERVICE_URL, EDUCATION_SERVICE_URL, IDENTITY_SERVICE_URL, GOVERNMENT_SERVICE_URL, ALERTS_SERVICE_URL, HEALTH_SERVICE_URL, ISLAMIC_SERVICE_URL, FINANCE_SERVICE_URL, NEWS_SERVICE_URL.
- Islamic: set `AUTH_SERVICE_URL` to the Auth service's internal address for mosque moderation. It defaults to `http://localhost:5000` for a same-host setup.
- Auth: PORT, MONGO_URI, JWT_SECRET, NODE_ENV, GOOGLE_CLIENT_ID.
- Education: PORT, MONGO_URI.
- Identity: PORT, MONGO_URI, JWT_SECRET, NODE_ENV, AUTH_SERVICE_URL, Cloudinary credentials, DOCUMENT_RETENTION_DAYS, and DOCUMENT_EXTENSION_DAYS.
- Alerts: set `PORT`, `MONGO_URI`, `AUTH_SERVICE_URL`, and `IDENTITY_SERVICE_URL`. See the [Alerts routes](services/alerts-service/src/routes/alertsRoutes.js) for the API.
- Government: PORT, MONGO_URI, JWT_SECRET, NODE_ENV, AI_SERVICE_URL, IDENTITY_SERVICE_URL, AI_CONFIDENCE_THRESHOLD, and optional GOVERNMENT_CRAWL_CRON.

The AI service has no database or `.env` requirement in v1. Run `setup.ps1` once on a new machine, then use `run.ps1`. It is only called privately by Government through `AI_SERVICE_URL`; do not expose port 5004 through the gateway.

Protected services must use the same development JWT_SECRET as Auth. GOOGLE_CLIENT_ID must match the web/server client ID used by Flutter GoogleAuthService. Do not generate a different JWT secret per service in this current design.

The service directories are independent npm projects. Run `npm ci` in each one you use and in api-gateway. Do not rely on previously tracked node_modules or a root npm install.

The current database connection helpers set public DNS servers. If connection fails, check DNS, credentials, network access, and Atlas connectivity; DNS overrides do not fix every connection error.

### Admin queues

The admin panel reads service suggestions through Auth and pending mosque submissions through Islamic. New mosque submissions stay off the public map until an admin verifies them. Existing active mosques remain visible. Islamic checks the admin's current role with Auth before listing or reviewing submissions. Deploy Auth, Islamic, and Alerts together for the updated admin panel.

## Start locally

For local development on the laptop, use `npm start` from `backend`. The launcher starts the gateway, all nine Node services, and the Python classifier. Flutter uses one gateway at `http://127.0.0.1:3000` on the laptop. If another backend already owns that port or a service port, stop it before starting this launcher. All users use the same sign-in screen. The Auth account's role determines which screen opens after sign-in.

Install the locked dependencies with `npm ci` inside `api-gateway` and each Node service. Set up the AI service's Python virtual environment with its locked requirements. Start local MongoDB on port `27018`, or put the path of a portable `mongod.exe` in `LOCAL_MONGOD` in a private `backend/.env.local` file to let the launcher start it. The launcher creates development databases. Optional `LOCAL_AI_PYTHON` points to an existing compatible Python environment. Set a private `LOCAL_JWT_SECRET` if you want test sessions to survive a backend restart.

```powershell
Set-Location backend
npm start
```

After startup reports all 11 components listening, connect the Android phone and run these commands from `frontend`:

```powershell
adb reverse tcp:3000 tcp:3000
flutter run
```

Weather uses the same gateway. Set `WEATHER_API_KEY` privately in `backend/.env.local` or the gateway environment to use OpenWeatherMap. Without a key, the non-commercial university app uses [Open-Meteo](https://open-meteo.com/en/docs). For a commercial deployment, configure the OpenWeatherMap key. The phone supplies location through its device location permission.

To start individual components, open one terminal per component and use the relevant directory:

```powershell
cd backend/api-gateway
node server.js
```

```powershell
cd backend/services/auth-service
node server.js
```

```powershell
cd backend/services/identity-service
node server.js
```

For Education, use a fourth backend terminal:

```powershell
cd backend/services/education-service
node server.js
```

For Government, use another terminal:

```powershell
cd backend/services/government-service
npm run seed:offices
npm run seed
node server.js
```

Seed commands are needed only when the selected Government database is empty or deliberately reset; they upsert the catalog and local demo offices.

For AI, use another terminal:

```powershell
cd backend/services/ai-service
.\setup.ps1 # first machine setup only
.\run.ps1
```

Then run Flutter from frontend in another terminal. Gateway + Auth + Identity + Flutter is four terminals; adding Education, Government, and AI makes seven.

## Register a new service

Choose the module name and port with the team. Add a service URL environment variable and an additive gateway registration:

```javascript
const MODULE_SERVICE_URL = process.env.MODULE_SERVICE_URL;
app.use('/api/<module>', createProxyMiddleware({
  target: MODULE_SERVICE_URL,
  changeOrigin: true,
  pathRewrite: (path, req) => req.originalUrl,
}));
```

Replace the placeholders and configure the URL before starting. Mount the matching /api/<module> prefix in the service. Preserve existing routes. Avoid adding gateway body parsing that consumes proxied request bodies.

## Authentication and E-Identity

Protected requests carry `Authorization: Bearer <token>`. Auth JWTs identify the user through decoded.id. Identity maps that to req.user.userId. Derive ownership from the verified token, never a userId supplied in a public request body.

Public Identity routes, reached through port 3000:
- POST /identity/profile
- GET /identity/profile
- PATCH /identity/profile
- GET /identity/documents
- POST /identity/documents (multipart images/PDFs, maximum two files and 10 MB per file)
- POST /identity/documents/consent
- POST /identity/documents/:id/extend
- DELETE /identity/documents/:id
- GET /identity/notifications
- PATCH /identity/notifications/:id/read

Internal Identity route, reached directly on port 5002:
- GET /internal/identity/:userId
- POST /internal/identity/:userId/documents/validate

The internal route requires a forwarded JWT and rejects a different userId with 403. It returns only fullName, cnic, dateOfBirth, phone, address, and city. It is not registered in the gateway. A route being named internal is not a substitute for deployment network restrictions.

### Document Vault and application preparation

Identity owns all document files and extracted identity data. Files are uploaded as authenticated Cloudinary assets; MongoDB stores their private Cloudinary identifiers and metadata. Government stores only document references plus the user's short-lived consent ID, never the CNIC image or extracted CNIC fields.

CNIC remains in E-Identity until the user deletes it. Other documents receive a 30-day retention date. A daily Identity job creates a warning during the final seven days; the user can keep the document for another 90 days. Expired, unused documents are removed from Cloudinary and MongoDB. The current notification inbox is inside the Document Vault. Background phone push notifications will require a later Firebase Cloud Messaging setup.

The Flutter Apply flow checks eligibility, gathers required Vault documents, records explicit consent, collects only non-identity application answers, and calls `POST /government/applications/prepare`. The resulting status is `Application Prepared`; it must not be presented as submitted to a real authority. Existing simulated submission APIs remain for compatibility and tests.

Cloudinary is required only for actual file upload/deletion. Create one private development Cloudinary account, copy Cloud name, API key, and API secret into Identity's local `.env`, and never commit them. Restart Identity after changing `.env`.

## Verification and collaboration

Use PakistanOne_Identity.postman_collection.json in the repository root. Supply baseUrl, internalUrl, jwtToken, and userId locally. Test create, duplicate (409), read, update plus a follow-up read, internal matching/mismatching users, and missing/malformed tokens. The collection creates or modifies profile data; use development test accounts.

verify-internal.js is a development proof-of-concept that signs test JWTs and writes a sample profile; it requires the configured secret. Do not run it against production data.

Before connecting a new frontend feature, verify its backend through the gateway. Test authentication, ownership, persistence, and relevant errors. Report what was actually tested. Do not log tokens, passwords, or OTPs.

Work on a feature branch from origin/alaina and open a pull request into alaina. Coordinate edits to shared gateway/configuration files.

## Government and AI verification

The Government service owns the `pakistanone_government` database and never shares models or collections with other services. Its public routes are forwarded only through `/government` at the gateway. Catalog browsing and assistant query are public; application submission and tracking require the Auth-issued JWT and enforce ownership.

Exercise Government application requests through the gateway. The [Government route tests](services/government-service/tests/applications.test.js) cover protected application routes. All crawlers persist validated data to MongoDB before it is served; the app request path never fetches a government website.

`GovernmentService` remains the verified seed baseline. `GovernmentServiceSnapshot` stores field-level official-source values with independent 30-day expiry metadata, and `CrawlerRun` stores source health without exposing crawler errors to Flutter. The catalog overlays only fresh validated fields and otherwise returns the corresponding seed field.

Run every configured official source manually with `npm run crawl:all` from `government-service`. The daily scheduler uses `GOVERNMENT_CRAWL_CRON` (default `0 3 * * *`, Asia/Karachi) and runs sources sequentially. A page must expose at least one substantive, validated service field; merely reaching an official URL is not enough to label a service as crawler-backed. The current adapters cover DGIP, NADRA/PakID, KP Right to Public Services, KP Local Government, KP e-Domicile, FBR IRIS and HEC. CAPTCHA/login-only, unreachable, changed or insufficiently structured pages fail safely and continue serving seed data.
