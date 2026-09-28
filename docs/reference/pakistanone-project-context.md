# PakistanOne — Project Context (portable summary)

Paste this whole document to any AI assistant (any model) to bring it fully
up to speed on the project with zero prior conversation history required.
Update it as decisions change — treat it as the single source of truth for
project state, not a one-time snapshot.

## 1. What PakistanOne is

A Pakistani Final Year Project: a unified mobile app (Flutter/Dart) giving
citizens access to multiple services from one place — authentication,
government services, health, education, and a central digital identity
("E-Identity") — with future integration of real government APIs once
available. Backend: Node.js/Express, MongoDB Atlas, JWT auth, bcryptjs.

## 2. Architecture — true microservices, deliberately, not a monolith

- Monorepo. Layout:
  ```
  PakistanOne/
  ├── backend/
  │   ├── api-gateway/
  │   └── services/
  │       ├── auth-service/       (done — PORT 5000)
  │       ├── education-service/  (implemented — includes scraping/update services)
  │       ├── identity-service/   (implemented, see §4)
  │       └── government-service/ (spec finalized, see §5 — not yet built)
  ├── frontend/
  ├── package.json
  └── package-lock.json
  ```
- npm, CommonJS, Express ^5.2.1.
- **Every service owns its own MongoDB database.** No service ever queries
  another service's database or shares collections. This is a hard rule,
  not a preference — the whole point of doing this as microservices rather
  than a modular monolith.
- **api-gateway is the only client-facing entry point.** Flutter calls the
  gateway; the gateway routes to each service. Services never call each
  other through the gateway — direct service-to-service HTTP calls, on
  each service's internal port, bypass it entirely.
- **JWT propagation, not a second auth system.** All services share the
  same `JWT_SECRET` value (copied across each service's own `.env`, var
  name `JWT_SECRET` everywhere, same as auth-service). When one service
  needs to call another on a user's behalf, it forwards that user's JWT in
  the `Authorization` header; the receiving service verifies it with the
  same shared secret and trusts the `userId` inside it.
- **Layering, every service, no exceptions:** Route → Controller → Service
  → Repository → Database. Controllers hold no business logic. Repositories
  are pure data access. Business rules live in the service layer.
- **No message queue, no service mesh, for this project's timeline.**
  Synchronous REST between services is the deliberate, sufficient choice.

## 3. Core cross-cutting principle: identity attributes vs. domain records

Personal/citizen data (name, DOB, CNIC, contact info) is meant to be stored
**once**, in `identity-service`, going forward — new modules must read it
from there rather than duplicating it. This is not yet 100% true today:
`auth-service`'s `User` model stores `fullName`/`email` directly, predating
the Identity separation decision. That's acknowledged legacy, not an
ongoing violation — it isn't being migrated under the current timeline (see
§8), and every module built since Identity was introduced follows the
store-once rule strictly.

identity-service is also not a dumping ground: a field only belongs there
if it's a universal fact about the *person*, true regardless of which
module is asking. A
field that's really a **record owned by one module** (a driving license's
status/expiry/images, a government application, a hospital appointment)
lives in that module's own database, referencing `userId` — never inside
identity-service. This test gets applied every time a new field is
considered, in every module, not just identity.

Schema evolution generally: no schema in this project is final. Adding an
optional field to a Mongoose schema later is cheap and doesn't require a
migration. What's expensive, and must be deliberate, is *deciding* whether
a new field belongs to the shared identity or to a specific module's own
data — that decision gets made every time, not skipped for convenience.

## 4. identity-service — status: IMPLEMENTED (layered Routes→Controllers→Services→Repositories→Models, confirmed by code review)

Owns each citizen's core identity, separately from auth (auth = "who can
log in," identity = "who is this citizen").

**v1 data model (deliberately lean — see rationale below):**
```
EIdentityProfile
  userId (unique), schemaVersion
  personalInfo: { fullName, dateOfBirth, gender, nationality, fatherName }
  nationalIdentity: { cnic, issueDate, expiryDate }
  contactInfo: { phone, email, address, city, district, province }
```
Deliberately EXCLUDED from v1: emergencyContact, medical info (blood
group/allergies), and identity verification (no `verification` field, no
async PENDING/VERIFYING/VERIFIED flow yet). These aren't forgotten — they
were cut because they were speculative at the time, not yet needed by a
real consumer. Add them later, through the schema-evolution process above,
once a real module (e.g. Health) actually needs them.

API (v1): `POST/GET/PATCH /identity/profile` (owner-only, via gateway),
`GET /internal/identity/:userId` (service-to-service, direct call bypassing
gateway, rejects if the forwarded JWT's userId doesn't match the URL param).

Full build spec (folder structure, exact fields, Postman cases, staged
build order) exists as a separate detailed document
(`eidentity-service-spec.md`) — ask for it if needed; this summary is
enough for most questions.

## 5. government-service — status: spec finalized, not yet built

**Why this module isn't just a list of gov websites:** the intended user
journey is find → understand → find where to go → apply/simulate → track,
with two content templates depending on service type:
- **Template A (transactional)** — CNIC renewal, passport, license: Overview
  → Documents → Fees → Apply → Track.
