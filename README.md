# PakistanOne

Citizen-services app built with Flutter and independent Node.js/Express services backed by MongoDB.

## Project layout

- `frontend/`: Flutter app, shared UI, and feature modules.
- `backend/api-gateway/`: public entry point for the app.
- `backend/services/`: Auth, Education, Identity, Government, AI, Finance, News, Health, Islamic, and Alerts services.
- [Backend guide](backend/README.md): ports, environment setup, database ownership, and gateway integration.
- [Frontend guide](frontend/README.md): structure, shared components, networking, and device setup.
- [Deployment diagram](docs/deployment-diagram.md): Android app, hosted gateway, backend services, and data storage.

## Current development workflow

Use `alaina` as the shared integration branch. Create your own feature branch from its latest version and open a pull request back to `alaina`. Agree on module requirements and service ports before implementing new features.

Install backend packages with `npm ci` inside each service and the gateway; the root package.json does not install all services. Run `flutter pub get` inside frontend.

Create local environment files using the backend guide and example files. Obtain actual development credentials privately from the project owner.

Run Gateway (3000), Auth (5000), Identity (5002), and Flutter in separate terminals for the sign-in/E-Identity journey. Also run Education (5001), Government (5003), AI (5004), Finance (5008), and News (5009) for their corresponding features. Run Node services from their own directories with `node server.js`; run the AI service with `run.ps1`; run Flutter from frontend with `flutter run`. The backend `npm start` command starts all registered services.

## Current features and verification

Auth includes password login/registration, password recovery endpoints, and Google sign-in. E-Identity supports profiles plus a private Cloudinary-backed Document Vault with reviewed on-device OCR, document consent, retention, and in-app expiry notices. Government includes its isolated catalog, nearby-office lookup, application ownership checks, database-first official-source crawlers with field-level seed fallback, intent-classification assistant, Flutter feature screens, and an Apply journey that prepares an application using Vault references without copying identity data into Government. Other module screens may still contain placeholder content; a screen's presence does not mean its backend is complete.

The recent Android debug build launched on a physical device, Google sign-in was confirmed by the user, and Flutter analysis passed. Identity API cases were exercised against the running gateway/service. These results describe the recent development session, not an automated test suite.

## Files and secrets

Commit source, assets, package manifests, lockfiles, and placeholder-only .env.example files. Keep local .env files, node_modules, caches, builds, and machine-specific settings out of new commits.

Review staged files before committing. Previously tracked environment files remain in older Git history; rotate those credentials.

The production URL in ApiConfig is a configuration value, not evidence of a deployed service.
