# PakistanOne

PakistanOne is a Flutter app for citizen services. It calls a Node.js API gateway, which routes to independent backend services backed by MongoDB. The Government intent classifier runs on Python and FastAPI.

## Choose a branch

| Branch | Purpose |
| --- | --- |
| [fyp100%](https://github.com/alainaimran/PakistanOne/tree/fyp100%25) | University assessment. Contains the OOP backend refactor, the English and Urdu localization work, and the academic architecture material. |
| [main](https://github.com/alainaimran/PakistanOne/tree/main) | Maintenance and deployment branch. Uses the procedural service implementations and contains admin moderation and Government application review code. |

Use the `fyp100%` link for the academic code review. Before a deployment, confirm the exact source commit and container images with the hosting team.

## Work locally

- The [backend guide](backend/README.md) covers service ports, credentials, startup, and gateway health.
- The [Flutter guide](frontend/README.md) covers USB testing, the gateway override, and client verification.

Keep local environment files, credentials, signing files, caches, and compiled APKs out of Git. Use placeholder values in checked-in configuration examples.
