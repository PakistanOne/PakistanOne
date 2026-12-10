# Alerts & Safety implementation plan

The dashboard card opens Map first for signed-in users. The Home tab opens the Alerts & Security overview. Map’s Nearby Alerts sheet opens the full list through View All. Map and Nearby List share the active filters, area, and selected alert. Pins, rows, announcement cards, activity entries, and push taps open the same Alert Details route with an alert ID. Back restores the originating view.

## Implementation sequence

1. Reuse PakistanOne sign-in. A valid session opens Alerts & Safety directly.
2. Build announcement creation, including information and response modes, editable speech transcription, area targeting, and photo and video evidence. Store pending, published, resolved, rejected and archived states. Publish and enable public sharing only after admin approval.
3. Add the common map, nearby list, feed and details APIs. Support acknowledgment, tips and sightings, user reports, activity and announcement history. Use fake-alert detection to assist the review queue and keep the approval decision with admins.
4. Build Safety Network with 2–5 trusted contacts and private SOS sessions. Add calling shortcuts and Firebase push, tracking sent, delivered, seen and acknowledged only when the relevant signal exists.
5. Expand the admin dashboard for users, CNIC and announcement reviews, reports and system activity. Add feedback on announcements and the module. Finish cross-platform sharing for approved public announcements and test the map, list, and notification paths to the same detail screen.

| Entry | Flow |
| --- | --- |
| Map | Search, filter by category, recenter, tap a marker for a preview, then open Alert Details. Show an area picker and list when location or map tiles are unavailable. |
| Home | Quick actions link to Emergency SOS, Create Announcement, Nearby Alerts, Safety Network, My Activity, and Emergency Contacts. |
| Create | Category shortcuts preselect shared form fields. Create Report and Create Announcement retain their reference layouts and share location and media controls. Carry one draft through announcement details and submission. Reconcile repeated fields with the written brief. |
| Announcements | Filterable feed. Alert Details supports media, location, helpful votes, comments, share, flagging, and a response action when requested. |
| SOS | Hold to start, cancellable countdown, active session, authorized location sharing, contact status and call shortcuts, stop, and private history with active/completed/cancelled filters. Provide an accessible confirmation path for the hold gesture. |
| Profile | Reuse PakistanOne identity. Route to My Activity, Saved Places, Emergency Contacts, settings and Help & Support. Use one contacts screen for official services and trusted contacts, with shared management from Safety Network, SOS and settings. |

## Backend first

- Add an Express/MongoDB alerts service using the existing service folder patterns, Auth JWT, gateway route and startup integration.
- Build the community alert record, category and response mode, audience, geospatial queries, media, detail access, and idempotent submissions. Use the same visibility and filter rules for map and list.
- Add per-user confirmation and helpful votes, comments, flags, activity, trusted contacts, saved places and alert preferences. Treat a community response as a response until the written requirements define its exact meaning.
- Model private SOS sessions separately from community alerts. Scope location access to authorized contacts, end sharing on stop, and reflect actual channel status in the UI. Confirm how contacts outside the app are reached before promising delivery.
- Verify audience access, anonymity, retry deduplication, filtering, response eligibility, and the SOS lifecycle through the gateway. Verify helpline entries by region before release because the mockups disagree.

## Flutter second

Use one module shell and shared alert data, filters, detail navigation, category styles, media controls and location picker. Reuse core routing, theme and API configuration. Match the reference layouts, then exercise text scaling, screen-reader labels, tap targets, and loading, empty, permission-denied and failure states.

Pending the written requirements and any additional references, confirm exact category rules and confirmation behavior, announcement review steps, SOS delivery channels, whether voice means recording or speech-to-text in each flow, preferred contact-screen variant and active support channels.

## Backend foundation API

Install the Alerts dependencies with `npm ci` in `backend/services/alerts-service`. Copy its `.env.example` to `.env` and set `MONGO_URI` to the intended MongoDB deployment. Alerts uses the `pakistanone_alerts` database and defaults to port 5007. Start services with `npm start` in `backend`. If services run on custom hosts or ports, set the gateway's `ALERTS_SERVICE_URL`, Alerts' `IDENTITY_SERVICE_URL`, and Identity's `AUTH_SERVICE_URL`. Existing Auth JWT and Document Vault storage configuration are used.

