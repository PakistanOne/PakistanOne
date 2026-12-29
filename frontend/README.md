# PakistanOne Android app

This guide covers running the Flutter app on a connected Android device or building it for a hosted backend.

## Run locally

Install Flutter and the Android SDK, then start the API gateway using the [backend guide](../backend/README.md). From the repository root, run these commands with your Android phone connected and USB debugging enabled. This example uses a gateway on port `3000`.

```sh
cd frontend
flutter pub get
adb reverse tcp:3000 tcp:3000
flutter run --dart-define=API_GATEWAY_URL=http://127.0.0.1:3000
```

## Build for a hosted backend

Replace the example URL with the deployed HTTPS gateway. Use your Android signing configuration and any private Maps and Firebase configuration required by the deployment.

```sh
flutter build apk --release --dart-define=API_GATEWAY_URL=https://your-gateway.example
```

The APK is saved at `build/app/outputs/flutter-apk/app-release.apk`. After installing it, open PakistanOne over Wi-Fi or mobile data.

## Use the app

- Choose **English** or **Urdu** on the sign-in screen. Urdu uses a right-to-left layout.
- Register or sign in with your email, then open a service from the dashboard.
- Open **Profile → E-Identity** to manage your identity profile and documents.

## Find the source

| Directory | Contents |
| --- | --- |
| [lib/features](lib/features) | Service screens and their API integrations |
| [lib/core](lib/core) | Gateway configuration, navigation, themes, and localization |
| [lib/shared](lib/shared) | Widgets and models used across the app |
| [assets](assets) | Images and other bundled resources |
| [android](android) | Android build settings and platform integrations |
