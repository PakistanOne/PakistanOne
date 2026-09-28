# Government core acceptance gate

Status: PASSED on 2026-09-20. All 24 live gateway requests passed against the isolated `pakistanone_government_test` database. Response-only evidence and the direct persistence audit are stored in `docs/government-acceptance-results.json`.

## Files

- Import `PakistanOne_Government.postman_collection.json` from the project root into Postman (collection v2.1).
- `docs/government-postman-offices.json` contains two synthetic MongoDB Extended JSON fixtures, not real public offices.

## Required setup

1. Use an isolated government test database, for example `pakistanone_government_test`. Point the government service's local `MONGO_URI` to it; do not publish credentials. Keep Auth's JWT secret and Government's JWT secret identical. No other service should use this database.
2. Run `npm run seed` in `backend/services/government-service` against that test database to insert the 12 services. Do not change workflows while this collection is running.
3. Import the office fixture JSON into the test database's `governmentoffices` collection using MongoDB Compass. Verify BOTH fixture IDs exist with the listed coordinates and capabilities. On repeated runs reuse these fixtures; do not import duplicate IDs. No office in this test database should support `tax-filer-status`.
4. The nearby-office endpoint requires `lat`, `lng`, and `serviceId`; the collection expects the existing `{ success, data }` envelope, office `_id` and `servicesSupported` fields.
5. Start Auth, Government and the API Gateway using their normal commands. The collection sends every tested request to the gateway (`http://localhost:3000` by default), never directly to port 5003.
6. Log in as TWO distinct test users using the existing Auth flow. In a private local Postman environment set `ownerToken`, `otherToken`, `ownerUserId`, `otherUserId`. Tokens are bare JWT strings without the `Bearer ` prefix. User IDs must equal the tokens' Auth-issued `id` claim. Do not commit or share tokens. Set `baseUrl` only if your gateway URL differs.

## Run and interpret

Run the full collection in order using Collection Runner, one iteration. No request is skipped on purpose. Additional requests expand cases 8, 11 and 12 into independent checks. Runtime variables are cleared by request 01, so an old tracking ID cannot silently satisfy a fresh run. Do not shadow `trackingId`, `otherTrackingId`, `workflowAtSubmission` or `catalogBaseline` in the environment.

- Catalog assertions compare category/search results with the unfiltered baseline and require all 12 seed IDs. The default search is a Roman Urdu CNIC replacement tag.
- Office case 6 requires the capable fixture roughly 1.1 km away and excludes the incapable fixture at the exact search origin (zero distance). The fixture existence check is mandatory: absence of an unsupported fixture would otherwise produce a false-positive exclusion test. There is no public office inventory endpoint to verify its existence through HTTP.
- Case 7 uses the real informational service `tax-filer-status` with no matching office capability, rather than an invalid service ID.
- Every required nearby parameter is omitted in its own 400 test.
- Workflow is fetched immediately before submission, compared to the POST response and subsequently compared to the saved tracking response, not to a freshly fetched workflow. Concurrent catalog edits invalidate this test setup. This collection does not alter live catalog workflows.
- Two submissions deliberately include the other user's ID in the body. The saved owner must still be the token user. List requests also include a misleading `userId` query to verify it cannot change ownership scope.
- All three protected routes are checked with both missing and invalid JWTs. A second authenticated user must receive exactly 403, without application data, for the owner's known tracking ID.
- The privacy-boundary request includes legitimate fields plus synthetic `name`, `cnic`, and `dateOfBirth` values. It must be rejected with 400. After Newman finishes, the live runner queries MongoDB by the synthetic `privacyProbeId` and records the actual saved document (expected `null`) in the evidence file.

Each full run creates two simulated application records. Rerunning creates two more; test only against the isolated database. No automatic cleanup/deletion is performed.

The gate is passed only when all requests and assertions succeed with those fixtures and two distinct authenticated users. Save the Collection Runner result locally as evidence, without exporting secrets. Syntax validation and stubbed unit tests are NOT a substitute for this acceptance run.

## Current verification

- Government service was reachable on port 5003 and API Gateway on port 3000 during the acceptance run.
- All collection traffic used the gateway URL; the collection rejects direct port-5003 configuration.
- The live run executes 24 requests, including the identity-data persistence boundary check, with zero failures required.
- Two distinct synthetic principals used genuinely signed JWTs verified by the running Government service. This validates Government authorization and ownership isolation, but is not an Auth login-flow test.
- Focused local tests also cover capability filtering, haversine distance, distance/wait-time ordering, Pakistan-time opening hours and application authorization.
