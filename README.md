# PakistanOne

PakistanOne is a Flutter app for citizen services. It calls a Node.js API gateway, which routes to independent backend services backed by MongoDB. The Government intent classifier runs on Python and FastAPI.

## Choose a branch

| Branch | Purpose |
| --- | --- |
| [fyp100%](https://github.com/PakistanOne/PakistanOne/tree/fyp100%25) | University assessment. Contains the OOP backend refactor, the English and Urdu localization work, and the academic architecture material. |
| [main](https://github.com/PakistanOne/PakistanOne/tree/main) | Maintenance and deployment branch. Contains the deployable app and Docker configuration. It uses a mix of procedural services and standalone modules. |

Use the `fyp100%` link for the academic code review. Before a deployment, confirm the exact source commit and container images with the hosting team.

## Work locally

- The [deployment guide](DEPLOYMENT.md) covers the Docker stack, persistent administrator accounts, and the deployment diagram.
- The [backend guide](backend/README.md) covers service ports, credentials, startup, and gateway health.
- The [Flutter guide](frontend/README.md) covers USB testing, the gateway override, and client verification.

Keep local environment files, credentials, signing files, caches, and compiled APKs out of Git. Use placeholder values in checked-in configuration examples.
