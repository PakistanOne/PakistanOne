# Health module handoff

## Build the Android application

Install Flutter and the Android SDK. From the repository root:

```powershell
cd frontend
flutter pub get
flutter build apk --debug --dart-define=API_GATEWAY_URL=http://127.0.0.1:3000
```

APK: `frontend/build/app/outputs/flutter-apk/app-debug.apk`.
For a USB-connected Android phone, enable USB debugging, then use:

```powershell
& "$env:LOCALAPPDATA/Android/Sdk/platform-tools/adb.exe" reverse tcp:3000 tcp:3000
flutter devices
flutter run -d YOUR_ACTUAL_DEVICE_ID --dart-define=API_GATEWAY_URL=http://127.0.0.1:3000
```

Replace YOUR_ACTUAL_DEVICE_ID with the ID printed by flutter devices. Keep the backend running and USB connected. For Wi-Fi use the computer's LAN IP instead of 127.0.0.1 and allow port 3000 through its firewall. A released APK needs a reachable hosted backend; localhost alone will not work on another person's phone.

## Backend

In each of `backend/api-gateway`, `backend/services/auth-service` and `backend/services/health-service`, run `npm ci`. Copy `.env.example` to `.env` if no local .env exists and configure it locally. Supply the authorized MongoDB connections, authentication JWT secret and Google client ID. Health Assistant uses the backend-only GEMINI_API_KEY; an API key is not required merely to compile Flutter. Set GEMINI_MODEL to the model enabled for that key (the tested local setup used gemini-2.5-flash). Keys and database passwords are intentionally excluded from Git.

Start each service in its own terminal with `node server.js`. Auth uses port 5000, health 5005 and gateway 3000. Start other module services as described in the existing project guides when testing those modules. The auth and health backend must remain running for login and health data.

## Saved public health data

Crawlers remain the main data source. With the same existing MongoDB database, the saved image/contact/location data is already present. For another database, run the existing crawlers first, then from `backend/services/health-service`:

```powershell
node scripts/applyVerifiedFacilityPatches.js --apply
node scripts/applyVerifiedMedicineImages.js --apply
node scripts/applyHealthFacilitySupplements.js
node scripts/applyHealthFacilitySupplements.js --apply
```

The last script previews first, matches stable IDs, restores approved facility images and fills only missing contacts/coordinates. It does not insert duplicate facilities or overwrite existing contacts/coordinates. No authentication records or patient information are exported.

## Validation and limitations

```powershell
# health-service directory
npm test
# frontend directory
flutter test
```

Maps use free OpenStreetMap tiles; external address search/directions open Google Maps without a paid key. Some clinics still lack published exact coordinates, phone numbers or emails. Those records retain address search; distance needs coordinates and phone location permission. Missing contacts are displayed explicitly. Dialer/composer opening does not establish that a clinic answers or an email is delivered. Some user-selected clinic photos show different doctors or cities; image assignment is not verification of contact data. Generated hospital illustrations are illustrative.

The four draw.io files are in docs/health-diagrams and are documentation only, separate from application code.
