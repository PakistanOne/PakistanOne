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
* **`api_config.dart`**: Holds the base URLs for our API Gateway and microservices. When your module needs to call the backend, construct your URLs using these base constants.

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
2. **Use Providers for State:** Keep your UI (`screens/`) separate from your logic. API calls should happen in `services/`, and the data should be managed by `providers/`.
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
