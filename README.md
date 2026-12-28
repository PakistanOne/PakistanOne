# PakistanOne | FYP 100%

This is the academic submission branch for university assessment. PakistanOne combines a Flutter citizen-services app, a Node.js API gateway and backend services, MongoDB storage, and a Python intent classifier.

## What to review

- The class-based backend refactor is in [commit 284819c](https://github.com/alainaimran/PakistanOne/commit/284819c). It covers **Alerts and Safety, Education, E-Identity, Health, and Islamic Services**. Look in [backend/services](backend/services) for the implementation.
- The English and Urdu localization work is in [commit 69210a0](https://github.com/alainaimran/PakistanOne/commit/69210a0). The branch includes the language selector at sign-in, right-to-left layout, and the translation catalogue.
- Use the [backend guide](backend/README.md), [Flutter guide](frontend/README.md), [backend class diagram](docs/backend-class-diagram.md), and [deployment diagram](docs/deployment-diagram.md) for the code walkthrough.

## Run a local review

Clone the repository and check out the assessment branch.

```sh
git clone --branch 'fyp100%' https://github.com/alainaimran/PakistanOne.git
```

Follow the backend guide to install the service dependencies and configure a private local database. Follow the Flutter guide to run on a connected phone. The [main branch](https://github.com/alainaimran/PakistanOne/tree/main) contains the maintenance and deployment version.