| Method and gateway path | Contract |
| --- | --- |
| GET /api/alerts/health | Public MongoDB readiness check. Returns 200 with `ready` or 503 with `unavailable` when the listening service loses readiness. |
| GET /api/alerts/access | Bearer session required. Returns 200 with `status: allowed`. |
| GET /identity/cnic-review | Returns `status` as `missing`, `ready`, `pending`, `rejected`, or `approved` for the latest saved CNIC with evidence. |
| POST /identity/cnic-review | Submits a ready CNIC and returns its current status. Repeat submissions retain an existing decision. Missing evidence returns 409 with `status: missing`. |
| GET /identity/cnic-review/pending | Requires the current Auth admin role. Returns up to 50 pending records with short-lived evidence URLs. |
| PATCH /identity/cnic-review/:id | Requires the current Auth admin role and body `{"status":"approved"}` or `{"status":"rejected"}`. Invalid input returns 400. Requests outside the pending review flow, including self-review, return 409. |

Alerts validates protected requests through Auth. E-Identity CNIC review is independent of Alerts access.

## Announcement submission and review API

All paths below are relative to `/api/alerts`. Owner calls require a Bearer session. Admin calls require the current Auth admin role. Use `AUTH_SERVICE_URL` on Alerts for a custom Auth host.

| Method and path | Contract |
| --- | --- |
| POST /announcements | Validate and publish immediately for the selected audience. Returns 201. Replaying the same normalized data and ordered files with the same owner-scoped `Idempotency-Key` returns 200 and the existing record. Reusing the key for different content returns 409. |
| GET /announcements/mine | Owner history, with optional `status`, `limit` and `cursor`. Returns newest IDs first and a `nextCursor`. |
| PATCH /announcements/:id/status | Owner can publish older pending items, resolve published items, or archive pending, published, resolved or rejected items. Body is `{"status":"published"}`, `{"status":"resolved"}` or `{"status":"archived"}`. |
| GET /announcements/:id/evidence | Owner only. Returns attachment type and a five-minute signed download URL. |
| GET /admin/announcements/pending | Admin queue with optional `limit` and `cursor`. Returns oldest IDs first and excludes the admin's own items. |
| GET /admin/announcements/:id/evidence | Admin access to signed evidence URLs. |
| PATCH /admin/announcements/:id/review | Admin can publish or reject another user's pending submission. Body is `{"status":"published"}` or `{"status":"rejected","reason":"Explain the decision"}`. |

Create accepts JSON or multipart form data with one JSON string field named `payload` and up to four `attachments` files of at most 20 MiB each. Supported evidence formats are JPEG, PNG, WebP, MP4 and MOV. Configure `CLOUDINARY_CLOUD_NAME`, `CLOUDINARY_API_KEY` and `CLOUDINARY_API_SECRET` in the Alerts service for uploads. Text-only submission works without them.

Send `kind` (information, response or incident), `category`, `title` (120 characters), `description` (500 characters including any edited transcription), `audience` (nearby or everyone), optional `anonymous` (boolean), and `location` with numeric `latitude`, `longitude` and optional `label`. Incident reports and nearby posts require coordinates. Nearby posts also require `location.radiusKm` from 1 to 100. Missing-child, missing-person, lost-item and found-item use the response kind. Other categories are accident, road-closure, weather, safety, fire, medical, harassment, theft, suspicious-activity, community and other.

Responses omit owner identifiers and storage keys. All evidence stays in authenticated Cloudinary storage. Failed upload attempts and losing duplicate submissions trigger cleanup. If MongoDB cannot confirm an ambiguous write or Cloudinary refuses cleanup, the service logs the attempt or asset ID for reconciliation to protect files belonging to a committed announcement.

## Discovery and canonical details API

All paths below are relative to `/api/alerts`. The share endpoint is public. Other endpoints require a Bearer session.

| Method and path | Contract |
| --- | --- |
| GET /map | Paginated alert pins with coordinates. |
| GET /nearby | Paginated area results, or the approved everyone feed when no viewer or selected area is available. |
| GET /announcements | Paginated announcements feed, with optional area filtering. |
| GET /announcements/:id | Canonical detail by ID. Use `scope=mine` from owner history to open your own submission at any status. |
| GET /announcements/:id/media/:index | Download-link metadata for the zero-based attachment index. Applies the same access rules as detail, including optional owner scope. |
| GET /announcements/:id/share | Share text for approved, currently published everyone posts. Returns 404 otherwise. Payload omits structured location, attachment links and account identifiers. |

List routes accept `limit` (1–50, default 20), `cursor` (previous `nextCursor`), comma-separated `category`, and literal case-insensitive `q` across title, description and location label. Results sort by descending ID. Keep the same filters when requesting the next page.

