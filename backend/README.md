# PakistanOne backend guide

## Current services

| Component | Default port | Public gateway prefix |
| --- | --- | --- |
| API Gateway | 3000 | — |
| Auth service | 5000 | /api/auth |
| Education service | 5001 | /api/institutes |
| Identity service | 5002 | /identity |
| Government service | 5003 | /government |
| AI service (FastAPI) | 5004 | Internal `/classify` only |

Environment variables can override these defaults. Agree on an unused port for each new service; do not reuse an existing assignment.

Flutter calls the gateway. The gateway preserves the original request URL when forwarding it, so each service mounts the same prefix.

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

- Gateway: PORT, AUTH_SERVICE_URL, EDUCATION_SERVICE_URL, IDENTITY_SERVICE_URL, GOVERNMENT_SERVICE_URL.
- Auth: PORT, MONGO_URI, JWT_SECRET, NODE_ENV, GOOGLE_CLIENT_ID.
- Education: PORT, MONGO_URI.
- Identity: PORT, MONGO_URI, JWT_SECRET, NODE_ENV.
- Government: PORT, MONGO_URI, JWT_SECRET, NODE_ENV, AI_SERVICE_URL, AI_CONFIDENCE_THRESHOLD, and optional DGIP_CRAWL_CRON.

The AI service has no database or `.env` requirement in v1. Run `setup.ps1` once on a new machine, then use `run.ps1`. It is only called privately by Government through `AI_SERVICE_URL`; do not expose port 5004 through the gateway.

Protected services must use the same development JWT_SECRET as Auth. GOOGLE_CLIENT_ID must match the web/server client ID used by Flutter GoogleAuthService. Do not generate a different JWT secret per service in this current design.

The service directories are independent npm projects. Run `npm ci` in each one you use and in api-gateway. Do not rely on previously tracked node_modules or a root npm install.

The current database connection helpers set public DNS servers. If connection fails, check DNS, credentials, network access, and Atlas connectivity; DNS overrides do not fix every connection error.

## Start locally

Open one terminal for each component. From the repository root, use the relevant directory:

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

Internal Identity route, reached directly on port 5002:
- GET /internal/identity/:userId

The internal route requires a forwarded JWT and rejects a different userId with 403. It returns only fullName, cnic, dateOfBirth, phone, address, and city. It is not registered in the gateway. A route being named internal is not a substitute for deployment network restrictions.

## Verification and collaboration

Use PakistanOne_Identity.postman_collection.json in the repository root. Supply baseUrl, internalUrl, jwtToken, and userId locally. Test create, duplicate (409), read, update plus a follow-up read, internal matching/mismatching users, and missing/malformed tokens. The collection creates or modifies profile data; use development test accounts.

verify-internal.js is a development proof-of-concept that signs test JWTs and writes a sample profile; it requires the configured secret. Do not run it against production data.

Before connecting a new frontend feature, verify its backend through the gateway. Test authentication, ownership, persistence, and relevant errors. Report what was actually tested. Do not log tokens, passwords, or OTPs.

Work on a feature branch from origin/alaina and open a pull request into alaina. Coordinate edits to shared gateway/configuration files.

## Government and AI verification

The Government service owns the `pakistanone_government` database and never shares models or collections with other services. Its public routes are forwarded only through `/government` at the gateway. Catalog browsing and assistant query are public; application submission and tracking require the Auth-issued JWT and enforce ownership.

Use `PakistanOne_Government.postman_collection.json` through the gateway for the acceptance cases. See [Government Postman guide](../docs/government-postman.md) for the required test setup. The DGIP crawler persists data to MongoDB before it is served; it never fetches a government website during an app request.
