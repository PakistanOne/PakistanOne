# PakistanOne — Government Microservice: Implementation Spec (v1)

Use this as the working spec/prompt for building `government-service`.
Pairs with `pakistanone-project-context.md` for overall project context.
Follow build order in Section 7; do not start Flutter or ai-service
integration until the core (Stages 1-7) is Postman-tested and working.

## 0. Context

`government-service` is a standalone microservice in the PakistanOne
monorepo (`backend/services/government-service/`), own MongoDB database
(e.g. `pakistanone_government`), own port (suggest 5003 — confirm nothing
else in `backend/services/*` is already using it), registered in
`backend/api-gateway/` for client-facing routes, same as identity-service.
It follows the same core rules as every other service in this project: own
DB, own process, JWT propagation via shared `JWT_SECRET`, Route → Controller
→ Service → Repository → Database layering, no shared collections with any
other service.

Citizen personal data (name, CNIC, contact info) is NEVER duplicated here —
it's fetched live from `identity-service`'s
`GET /internal/identity/:userId` when a screen needs it, using the same
JWT-forwarding pattern already established.

## 1. Data models

### GovernmentService
```
serviceId            String, unique, indexed (slug, e.g. "cnic-renewal")
title                String
department           String (e.g. "NADRA", "FBR", "Passport Office")
category             String (plain field, not a separate collection — see note below)
serviceType          enum: "transactional" | "informational"
shortDescription     String
description          String
eligibility          [String]
requiredDocuments    [String]
fees                 [{ tier: String, amount: Number, currency: String }]
processingTime       { min: Number, max: Number, unit: String }
workflow             [String]        (ordered status names, e.g. ["Submitted","Documents Verified",...])
officialLink         String          (required for serviceType "informational")
tags                 [String]        (search + intent-classifier mapping — include Roman Urdu variants)
dataSource           enum: "seed" | "crawler", default: "seed"
createdAt / updatedAt (Mongoose timestamps)
```
No separate `Category` collection in v1 — `category` is a plain string.
Promote it to its own collection later only if categories need independent
metadata (icons, ordering) — a cheap change when actually needed, per the
schema-evolution principle in the project context doc. Don't build it now.

### GovernmentOffice
```
name                 String
department           String
address, city, district, province   String
location             { lat: Number, lng: Number }
phone, email         String
openingHours         [{ day: String, open: String, close: String }]
servicesSupported    [String]   (array of serviceId — this is the capability-match field)
estimatedWaitTime    Number     (minutes, simulated for now)
accessibilityFeatures [String]
insiderTip           String     (optional, hand-written, not generated)
dataSource           enum: "seed" | "crawler", default: "seed"   (added per Stage 8 — see Section 5)
createdAt / updatedAt
```

### GovernmentApplication
```
userId               String  (reference only — never duplicate identity fields)
serviceId            String
officeId              String (optional — not all services require picking an office)
trackingId            String, unique (e.g. "PKO-NADRA-2026-00142")
providerReference     String
status                String (current status, must be one of the service's workflow steps)
workflowSnapshot      [String]  (copy of GovernmentService.workflow at submission time)
submittedData         Object    (submission-specific only: urgency tier, uploaded doc refs — never name/CNIC/DOB)
statusHistory         [{ status: String, timestamp: Date }]
createdAt / updatedAt
```
`workflowSnapshot` matters: if a service's `workflow` array is edited later
(a step renamed or added), existing applications must keep displaying the
workflow they were actually submitted under, not retroactively show a
different one.

### IntentQueryLog (optional — stretch, build only if core is done early)
```
rawQuery              String
predictedServiceId    String
confidenceScore       Number
wasCorrected          Boolean   (did the user end up picking a different service?)
createdAt
```

## 2. Folder structure

```
government-service/
├── config/db.js
├── models/
│   ├── GovernmentService.js
│   ├── GovernmentOffice.js
│   └── GovernmentApplication.js
├── repositories/
│   ├── serviceRepository.js
│   ├── officeRepository.js
│   └── applicationRepository.js
├── services/
│   ├── serviceCatalogService.js       (browse/search/category logic)
│   ├── officeService.js               (capability + distance matching)
│   ├── applicationService.js          (submit/track, uses provider)
│   └── assistantService.js            (calls ai-service, then serviceCatalogService)
├── providers/
│   ├── IGovernmentProvider.js         (interface)
│   └── MockNadraProvider.js
├── integrations/
│   └── identityClient.js              (wraps calls to identity-service's internal API, JWT-forwarding)
├── crawlers/
│   ├── BaseCrawler.js
│   └── DgipPassportCrawler.js         (single concrete subclass — see Section 5)
├── controllers/
│   ├── serviceController.js
│   ├── officeController.js
│   ├── applicationController.js
│   └── assistantController.js
├── middleware/
│   └── authMiddleware.js              (ported — same JWT_SECRET as every other service)
├── routes/
│   └── governmentRoutes.js
└── server.js
```