Send paired `viewerLat` and `viewerLng` to include nearby-audience posts within each post's configured radius. Use the same viewer coordinates for detail and media requests. Viewer coordinates are client-reported and do not prove physical presence. Anyone approved for the module can browse everyone posts; without viewer coordinates, nearby posts are omitted even if a search area is selected. Unauthorized detail and media lookups return 404.

Use `bounds=south,west,north,east` for a viewport, including antimeridian crossing, or paired `centerLat` and `centerLng` with `radiusKm` (1–100). Radius uses the search center when supplied and falls back to the viewer location. Map and Nearby use a 10 km default around the center when bounds and radius are absent. The feed uses this default only with an explicitly selected center. Viewport and radius intersect when both are supplied. The response includes `data`, `nextCursor` and `area` (`selected` or `public-fallback`). Entries include normalized location, distance in kilometres when calculable, media type and access path, and share eligibility. Forward the detail's viewer coordinates or owner scope when opening a media path. Cloudinary credentials are needed only to issue signed evidence links.

## Responses, engagement and moderation API

Alerts paths below are relative to `/api/alerts`. Resident calls require a valid session. Admin routes require the current Auth admin role. Pass viewer coordinates for nearby announcements as for canonical detail.

| Method and path | Contract |
| --- | --- |
| PUT /announcements/:id/acknowledgment | Acknowledge a response-based request. Replay returns the existing action. |
| POST /announcements/:id/tips or /sightings | Send private `text` to a response-based request. These actions do not change verification or publication state. |
| GET /announcements/:id/responses | Owner-only paginated acknowledgment, tip and sighting history. Authorized reviewers use `GET /admin/announcements/:id/responses`. |
| PUT /announcements/:id/helpful | One helpful vote per user per announcement. |
| POST or GET /announcements/:id/comments | Write a `text` comment or list comments with helpful and comment counts, plus viewer voting and acknowledgment state. |
| POST /announcements/:id/reports | Report `reason` as fake, inappropriate, spam, privacy or other, with optional `text`. One report per user per announcement. |
| POST /announcements/:id/feedback or /feedback | Send announcement or module feedback with integer `rating` from 1 to 5 and optional `text`. |
| GET /activity/mine | The caller's paginated action history, including their own tips and sightings. |
| GET /admin/reports | Paged report queue, with `status` pending (default), upheld or dismissed. Includes report count and rule-based triage signals. |
| PATCH /admin/reports/:id | Decide a pending report with `status` upheld or dismissed and a `note`. The decision records the reviewer and time. It does not automatically change announcement visibility. |
| GET /admin/activity | Audit metadata for `source=interactions` (default) or `source=announcements`. Does not return private response text. |

Use `limit` and `cursor` for paginated results. `GET /api/auth/admin/users` returns a minimal paginated account directory for admins. The existing Identity CNIC queue includes user IDs for matching those accounts and retains approval and rejection endpoints. Announcement review uses the existing admin queue and decisions. Risk signals identify review priorities and do not verify authenticity.

## Safety Network and SOS API

These paths are relative to `/api/alerts` and require a signed-in account. The backend stores SOS records separately from community announcements. Owner IDs and access checks come from the authenticated session.

| Method and path | Contract |
| --- | --- |
| GET /safety-network | Return current `revision` and contacts. Unconfigured networks return revision 0 and an empty list. |
| PUT /safety-network | Replace the list with `{ revision, contacts }`. Provide two to five contacts with `name`, international `phone`, and optional `accountId`. Duplicate normalized phones, duplicate accounts, and self-linking are rejected. Stale revisions return 409. |
| GET /safety-network/invitations | Paginated app link invitations and accepted links for the signed-in recipient. |
| PATCH /safety-network/invitations/:id | The target account can accept or revoke with `status` set to `accepted` or `revoked`. Only accepted contacts qualify for the app inbox. |
| POST /sos | Start with an `Idempotency-Key` and optional boolean `shareLocation` (default false). Identical retries return the original session. A different key while a session is active returns 409. |
| GET /sos/history | Owner-only session history, optionally filtered by `status`. |
| GET /sos/inbox | Paginated active sessions from senders with a still-valid accepted link. |
| GET /sos/:id | Owner or currently authorized recipient. Recipients only have access during the active session. |
| PATCH /sos/:id/location | Owner updates `latitude`, `longitude`, optional `accuracyMeters` and increasing integer `sequence`. Stale or retried updates do not overwrite the latest point. |
| PATCH /sos/:id/status | Owner sets `status` to `completed` or `cancelled`. Repeating the same decision is safe. Ending the session removes the stored point from that session and blocks further writes. |

