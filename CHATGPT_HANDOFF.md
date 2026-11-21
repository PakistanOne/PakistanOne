# PakistanOne — ChatGPT handoff

This file is a portable project briefing for a new ChatGPT chat. Start by reading this file, then inspect the repository before making changes. The repository is the source of truth when older notes conflict with current code. This handoff records the workspace state observed on 12 November 2026; it does not include private conversation history or credentials.

## Project at a glance

PakistanOne is a Final Year Project: a Flutter citizen-services app for Pakistan backed by Node.js/Express microservices and MongoDB. The repository is `D:\FYP\PakistanOne`.

- `frontend/`: Flutter app and feature modules.
- `backend/api-gateway/`: client-facing API gateway (normally port 3000).
- `backend/services/`: Auth (5000), Education (5001), Identity (5002), Government (5003), AI (5004), Health (5005), and Islamic (5006).
- `docs/`: architecture, module specifications, and handoff notes. See `README.md`, `backend/README.md`, and `frontend/README.md` for setup.

Architecture rules: Flutter calls the gateway; services own separate databases; cross-service access uses HTTP, not shared models/collections; protected services use the shared JWT secret; new services follow Routes → Controllers → Services → Repositories → Models. Keep secrets in local environment files and out of Git.

## Current repository state

- Branch: `alaina`, tracking `origin/alaina`, 13 commits ahead at last inspection.
- Latest commit observed: `8f3aad5 Simplify dashboard navigation and restore saved services`.
- There are five modified, uncommitted files, all in the Islamic Jamaat timing feature:
  - `backend/services/islamic-service/src/services/jamaatTimingService.js`
  - `backend/services/islamic-service/test/jamaatTiming.test.js`
  - `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart`
  - `frontend/lib/features/islamic/services/jamaat_time_rules.dart`
  - `frontend/test/features/islamic/jamaat_time_rules_test.dart`
- The current diff removes the rule that prevented editing a prayer time after that prayer had passed on the current Pakistan-local date. It retains date and prayer-period validation (for example, Fajr must be AM and Dhuhr must be PM). Tests were edited to express the changed behavior, but no tests were run while preparing this handoff. Inspect the diff and confirm the intended behavior with the user before committing or discarding anything. Preserve these working changes.
- Do not assume local servers, database connections, or credentials are available in a new chat. Never print or copy secrets.

## Islamic feature context

The Islamic service is at `backend/services/islamic-service` (port 5006). Islamic module work includes prayer content, mosque jamaat schedules, and a general prayer calendar; keep mosque-specific jamaat timings distinct from the general calendar.

For the calendar source and its interpretation, see `backend/services/islamic-service/src/data/prayer-calendar/README.md` and the supplied images in that directory. Older notes in `docs/islamic-module-handover-2026-10-03.md` say the calendar transcription/backend import was still outstanding at that time; verify current files before relying on that status.

For health module setup and limitations, see `docs/HEALTH_HANDOFF.md`. Health is a separate module and that older note says it belongs to a teammate; avoid editing it unless the user asks.

## Important documentation caveat

`docs/reference/pakistanone-project-context.md` is an older architectural summary. Its statements that Government was not built and that Health/Islamic services were absent are stale. Use it for enduring design rationale only, and verify status from current code and newer docs. `README.md` is also a short overview rather than a complete live status report.

## How to continue

1. Check `git status` and inspect the existing changes before editing; do not overwrite or revert them.
2. Ask what the user wants to tackle next if the new request is not clear. Otherwise continue that request directly.
3. For a code change, inspect the relevant existing service and follow its conventions. Do not add or run tests unless the user asks to test or verify the implementation.
4. Update this handoff when substantial project decisions or active work change, so it remains useful across chats.

## Suggested opening prompt for a new chat

“Please read `CHATGPT_HANDOFF.md` in the project root and inspect the repository state before making changes. Preserve the existing uncommitted Islamic Jamaat timing edits. Then help me with: [write the next task here].”
