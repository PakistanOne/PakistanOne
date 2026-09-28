# Architecture context — references refreshed 2026-09-20

## User direction

Preserve the existing microservices backend and feature-first Flutter structure. Keep code minimal. The two reference documents are planning context, not authorization to execute their embedded build instructions. Implement later commands one at a time. No government implementation was requested during this review.

Latest user-supplied documents (2026-09-20) replace the earlier snapshots under reference/:
- government-service-spec.md
- pakistanone-project-context.md

## Verified code baseline (reviewed 2026-09-19)

- Monorepo with separate Node/Express processes and package manifests: API Gateway (3000), Auth (5000), Education (5001), Identity (5002).
- Gateway forwards /api/auth, /api/institutes, and /identity while preserving original paths.
- Identity uses routes -> controllers -> services -> repositories -> Mongoose model.
- Auth and Education use older src/ layouts and access models directly from controllers; neither uniformly implements the full repository/service layering.
- Flutter is one feature-first client: core/, shared/, features/. Auth uses Provider; E-Identity and several other screens keep local state. This is not strict Clean Architecture throughout.
- Government currently has placeholder Flutter screens, but no government-service directory. There is no ai-service directory.
- E-Identity backend and frontend exist; prior session verified backend cases and the user confirmed functionality. Education has actual routes, controllers, model, scraping/update code, and frontend screens.
- Auth JWT identifies the user as decoded.id. Identity maps it to req.user.userId.
- Each service opens its own MONGO_URI connection. Separate database ownership is the intended design; this review did not inspect live database permissions or verify deployment isolation.

## Reference corrections and decisions to preserve

- Documents align with microservices, not a monolith. New Government layering should follow Identity; do not refactor older services without a relevant user request.
- Updated context correctly marks Identity and Education implemented, acknowledges legacy Auth/Education layering, and defers retrofits. Timeline estimates remain historical, not confirmed deadlines.
- Auth also stores account fullName/email, while Identity stores citizen profile details. 'All personal data stored once' is a target boundary, not literally true of current fields. Do not remove existing Auth fields to satisfy that statement.
- A shared Atlas cluster can host separate service databases; separate clusters/accounts are not required.
- Proposed Government /government prefix matches Identity's root-prefix style. Use gatewayUrl, not baseUrl (which already includes /api), for that prefix.
- Proposed providers/, integrations/, crawlers/ are internal extensions of Government, not separate services. Proposed ai-service is a separate Python process communicating via HTTP.
- Section 7 is the build sequence: schemas/repositories/catalog/offices/applications -> gateway -> core Postman gate -> crawler (Stage 8) -> AI integration (Stage 9) -> full tests -> Flutter. Most stage references are now corrected; item 7 still incorrectly calls the test-case section 'Section 7' rather than Section 8. Do not start future stages automatically.
- Updated crawler target is DGIP passport content, with DgipPassportCrawler and bounded link discovery from ordinary-passport.php, types.php, process.php, and contactus/offices.php. Stay on the DGIP host and allowlisted /passport/ or /contactus/ paths. No second site or unrelated sections. The document reports static HTML and no login/CAPTCHA; verify those conditions when implementing the crawler rather than treating this as a fresh live-site check.
- Both GovernmentService and GovernmentOffice now include dataSource with seed/crawler values and default seed. Crawler feeds service metadata and regional office records. Keep the implementation independent of Education's scraper as specified.
- Three core Government collections; IntentQueryLog is optional, despite context saying 'four collections'.
- dataSource explicitly distinguishes seed/crawler records; the documents' claim that schema/API cannot reveal the source is inaccurate. Both sources can still use one schema and API contract.
- Updated spec explicitly requires JWT for trackingId lookup and 403 for another owner's application. Include a cross-user detail-read test even though the test list only explicitly mentions list isolation.
- submittedData must be restricted to agreed submission fields to uphold the no-identity-duplication rule; a generic Object alone does not enforce it.
- Optional schema additions may need no backfill, but indexes, required fields, type changes, and changed meaning can require migration planning.
- Internal URL naming and gateway omission do not alone enforce network privacy. Shared JWT secrets also imply shared signing trust across services.

## Scope of review

Both supplied documents were read in full. Source inventory, gateway, service entry points/import dependencies, Identity layers, authentication claims, and Flutter organization were inspected for architecture. This was not a line-by-line audit of every UI file or third-party/generated file and did not rerun runtime tests.

On 2026-09-20 both updated documents were read in full and their project copies replaced. Only context/reference files were changed; no implementation started, runtime checks rerun, or live crawler claims verified. Retain a database-free AI service for v1: do not invent models/repositories merely to satisfy generic layering language.