Sessions expire after two hours. The API stops returning live location at expiration, and a later start clears the expired session's stored point. Removing or revoking a contact cuts off recipient access. Reacceptance only applies to newly started sessions. The inbox is pull-based and does not indicate delivery or dispatch. An accepted contact is marked `in-app-eligible-at-start`. Phone-only or pending contacts are `manual-only`. The owner receives contact numbers and supported channel labels so Flutter can open the dialer or SMS composer with explicit user action. On Android, the SOS screen can send carrier SMS after the user confirms SOS and grants the SMS permission. The backend does not send SMS or place calls.

## Flutter browsing and details

The module opens Map with Abbottabad as the initial browse area. The location button requests GPS and recenters the map. Nearby map pins and the list use the same paginated area results. View All expands the sheet into the list without changing the area, search or category. Without GPS, discovery shows eligible public posts and the user can clear the selected map area. Tile failures offer a direct list fallback.

Home, Announcements and Activity use the same ID-based Alert Details route as the map and list. The caller passes viewer coordinates or owner scope as needed. Detail uses signed evidence links, locates posts on an external map, finds related posts by area, and reads or submits engagement through the documented APIs. Approved public posts use the Android system share sheet, whose destinations depend on installed apps and support for text sharing. Other builds copy the share text when the native channel is unavailable.

## Flutter Create and submission review

Open Create from the module navigation or Home. Shortcuts preselect the draft's kind and category. Incident reports and information or response announcements share title, editable description, location, audience and evidence controls. Choose GPS or tap the map for the location. Pick up to four supported photos and videos from the gallery or capture them with the camera. File type and size are checked before upload.

The Android dictation button launches the installed speech recognition activity and inserts its returned text into the editable description. The typed field is available on every build. A device without a recognition activity can use typing. The form and evidence remain in memory on an upload or network failure. Retrying unchanged content reuses the submission key. Changes to the draft create a new key. The receipt uses the returned review status and opens the existing owner-scoped detail route, which shows a rejection reason when available.

## Flutter Emergency Contacts and SOS

