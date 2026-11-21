# PakistanOne Alerts & Safety — Copy-ready implementation prompts

Copy one prompt block per message. Start with 01 and finish 01–06 before beginning 07–12. The first chunk builds on the existing CNIC review and initial map entry. The repository plan links to all 18 UI mockups.

## 01 · Backend foundation and CNIC gate

```text
Continue PakistanOne in the existing repository. Read docs/alerts-safety-plan.md and inspect the current code and working tree. Reuse repository conventions, preserve unrelated changes, and implement this chunk only. Run relevant checks and report what passed, what remains unverified, and any configuration required.

Inspect the existing CNIC review implementation in identity-service and the Flutter entry flow to establish the current baseline. Reuse Auth JWT, existing accounts and E-Identity Document Vault. Add the Express/MongoDB Alerts service, gateway routing and startup integration. Enforce verified access server-side using authoritative CNIC approval, and validate admin permissions server-side. Handle missing, ready, pending, rejected, approved, expired session and dependency failures. Verify the existing submit/review flow through the gateway where available. Preserve existing account behavior and document the API contract.
```

## 02 · Announcement creation, media and lifecycle

```text
Continue PakistanOne in the existing repository. Read docs/alerts-safety-plan.md and inspect the current code and working tree. Reuse repository conventions, preserve unrelated changes, and implement this chunk only. Run relevant checks and report what passed, what remains unverified, and any configuration required.

Implement information-based announcements, response-based requests and incident reports with shared models and validation. Cover accidents, closures, weather, safety, missing children and persons, lost and found items, and the mockup categories. Support nearby and broader audiences, anonymous display, optional image/video evidence using existing storage patterns, and an editable description that can accept transcribed text. Add idempotent submission, owner history and pending, published, resolved, rejected and archived transitions. Require admin approval before publication. Protect pending media and clean up failed uploads.
```

## 03 · Map, feed and detail APIs

```text
Continue PakistanOne in the existing repository. Read docs/alerts-safety-plan.md and inspect the current code and working tree. Reuse repository conventions, preserve unrelated changes, and implement this chunk only. Run relevant checks and report what passed, what remains unverified, and any configuration required.

Implement paginated map, nearby list, announcements feed and canonical alert detail APIs. Use shared visibility, category, search and geographic filters; validate viewport/radius and exclude unauthorized results. Return needed pin, list, distance, media and detail fields. Include safe area fallbacks and avoid exposing the reporter behind anonymous posts. Add a share representation for approved public announcements only. Test that filtering and direct IDs respect the same audience rules.
```

## 04 · Responses, reports and moderation

```text
Continue PakistanOne in the existing repository. Read docs/alerts-safety-plan.md and inspect the current code and working tree. Reuse repository conventions, preserve unrelated changes, and implement this chunk only. Run relevant checks and report what passed, what remains unverified, and any configuration required.

Implement distinct acknowledgment, information/tip and sighting actions. Keep sensitive tips visible only to authorized parties and distinguish a user response from admin verification. Add helpful votes, comments, fake or inappropriate report submission, moderator review queue and decisions, rule-based risk signals for admin review, audit events, activity/history, and feedback for announcements and the module. Prevent duplicate votes, acknowledgments and reports where appropriate. Include protected admin APIs for user/CNIC review, announcement review, reports and system activity.
```

## 05 · Safety Network and SOS sessions

```text
Continue PakistanOne in the existing repository. Read docs/alerts-safety-plan.md and inspect the current code and working tree. Reuse repository conventions, preserve unrelated changes, and implement this chunk only. Run relevant checks and report what passed, what remains unverified, and any configuration required.

Implement trusted contact management for two to five contacts in a configured Safety Network, checking duplicate contacts and ownership. Build private SOS start, location updates, stop/cancel and history APIs with authorized recipient access, idempotency and actual session status. Define supported delivery channels and distinguish app-linked contacts from phone-only contacts. Preserve calling and explicit messaging options when automated delivery is unavailable. Keep SOS off the community map and stop access to live location when sharing ends.
```

## 06 · Firebase notifications and account preferences

```text
Continue PakistanOne in the existing repository. Read docs/alerts-safety-plan.md and inspect the current code and working tree. Reuse repository conventions, preserve unrelated changes, and implement this chunk only. Run relevant checks and report what passed, what remains unverified, and any configuration required.

Integrate Firebase Cloud Messaging for text alerts to eligible users and linked trusted contacts, using environment-based credentials, device registration and logout cleanup, audience/preferences, retries and deduplication. Track sent, delivered, seen and acknowledged only from available signals. Use canonical alert IDs for deep links and keep sensitive details out of notification previews. Support notification/location preferences, saved places and scoped profile privacy settings. Verify gateway contracts and integration paths before Flutter; document any provider configuration still required.
```