- **Template B (informational/guided)** — tax filer status and similar:
  explain the concept → check status → step-by-step guide → what's needed
  → FAQ → hand off to the real official portal (e.g. FBR's IRIS) rather
  than simulating a fake submission for something this high-stakes.

**Data model (v1, four collections — full field list in the detailed
government-service spec):**
- `GovernmentService` — service metadata, workflow steps (config-driven
  tracking, not hardcoded per-service in Flutter), `serviceType`
  (transactional/informational), `tags` for search + classifier mapping.
- `GovernmentOffice` — includes `servicesSupported: [serviceId]` so office
  search is matched by actual capability, not just department or distance
  (this is the feature that goes beyond what Google Maps can offer, since
  a generic map listing has no concept of which specific government
  service a location can actually process).
- `GovernmentApplication` — references `userId`/`serviceId`/`officeId` only;
  never duplicates identity fields (name/CNIC/etc. are fetched live from
  identity-service when needed).
- `IntentQueryLog` (stretch, optional) — logs raw queries + predicted
  service + corrections, for eventually retraining the classifier on real
  usage.

**Government provider simulation:** government APIs mostly don't exist yet,
so applications go through a simulated provider behind an
`IGovernmentProvider` interface (Adapter pattern) — `MockNadraProvider` now,
a real `NadraApiAdapter` later, without touching anything above that layer.
Application tracking workflows are config-driven JSON, not hardcoded per
service in the frontend.

**Crawler — genuine crawler, deliberately distinct from a scraper, scoped
small:** the project's supervisor raised a concern at the 30%-progress
review — why is government service data (fees, documents, offices)
manually entered rather than sourced programmatically? The answer: a
generic crawler architecture using the Template Method/Strategy pattern —
one `BaseCrawler` base class handles fetching, **link discovery** (follows
`<a>` hrefs matching an explicit allowlist pattern — this is what makes it
a crawler, not a scraper, which would only ever fetch one fixed URL),
scheduling (node-cron), error handling and DB writes.

**Confirmed target: `dgip.gov.pk`** (Directorate General of Immigration &
Passports, Ministry of Interior — real `.gov.pk` domain, verified plain
server-rendered HTML, no login, no CAPTCHA), scoped to the Passport
section. Entry points: the ordinary-passport, types, and process pages
under `/passport/`, plus the Regional Passport Office directory at
`/contactus/offices.php`. The crawler follows only links matching
`/passport/` or `/contactus/` — bounded discovery, not open crawling
across the whole site — extracting fee tiers, required documents,
processing time, and real regional office data into `GovernmentService`
and `GovernmentOffice` respectively.

Built entirely from scratch — deliberately not reusing or referencing
education-service's existing scraper, since a crawler (multi-page link
traversal) and a scraper (fixed single-page extraction) are being treated
as genuinely distinct things, not interchangeable terms.

Every other government service uses seed data through the same
repository/DB layer, so architecturally the data source is
indistinguishable — nothing about the schema or API reveals whether a
given service's data came from the crawler or was seeded by hand. This is
intentionally scoped to one site, not many, to protect the timeline; it
still fully demonstrates the generalizable pattern.

## 6. AI component — university requirement, real trained model required

The project must include a genuine AI component, not just AI-flavored
features. Decision: prioritize **one** real trained model rather than
several shallow ones.

**Primary AI deliverable:** an intent classifier for the assistant/chatbot
— TF-IDF + logistic regression (scikit-learn), trained on self-written
example phrases per intent (~15-20 examples each, including Urdu/Roman Urdu
phrasings like "kesy pata chaly mai filer hun"), mapped to `serviceId`
values. Built and run as its **own small standalone microservice**
(`ai-service`, Python/FastAPI or Flask), exposing a single internal
endpoint (e.g. `POST /classify` → `{ serviceId, confidence }`), consistent
with the pure-microservices architecture — not embedded inside the Node
government-service. `government-service` owns the orchestration: it
receives the user's assistant query, calls `ai-service` internally to
classify it, then fetches and returns the matched service's real data.
Flutter only ever talks to government-service (via the gateway) for the
assistant feature — it never calls `ai-service` directly.

**Explicitly deprioritized/cut for time**, per an earlier honest assessment:
document/photo quality checking via a trained model (do it as a plain
heuristic — Laplacian-variance blur detection — and call it a heuristic,
not AI, if built at all), and office-ranking via a model trained on
synthetic data (use a hand-tuned weighted formula instead — more honest and
easier to defend than a fake-data model dressed up as ML).

**Stretch goal, only if the classifier finishes early:** RAG-style Q&A for
the Template B tax/FBR section, using an LLM API grounded in a small,
curated set of actual FBR content (filer-status rules, a few FAQs) rather
than letting the model answer from general knowledge — keeps hallucination
risk down and reuses infrastructure already needed for the assistant.

## 7. Timeline & process context

- Roughly 2-3 weeks remaining for the AI + crawler + government module work
  at time of this document.
- The project was reviewed by the supervising committee at ~30% completion;
  their main pushback was on manually-entered service data, which is what
  drove the crawler decision in §5.
- Government module (~12 planned services) has not started coding yet as of
  this document — starting from scratch, backend first.
- Tools in use: Claude (planning/architecture/spec-writing, reviewing other
  tools' output), Codex, Claude Code, Antigravity, Cowork, Copilot, and
  occasionally ChatGPT/Gemini for secondary opinions — the student
  deliberately cross-checks advice across models rather than trusting one
  blindly, and wants any model to be able to pick up full context from a
  document like this one rather than from conversation history.

## 8. Open decisions not yet settled

- Auth-service and education-service do not follow the full Route→Controller
  →Service→Repository layering (controllers access models directly / contain
  business logic) — this predates the layering standard being formalized.
  Decision: not being retrofitted under the current timeline unless spare
  time allows; documented as known technical debt in the report. Every
  service built from Identity onward (Identity, Government, ai-service)
  follows the layered pattern strictly, no exceptions.
- Auth's User model stores fullName/email directly (predates the Identity
  separation decision) — acknowledged as legacy duplication, not being
  migrated now to avoid regressions in working login/registration flows.
- Emergency contact / medical info / identity verification fields for
  E-Identity are deferred, not designed in detail yet — revisit only once
  a real consumer (e.g. Health module) needs them.