The shared contacts screen links the official Khyber Pakhtunkhwa directory entries for [Police Emergency 15](https://www.kppolice.gov.pk/phone-directory.php?tid=2), [Rescue 1122](https://www.rescuekp.gov.pk/site/faq), and the provincial [Bolo Helpline 0800-22227](https://mail.swkpk.gov.pk/bolohelpline.php). These are regional listings. Calling opens the system dialer and texting opens the system SMS composer.

Open Emergency Contacts from Home, Profile, Settings or SOS. To link a test recipient, have them copy their account ID from Emergency Contacts, add it to a trusted contact, and accept the invitation on the recipient account. Start from Emergency SOS with at least two saved contacts. Press and hold or use the confirmation button for a cancellable three-second countdown. Opt into location explicitly. Updates run in the foreground while the active SOS screen is current. The receiver opens SOS History and Inbox and selects the active session. Stop or cancel from the owner's active screen. The client shows inbox eligibility and manual channels because the backend has no automatic delivery receipt for this flow.

## Flutter Profile, moderation and push registration

The Alerts Profile uses the signed-in PakistanOne identity. My Activity has status filtering and paging for announcement history. Archived posts remain in owner history. Alerts Settings can hide or restore earlier interactions without changing audit records. Saved Places are private to the account. Help & Support provides FAQs and the existing in-app feedback channel.

Admin access is checked against the current Auth role before the screen loads and by each backend endpoint. The dashboard covers the account directory, CNIC approval, announcement review, report decisions and system activity. Evidence uses the existing short-lived links.

For Android push registration, copy `frontend/android/firebase-alerts.properties.example` to `frontend/android/firebase-alerts.properties` and fill in the Firebase Android app values for `com.example.pakistanone`. The Android build needs access to Google's Maven repository for the messaging SDK. Build again, sign in with a signed-in test account, enable Alerts push notifications, and grant Android notification permission. Registration and refresh store the token under the signed-in account through `PUT /api/alerts/devices`. Turning off push or signing out unregisters the device where connectivity permits.

Enable the Firebase Cloud Messaging API in the same Firebase project. Create a service account credential with permission to send FCM messages and keep its JSON file outside the repo. Set `GOOGLE_APPLICATION_CREDENTIALS` in the Alerts service environment to the absolute path to that file, then restart the service. The Android app values and the service account must use the same Firebase project for local testing.

Publishing a new announcement queues an Android notification with the category, title, description excerpt, and optional place label. Everyone posts go to registered devices that opted into push. Nearby posts additionally require location opt-in and a device location refreshed in the last 24 hours inside the selected radius. Open the app or use **Use my location** in Alerts to refresh a device's location. Existing posts do not send retroactively. A tap opens the announcement through the usual session and audience checks.

To test, register a phone from **Alerts & Safety → Profile → Settings → Push notifications**, allow Android notifications, and put the app in the background with the Home button. Publish a new test announcement from another signed-in device connected to the same backend. You can also publish on the registered test phone and then background the app to test one-device delivery. Test Everyone first. For Nearby, enable location in Alerts settings, grant Android location permission, and use **Use my location** on the receiving phone before publishing within its radius. A receiver outside the radius or without a recent device location should be excluded.

## Integration verification

Run `npm test` in `backend/services/alerts-service` after installing Alerts, Gateway, Auth, and Identity dependencies. The gateway smoke test starts the real gateway and routes over local sockets with synthetic Auth, CNIC and announcement records and a stubbed evidence provider. It checks the CNIC state transitions, stale admin claims, both announcement types, idempotent replay, moderation, map/list result IDs, canonical detail, sharing, comments, private tips and the gateway's unavailable response. Unit tests additionally cover SOS privacy and device registration. These tests do not connect to a database or send messages.

Live verification still requires an isolated MongoDB configuration for Alerts, the test Auth and Identity services, Cloudinary for synthetic CNIC and announcement media, an Android device or working emulator, and the optional Firebase Android project settings above. TCP loopback returned `EACCES` in the workspace. ADB could not start its server, and Flutter and Gradle hit SDK/cache lock permissions. Device layout, screen readers, camera/gallery and microphone permission prompts, real upload, location, share intents, and notification delivery/taps remain unverified.

Source comparison against the supplied mockups confirmed the map-first entry, category chips, preview and Nearby sheet, Create review and receipt, shared detail, contacts, SOS countdown and history, and profile routes. The layout uses shared Flutter components, a fixed-height Nearby results section, and simplified artwork. Visual fidelity and text scaling require a device pass.

## Original mockups

The 18 files are indexed below in the order recorded. They are the visual references for this plan.

1. [Reference 1](https://chatgpt.com/library?file_id=libfile_8d9aeaf5a38c8191a7fd7a7987d0b5bf&account_id=personal)
2. [Reference 2](https://chatgpt.com/library?file_id=libfile_661810c522008191b5656c543541cea1&account_id=personal)
3. [Reference 3](https://chatgpt.com/library?file_id=libfile_2dac913d6e2c819195741331736540ec&account_id=personal)
4. [Reference 4](https://chatgpt.com/library?file_id=libfile_f4070b390b608191b31db06e71a806a5&account_id=personal)
5. [Reference 5](https://chatgpt.com/library?file_id=libfile_6912e2c2ceec819198d216d3b8abd94e&account_id=personal)
6. [Reference 6](https://chatgpt.com/library?file_id=libfile_7bf62a15fca88191a6c573fa771d722c&account_id=personal)
7. [Reference 7](https://chatgpt.com/library?file_id=libfile_d1a5c06d99048191b269bea42d9d66cd&account_id=personal)
8. [Reference 8](https://chatgpt.com/library?file_id=libfile_932c41a9dacc819197ecbce5e0df675a&account_id=personal)
9. [Reference 9](https://chatgpt.com/library?file_id=libfile_b8a57865e98c819188cbddb256e59286&account_id=personal)
10. [Reference 10](https://chatgpt.com/library?file_id=libfile_b55c558360ec819185a43520c77047a4&account_id=personal)
11. [Reference 11](https://chatgpt.com/library?file_id=libfile_a3f2c2852d3c8191a979a6c80358cf55&account_id=personal)
12. [Reference 12](https://chatgpt.com/library?file_id=libfile_ebf99580fd9481918ab5e5b425aca9ff&account_id=personal)
13. [Reference 13](https://chatgpt.com/library?file_id=libfile_1b3429864bd48191a439c35bfeaab9af&account_id=personal)
14. [Reference 14](https://chatgpt.com/library?file_id=libfile_07624e37a2688191aa17593701444a2e&account_id=personal)
15. [Reference 15](https://chatgpt.com/library?file_id=libfile_ecc83ac1510481919979a2d59122f16b&account_id=personal)
16. [Reference 16](https://chatgpt.com/library?file_id=libfile_524b6a58d5108191a4b7f917f67bf4f6&account_id=personal)
17. [Reference 17](https://chatgpt.com/library?file_id=libfile_a64c5a5116588191968806870b606dd4&account_id=personal)
18. [Reference 18](https://chatgpt.com/library?file_id=libfile_050ffbe1621081918c91ca8f9735b467&account_id=personal)