## 07 · Flutter module shell, map and nearby list

```text
Continue PakistanOne in the existing repository. Read docs/alerts-safety-plan.md and inspect the current code and working tree. Reuse repository conventions, preserve unrelated changes, and implement this chunk only. Run relevant checks and report what passed, what remains unverified, and any configuration required.

Use the completed backend contracts and view the relevant original mockups. Build the approved-user map-first entry, retaining existing CNIC gate states. Match the map reference with filters, search, markers, preview, location controls and Nearby Alerts sheet. Add a clear map/list switch plus View All, preserving filters and area; Home goes to the overview. Use the existing map and location stack. Provide list access without GPS or map tiles and make alert selection navigate by ID to one shared details route.
```

## 08 · Flutter overview, feed and alert details

```text
Continue PakistanOne in the existing repository. Read docs/alerts-safety-plan.md and inspect the current code and working tree. Reuse repository conventions, preserve unrelated changes, and implement this chunk only. Run relevant checks and report what passed, what remains unverified, and any configuration required.

Build Home quick actions, the Announcements feed and shared Alert Details UI following the mockups. Connect map pins, nearby list, cards and activity to canonical alert details and restore the originating view on back. Render media, locations, related alerts, responses, comments, helpful votes and reporting with real API state. Use the platform share sheet for eligible approved public announcements, including Facebook or Instagram where supported.
```

## 09 · Flutter Create, voice-to-text and submission

```text
Continue PakistanOne in the existing repository. Read docs/alerts-safety-plan.md and inspect the current code and working tree. Reuse repository conventions, preserve unrelated changes, and implement this chunk only. Run relevant checks and report what passed, what remains unverified, and any configuration required.

Build Create shortcuts, incident report and announcement flows from the matching mockups. Reuse a single draft and shared location, audience and photo/video controls, preselect categories from shortcuts, and support camera/gallery permissions and upload recovery. Add speech-to-text into the editable description with a typing fallback. Keep pending review, rejection and publication messaging accurate and open the submitted record through the shared detail route.
```

## 10 · Flutter Safety Network, emergency contacts and SOS

```text
Continue PakistanOne in the existing repository. Read docs/alerts-safety-plan.md and inspect the current code and working tree. Reuse repository conventions, preserve unrelated changes, and implement this chunk only. Run relevant checks and report what passed, what remains unverified, and any configuration required.

Build a single contacts screen for verified official directory links and trusted contacts, reachable from Home, Profile, Settings and SOS. Confirm regional helpline data from authoritative sources before wiring calling shortcuts. Build Emergency SOS, a cancellable hold countdown with accessible alternative, Active SOS, private location sharing and SOS History. Show real delivery state and handle missing contacts, offline conditions and denied location. Verify the flow with test recipients.
```

## 11 · Flutter Profile, settings, support and admin

```text
Continue PakistanOne in the existing repository. Read docs/alerts-safety-plan.md and inspect the current code and working tree. Reuse repository conventions, preserve unrelated changes, and implement this chunk only. Run relevant checks and report what passed, what remains unverified, and any configuration required.

Reuse existing account/profile identity. Add My Activity and announcement history, Saved Places, notification/location settings, history/privacy actions, Help & Support, and feedback. Use supported support channels. Build the role-gated admin UI for users/CNIC, announcements, reported content and system activity. Connect Firebase device registration, preference changes and notification taps, routing to the same guarded details screen.
```

## 12 · End-to-end verification and polish

```text
Continue PakistanOne in the existing repository. Read docs/alerts-safety-plan.md and inspect the current code and working tree. Reuse repository conventions, preserve unrelated changes, and implement this chunk only. Run relevant checks and report what passed, what remains unverified, and any configuration required.

Work through the complete Alerts & Safety flow using the real gateway and a test environment. Verify CNIC upload/review and approved map entry, map/list parity and shared detail navigation, creation for both announcement types, moderation, authorized responding and sharing, trusted contacts, SOS lifecycle and privacy, notification status, and offline/permission/loading/error cases. Compare Flutter screens with original references, check accessibility and test mobile rendering. Fix in-scope integration issues and report environment-dependent gaps with evidence.
```
