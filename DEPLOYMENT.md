# PakistanOne deployment

The Flutter client calls the Node API gateway. Compose runs the gateway and ten internal services. MongoDB Atlas stores service data, Cloudinary stores authorized uploads, Firebase delivers Android pushes, and the Python AI service loads its model artifacts from the image.

```mermaid
flowchart LR
  Android[Android APK] -->|HTTPS| Proxy[KPITB reverse proxy]
  subgraph Docker[Docker Compose]
    Gateway[API gateway]
    Core[Auth, Identity, and Alerts]
    Modules[Islamic, Education, Health, Government, Finance, and News]
    AI[AI service]
    Gateway --> Core
    Gateway --> Modules
    Gateway --> AI
  end
  Proxy --> Gateway
  Core --> Mongo[(MongoDB Atlas)]
  Modules --> Mongo
  Core --> Media[Cloudinary]
  Core --> Push[Firebase Cloud Messaging]
  Push --> Android
```

## Prerequisites and configuration

- Use Docker Engine with the Compose plugin and a production HTTPS reverse proxy for `pakistanone.kpitb.online`.
- From `backend`, create each service’s private `.env` from its example or the existing deployment configuration. Give each service its intended database and keep the Auth JWT secret consistent wherever the app verifies Auth tokens.
- Keep MongoDB Atlas access limited to the appropriate server addresses and databases. Confirm that Finance points to the database holding the existing finance records before enabling its standalone route. Set a distinct database and credentials for local integration testing.
- Configure Google sign-in, SMTP, and Cloudinary on the services that use them. Auth uses `GOOGLE_CLIENT_ID` and `EMAIL_HOST`, `EMAIL_PORT`, `EMAIL_USER`, and `EMAIL_PASS`. Password recovery is unavailable without SMTP credentials. Leave secrets outside Git and Docker build contexts.
- Put the Firebase service account JSON in `backend/secrets/firebase-service-account.json` or set `FIREBASE_SERVICE_ACCOUNT_FILE` to a private path. Compose mounts it read-only. Use a separate Firebase project for notification testing. Android uses the matching local Firebase app configuration. Keep `google-services.json` and `android/firebase-alerts.properties` private. The current Gradle build reads `android/firebase-alerts.properties` for Android Firebase resources.
- Set `WEATHER_API_KEY` in the private Compose environment for OpenWeatherMap. Non-commercial deployments can leave the key unset to use the Open-Meteo fallback.
- Compose supplies internal URLs, including Islamic and Alerts to Auth, and Government to Identity and AI. Without standalone Finance and News URLs, the gateway keeps its existing Auth finance and inline news routes.

## Compose

Run from the repository root after provisioning the local configuration files:

```sh
docker compose -f backend/docker-compose.yml config --quiet
docker compose -f backend/docker-compose.yml build
docker compose -f backend/docker-compose.yml up -d
docker compose -f backend/docker-compose.yml ps
docker compose -f backend/docker-compose.yml logs --tail=80
curl --fail http://127.0.0.1:3000/api/gateway/status
```

Only the gateway publishes a host port. The default bind address is loopback. If the HTTPS proxy runs in a separate container, connect it to the gateway’s Docker network or explicitly configure the correct private bind address. Do not publish individual services publicly.

## Updating or rolling back

Record the running commit and images and take a MongoDB backup before an update. Review the target commit, rebuild the services that changed, and bring them up using the existing private configuration. Confirm gateway health, then verify admin sign-in, alert visibility, a synthetic blood request, and mosque review using test accounts. Avoid sending notification tests to real users.

For Alerts & Safety verification, use two disposable citizen accounts and one admin against the same isolated database and gateway. Confirm that a citizen’s published alert appears in Manage alerts and that Pending review contains only items already awaiting review. Verify that a second citizen can see the alert where the original visibility rules allow it. Check that both notification switch settings persist after reopening Alerts Settings. Verify that an author can delete their own post from My Activity and that a different citizen cannot delete it. After deletion by the author or admin, reload both sessions and check that the alert is absent from lists, search and its former detail URL. For admin moderation, also test with a user report and a blood request. Test with Firebase delivery disabled or a dedicated test Firebase project.

For an existing Compose project, use its current project name and run from a clean checkout of the approved revision. Keep the existing Atlas database configuration and HTTPS proxy. On Linux, replace `pakistanone` below if the existing deployment uses a different project name.

```sh
git rev-parse HEAD
docker compose -p pakistanone -f backend/docker-compose.yml config --quiet
docker compose -p pakistanone -f backend/docker-compose.yml up -d --build
docker compose -p pakistanone -f backend/docker-compose.yml ps
curl --fail https://pakistanone.kpitb.online/api/gateway/status
```

If the deployment builds images in CI, tag each image with the source commit. Record the deployed commit and image digests so they can be compared to the APK’s API version and used for rollback.

To roll back, redeploy the previous images or rebuild the recorded previous commit with the same private configuration. Preserve databases and volumes. Restoring a database backup is a separate operation that requires approval.

## Administrator account

An administrator account is stored in the Auth MongoDB database and survives image rebuilds while Auth uses the same database. To provision a dedicated production administrator once, the operator can run the following from the repository root in Bash. Use a real email address and a fresh password shared through a private channel.

```bash
read -rp 'Administrator email: ' admin_email
read -rsp 'Administrator password: ' admin_password
printf '\n'
printf '%s\n' "$admin_password" | docker compose -p pakistanone -f backend/docker-compose.yml exec -T auth-service node scripts/provision-admin.js "$admin_email"
unset admin_password admin_email
```

The command reads the password on standard input and stores a bcrypt hash. Running it again with the same credentials verifies the existing admin. It refuses to elevate an existing citizen account or replace an existing password. Use Auth password recovery for an existing account with an accessible mailbox.

## Flutter and Android

From `frontend`, run `flutter pub get`. For Android USB testing against the native `npm start` backend:

```sh
adb reverse tcp:3000 tcp:3000
flutter run
```

For the Docker verification stack on port `18030`, use `adb reverse tcp:18030 tcp:18030` and run `flutter run --dart-define=API_GATEWAY_URL=http://127.0.0.1:18030`. Each test stack has its own Auth database. The same test administrator can be provisioned in each isolated database using the Auth helper with `NODE_ENV=test`. Use a private administrator credential for the hosted deployment.

For a hosted APK, use the project's approved release signing configuration:

```sh
flutter build apk --release --dart-define=API_GATEWAY_URL=https://pakistanone.kpitb.online
```

The checked-in Gradle configuration signs release-mode builds with the debug keystore. Use those builds for testing. Configure the existing distribution key before publishing an update. Confirm the package ID and signing fingerprints in the Google Sign-In and Firebase configuration against the APK you intend to distribute.

If weather is enabled, set `WEATHER_API_KEY` privately in the gateway's server environment. The app requests weather through the same gateway. For push testing, verify that the Android build has Firebase resources, Android has granted notification permission, and foreground and cold-start taps open the correct alert or blood request.

## Troubleshooting

- If admin sign-in works but a new list returns 404, confirm the running Alerts, Islamic, and Auth images were rebuilt from the intended commit.
- If a gate returns 401 or 403, verify the account role in the Auth database, sign in again, and check the internal Auth URL and shared JWT configuration.
- If a service cannot start, check its private configuration, Atlas allowlist, and Docker logs. Do not paste connection strings or tokens into reports.
- If Android calls loopback unexpectedly, rebuild with the intended `API_GATEWAY_URL`. If Firebase is unavailable, check that the correct app resources are in the APK and the service account is mounted on Alerts.
