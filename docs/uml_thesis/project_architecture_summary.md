# Project architecture summary

PakistanOne is a Flutter/Dart citizen-services mobile app. Its Node.js/Express API gateway proxies auth/finance, government, e-identity, education, health, alerts and Islamic services; it fetches local news itself. MongoDB/Mongoose stores domain records. A Python/scikit-learn classifier supports government intent matching; education has a separate AI service. The backend combines JavaScript classes (government application/provider and crawlers) with predominantly function-based controllers/services and generated Mongoose model constructors. Authentication checks may call the auth service over HTTP. Cross-service IDs are logical identifiers, not shared in-process object references.

Main entry points: `frontend/lib/main.dart`, `backend/api-gateway/server.js`, each service's `server.js` or `src/server.js`, and `backend/services/ai-service/app.py`. Source of truth is the current local working tree.