## 3. API surface (v1)

**Client-facing, reached through api-gateway (register `/government/*` in
gateway config the same way identity-service's `/identity/*` was registered):**
```
GET    /government/services                    list/search/filter (query params: category, search, tags)
GET    /government/services/:serviceId         full service detail
GET    /government/offices/nearby              query params: lat, lng, serviceId (required for capability match)
POST   /government/applications                submit application (JWT required, userId from token)
GET    /government/applications/:trackingId     get status + timeline (JWT required)
GET    /government/applications                 list current user's applications (JWT required)
POST   /government/assistant/query               { message } → { serviceId, confidence, service } (see Section 6)
```

**Ownership rule (decided, not left open):** `GET /government/applications/:trackingId`
requires the caller's JWT and must return 403 if `application.userId` does not
match the authenticated user's ID. A trackingId alone is a reference string, not
a secret — it must never be sufficient on its own to view another user's
application data.

**Internal, service-to-service only, never registered in the gateway:**
```
(none required from government-service's side in v1 — it is a consumer of
identity-service's internal API, not a provider of one to other services yet)
```

## 4. Office capability + distance matching (the differentiator feature)

`GET /government/offices/nearby?lat&lng&serviceId` must:
1. Filter to offices where `servicesSupported` includes the given `serviceId`
   — never return an office that can't actually process the requested
   service, even if it's the closest one.
2. Compute distance (haversine formula, no external API needed) from the
   given lat/lng to each matching office's `location`.
3. Sort by a simple weighted score: distance (primary), then
   `estimatedWaitTime`, then whether currently open (derived from
   `openingHours` vs current time) — hand-tuned weights, not a trained
   model (see AI section of the project context doc for why).
4. Return enough fields for both list view and map view in one response
   (don't make Flutter make two separate calls for the same data).

## 5. Crawler (Build order Stage 8 — do not start earlier)

**Target confirmed: `dgip.gov.pk`** (Directorate General of Immigration &
Passports — Ministry of Interior, Government of Pakistan), scoped to the
Passport section. Verified: plain server-rendered HTML (no JS-rendering
barrier), no login wall, no CAPTCHA, real `.gov.pk` domain.

**This must genuinely be a crawler, not a scraper wearing a crawler's
name.** A scraper extracts fixed fields from one known URL. A crawler
discovers and follows links across multiple pages. `BaseCrawler` here does
the latter: start from a small set of known entry pages, follow only links
matching an explicit allowlist pattern, visit each matched page, extract.
This is bounded discovery, not open-ended crawling across the whole site
(which would risk wandering into unrelated sections like Visa or
Immigration) — but it is real link traversal, not a single fixed fetch.

**Entry points:**
- `https://dgip.gov.pk/passport/ordinary-passport.php` (fees, requirements,
  validity, office timings — the main passport content page)
- `https://dgip.gov.pk/passport/types.php`
- `https://dgip.gov.pk/passport/process.php`
- `https://dgip.gov.pk/contactus/offices.php` (Regional Passport Office
  directory — real office data, feeds `GovernmentOffice`, not just
  `GovernmentService`)

**Link discovery rule:** from each entry page, follow only `<a>` hrefs
whose path starts with `/passport/` or `/contactus/` — an explicit
allowlist check in code, not "follow everything." Do not add other
sections of the site to the allowlist without deciding to first.

**Extraction targets:**
- Fee structure (normal/urgent/executive tiers, 5-year/10-year validity)
  → `GovernmentService.fees`
- Required documents, eligibility notes → `GovernmentService.requiredDocuments`/`eligibility`
- Processing time / validity duration → `GovernmentService.processingTime`
- Regional Passport Office entries (name, address if present, jurisdiction)
  → `GovernmentOffice` records with `servicesSupported` including the
  passport-related serviceIds

`BaseCrawler` implements the shared pipeline (fetch → extract → normalize →
saveToDb) with `axios` + `cheerio` (this site does not require `puppeteer`
— confirmed static HTML). Schedule with `node-cron`. Crawler-populated
`GovernmentService` records get `dataSource: "crawler"`; crawler-populated
offices can use the same field on `GovernmentOffice` if useful for
demoing, though it wasn't in the original office schema — add it there
too now that it's needed (see schema-evolution principle in the project
context doc — this is exactly the kind of deliberate, justified addition
that process is for). Every other service's data stays `dataSource:
"seed"` — architecturally identical, nothing about the API reveals which
is which.

Do not extend the allowlist to other DGIP sections (Visa, Immigration) or
to a second website in v1, regardless of how tempting — this was a
deliberate scope decision to protect the timeline, not an oversight.

## 6. Assistant / AI integration (Build order Stage 9 — after core, before Flutter)

`government-service` does not implement the classifier itself.
`POST /government/assistant/query`:
1. Receives `{ message }` from Flutter (via gateway).
2. Calls `ai-service`'s internal `POST /classify` endpoint directly
   (service-to-service, bypassing the gateway, same pattern as calling
   identity-service) with the raw message text.
3. Receives `{ serviceId, confidence }` back.
4. If confidence is above a threshold (pick something reasonable, e.g. 0.6,
   tune once real testing starts), fetches the full service record via
   `serviceCatalogService` and returns it alongside the prediction.
5. If confidence is low, returns a "not confident" response so Flutter can
   fall back to showing search results or asking a clarifying question,
   rather than confidently routing to the wrong service.
6. Optionally logs the query to `IntentQueryLog` if that collection was built.

`ai-service` itself (Python/FastAPI or Flask, its own tiny standalone
service, own port, no database needed for v1) is a separate build — not
part of this spec — but this is the exact contract `government-service`
expects from it: `POST /classify { text } → { serviceId, confidence }`.

## 7. Build order

1. `GovernmentService`, `GovernmentOffice`, `GovernmentApplication` schemas.
2. Repository layer for all three.
3. `serviceCatalogService` + controller/routes for browse/search/detail,
   backed by hand-written seed data for ~12 services (this is your working,
   demoable core — get it solid before anything else).
4. `officeService` (capability + distance matching per Section 4) + seed
   office data with realistic `servicesSupported` arrays.
5. `applicationService` + `IGovernmentProvider`/`MockNadraProvider`
   (Adapter pattern) — submit, generate trackingId, simulate status
   progression through the service's `workflow`.
6. Register `/government/*` routes in api-gateway.
7. Postman collection (Section 7 below covers the test cases) for
   everything up to this point —
   this is a hard gate. Do not proceed to the crawler or AI integration
   until this passes.
8. Crawler (Section 5) — one site, one subclass.
9. Assistant integration (Section 6) — requires `ai-service` to exist and
   expose `/classify` first; coordinate timing with that build.
10. Full Postman re-run including crawler-sourced data and the assistant
    endpoint.
11. Only then: Flutter screens for this module.

## 8. Postman test cases (covers Build order Stage 7; expand after Stage 9)

Core (before crawler/AI):
- List services (no filters)
- List services filtered by category
- Search services by tag/keyword
- Get one service detail by serviceId (found + not-found cases)
- Nearby offices for a serviceId with real matching offices (verify an
  office NOT supporting that service is excluded even if closer)
- Nearby offices for a serviceId with zero matching offices (empty result,
  not an error)
- Submit application (success, trackingId generated)
- Get application by trackingId (correct workflowSnapshot returned)
- List own applications (JWT required, only returns the caller's own)
- Invalid/missing JWT on protected routes (401)
- Cross-user access attempt on `GET /government/applications` (must only
  return the caller's own, never another user's)

After crawler + assistant integration:
- Crawler-sourced service record has correct `dataSource: "crawler"` and
  real (not seed) data
- Assistant query with a clear intent returns the right serviceId + service data
- Assistant query with an ambiguous/unrelated message returns the
  low-confidence fallback, not a wrong confident match

## 9. Explicitly out of scope for this stage

- A dedicated `Category` collection (plain string field is enough for now)
- More than one crawler subclass/site
- Appointment booking simulation, QR-based tokens, saved services,
  notifications — real Government Module ideas from the original project
  plan, genuinely future work, not v1
- Trained ML model for office ranking (hand-tuned formula instead — see
  Section 4)
- Trained ML model for document/photo quality (heuristic blur/resolution
  check instead, if built at all)
- `IntentQueryLog`-driven retraining loop (log the data now if time allows;
  actually retraining on it is future work)
