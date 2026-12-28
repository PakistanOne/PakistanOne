# PakistanOne Frontend Architecture & Contribution Guide

Welcome to the **PakistanOne** frontend repository! Because we are building a massive application that contains multiple isolated modules (Education, Government, Health, Daily Life, etc.) managed by different team members, it is **critical** that we maintain a clean, organized, and standardized codebase.

We use a **Feature-First Architecture**. This document outlines the golden rules for contributing to the app. **Please read this entirely before writing your first line of code.**

---

## 1. Directory Structure Overview

Our `lib/` folder is divided into three main pillars:

```text
lib/
├── core/         # Global App Configurations (DO NOT REPLICATE)
├── shared/       # Reusable Widgets & Models (USE THESE)
└── features/     # Feature Modules (WHERE YOU WILL WORK)
```

---

## 2. The Core Directory (`lib/core/`)
The `core` directory is the DNA of the application. Everything in here is defined **once** and used globally across all modules.

### 🎨 `core/theme/`
Contains the visual identity of the app.
* **`app_colors.dart`**: Stores every color used in the app (e.g., our dark green theme). 
  * ❌ **DON'T:** Use `Colors.green` or hardcode hex codes `Color(0xFF...)` in your screens.
  * ✅ **DO:** Use `AppColors.primaryGreen` or `AppColors.backgroundLight`.
* **`app_theme.dart`**: Contains the global `ThemeData`. 
  * ✅ **DO:** Use `Theme.of(context).textTheme.bodyMedium` for text styling.

### 🛣️ `core/routing/`
Manages navigation.
* **`route_names.dart`**: String constants for route names.
* **`app_routes.dart`**: The actual page routing logic and transitions.
  * ❌ **DON'T:** Navigate using hardcoded strings `Navigator.pushNamed(context, '/my-page')`.
  * ✅ **DO:** Register your route in `RouteNames` and use `Navigator.pushNamed(context, RouteNames.myPage)`.

### 🌐 `core/network/`
* **`api_config.dart`**: Holds the API Gateway addresses. Flutter calls the gateway rather than individual service ports. `baseUrl` includes `/api`; `gatewayUrl` does not. Auth uses `baseUrl + '/auth/...'`; Identity uses `gatewayUrl + '/identity/profile'`. Avoid adding `/api` twice.

### 🛠️ `core/utils/`
* Helpers like `SnackbarUtil` and `SecureStorageUtil`.
  * ✅ **DO:** Use `SnackbarUtil.showSuccess(context, "Saved!")` instead of writing raw `ScaffoldMessenger` code.

---

## 3. The Shared Directory (`lib/shared/`)
This directory contains UI components and data models that are shared across **multiple different modules**. 

If a UI element is going to be used in both the Education module and the Government module, it goes here.

### 🧩 `shared/widgets/`
* Contains widgets like `PrimaryButton`, `CustomTextField`, `EmptyState`, `LoadingIndicator`.
* ❌ **DON'T:** Create your own custom submit button from scratch inside your module.
* ✅ **DO:** Import `PrimaryButton` and reuse it. This ensures all buttons in the app look identical.

### 📦 `shared/models/`
* Contains global data models like `UserModel` which is required across the whole app.

---

## 4. The Features Directory (`lib/features/`)
This is where **you** will work. Every major section of the app gets its own isolated folder.

When you are assigned a new module (e.g., `government`), you must create a folder inside `features/` structured exactly like this:

```text
lib/features/government/
├── models/         # Data classes specific ONLY to government APIs
├── providers/      # State management (ChangeNotifier) specific ONLY to government
├── screens/        # UI pages (e.g., GovernmentHomeScreen)
├── services/       # API call logic communicating with the government microservice
└── widgets/        # UI components that are ONLY used within the government module
```

### 🚨 Rules for Feature Modules:
1. **Total Isolation:** Your feature (e.g., `government`) should **NEVER** import a file from another feature (e.g., `education`). If two features need the same file, that file belongs in `lib/shared/`.
2. **Use Providers for State:** Keep your UI (`screens/`) separate from your logic. API calls should happen in `services/`, and feature state should be managed by `providers/` as needed. The current minimal E-Identity implementation keeps screen state locally; this is an existing implementation detail, not a requirement to duplicate it in every module.
3. **Local Widgets:** If you have a highly specific widget (like a `PassportApplicationCard`), it belongs in `features/government/widgets/`, NOT in `shared/widgets/`.

---

## 5. Summary Checklist Before You PR
Before you commit and push your code, ask yourself:
- [ ] Did I use `AppColors` instead of hardcoding a color?
- [ ] Did I use `Theme.of(context).textTheme` instead of hardcoding font sizes?
- [ ] Did I reuse buttons/inputs from `shared/widgets/` instead of building my own?
- [ ] Did I register my routes in `core/routing/`?
- [ ] Is my logic separated into `services/` and `providers/` instead of being stuffed inside my `screens/`?

If yes, you're good to go! Happy coding! 🚀

## 6. Local setup and running

Start the configured backend from the [backend guide](../backend/README.md). From `frontend`, run `flutter pub get`. For an Android phone connected over USB, assuming the gateway is on the computer's port `3000`:

```sh
adb reverse tcp:3000 tcp:3000
flutter run --dart-define=API_GATEWAY_URL=http://127.0.0.1:3000
```

Set `API_GATEWAY_URL` explicitly when targeting a different gateway. Run `flutter analyze` and `flutter test` from `frontend`.

### Language support

Select English or Urdu from the sign-in language menu. Urdu uses a right-to-left layout. The translation catalogue is under [lib/core/localization](lib/core/localization). Profile's older Language panel still contains its placeholder text in this assessment snapshot.

## 7. Current integrations

- Auth uses the existing AuthProvider and SecureStorageUtil for session state and JWT storage.
- Google sign-in obtains an ID token and sends it to `/api/auth/google`; Auth verifies it and returns the application's JWT. The server client ID in GoogleAuthService must match Auth's GOOGLE_CLIENT_ID. A different Android package/signing setup may require corresponding Google OAuth configuration.
- E-Identity lives in `features/e_identity/` with models, services, and screens. Open it through Profile → E-Identity. It supports create, view, and edit. It calls the gateway's `/identity/profile` routes with the existing JWT.
- Government lives in `features/government/`, with its own models, service client, screens, and widgets. It communicates only through the gateway's `/government` prefix, uses the existing visual language, and does not import Education feature files. Its assistant depends on the Government and AI backend services being started.
- Existing placeholder module screens are not proof that their backend integrations are complete. Confirm the module requirements before implementing features.

Use snake_case Dart filenames, PascalCase classes, and camelCase variables/methods. Register navigation centrally, reuse shared UI, and preserve existing assets.

## 8. Assets, verification, and Git

The logo and dashboard artwork are stored in `assets/images/` and `assets/images/dashboard/` and declared in pubspec.yaml. Commit actual images together with their references. Empty directories or .gitkeep files do not restore missing images. The Google button currently has a text fallback if google_logo.png is absent.

Keep pubspec.yaml and pubspec.lock in Git. Do not commit generated caches, build output, local SDK paths, or secrets. Some generated files are still tracked from earlier commits; inspect the staged changes rather than assuming ignore rules exclude everything.

Run Flutter analysis, the available tests, and the affected user journey before making a change. Use `flutter build apk --debug` to verify an Android debug build.

Government images are bundled under `assets/images/government/` and must remain declared in `pubspec.yaml`.
