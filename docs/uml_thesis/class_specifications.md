# Class specifications

The fields and methods below are derived from local source. `unspecified` means JavaScript does not declare the type. Mongoose-generated CRUD methods are omitted because they are library methods, not custom schema methods.

## FinanceBook
**Type:** Mongoose-generated model  
**Module:** Auth & finance  
**Source:** `backend/services/auth-service/src/models/FinanceBook.js`  
**Responsibility:** Persists FinanceBook documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- `userId: ObjectId` (schema field; JS visibility unspecified)
- `bills: [` (schema field; JS visibility unspecified)
- `entries: [` (schema field; JS visibility unspecified)
- `budgets: [` (schema field; JS visibility unspecified)
- `goals: [` (schema field; JS visibility unspecified)
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** association to User

## Otp
**Type:** Mongoose-generated model  
**Module:** Auth & finance  
**Source:** `backend/services/auth-service/src/models/Otp.js`  
**Responsibility:** Persists Otp documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- None declared.
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** association to User

## PaymentPlaceCache
**Type:** Mongoose-generated model  
**Module:** Auth & finance  
**Source:** `backend/services/auth-service/src/models/PaymentPlaceCache.js`  
**Responsibility:** Persists PaymentPlaceCache documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- `area: String` (schema field; JS visibility unspecified)
- `places: [` (schema field; JS visibility unspecified)
- `fetchedAt: Date` (schema field; JS visibility unspecified)
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** No selected direct class relationship established.

## ServiceRequest
**Type:** Mongoose-generated model  
**Module:** Auth & finance  
**Source:** `backend/services/auth-service/src/models/ServiceRequest.js`  
**Responsibility:** Persists ServiceRequest documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- None declared.
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** No selected direct class relationship established.

## User
**Type:** Mongoose-generated model  
**Module:** Auth & finance  
**Source:** `backend/services/auth-service/src/models/User.js`  
**Responsibility:** Persists User documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- None declared.
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** No selected direct class relationship established.

## UserPersonalization
**Type:** Mongoose-generated model  
**Module:** Auth & finance  
**Source:** `backend/services/auth-service/src/models/UserPersonalization.js`  
**Responsibility:** Persists UserPersonalization documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- None declared.
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** association to User

## CrawlerRun
**Type:** Mongoose-generated model  
**Module:** Government  
**Source:** `backend/services/government-service/models/CrawlerRun.js`  
**Responsibility:** Persists CrawlerRun documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- `sourceKey: String` (schema field; JS visibility unspecified)
- `sourceName: String` (schema field; JS visibility unspecified)
- `status: String` (schema field; JS visibility unspecified)
- `startedAt: Date` (schema field; JS visibility unspecified)
- `completedAt: Number` (schema field; JS visibility unspecified)
- `pagesVisited: Number` (schema field; JS visibility unspecified)
- `pagesFailed: Number` (schema field; JS visibility unspecified)
- `serviceUpdates: Number` (schema field; JS visibility unspecified)
- `officeUpdates: Number` (schema field; JS visibility unspecified)
- `failures: Array` (schema field; JS visibility unspecified)
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** No selected direct class relationship established.

## GovernmentApplication
**Type:** Mongoose-generated model  
**Module:** Government  
**Source:** `backend/services/government-service/models/GovernmentApplication.js`  
**Responsibility:** Persists GovernmentApplication documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- None declared.
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** dependency to GovernmentService

## GovernmentOffice
**Type:** Mongoose-generated model  
**Module:** Government  
**Source:** `backend/services/government-service/models/GovernmentOffice.js`  
**Responsibility:** Persists GovernmentOffice documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- None declared.
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** No selected direct class relationship established.

## GovernmentService
**Type:** Mongoose-generated model  
**Module:** Government  
**Source:** `backend/services/government-service/models/GovernmentService.js`  
**Responsibility:** Persists GovernmentService documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- None declared.
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** No selected direct class relationship established.

## GovernmentServiceSnapshot
**Type:** Mongoose-generated model  
**Module:** Government  
**Source:** `backend/services/government-service/models/GovernmentServiceSnapshot.js`  
**Responsibility:** Persists GovernmentServiceSnapshot documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- `serviceId: String` (schema field; JS visibility unspecified)
- `sourceKey: String` (schema field; JS visibility unspecified)
- `sourceName: String` (schema field; JS visibility unspecified)
- `priority: Number` (schema field; JS visibility unspecified)
- `payload: Mixed` (schema field; JS visibility unspecified)
- `fieldMeta: Mixed` (schema field; JS visibility unspecified)
- `lastSuccessAt: Date` (schema field; JS visibility unspecified)
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** dependency to GovernmentService

## OfficeFeedback
**Type:** Mongoose-generated model  
**Module:** Government  
**Source:** `backend/services/government-service/models/OfficeFeedback.js`  
**Responsibility:** Persists OfficeFeedback documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- `userId: String` (schema field; JS visibility unspecified)
- `officeId: ObjectId` (schema field; JS visibility unspecified)
- `serviceId: String` (schema field; JS visibility unspecified)
- `visited: Boolean` (schema field; JS visibility unspecified)
- `serviceAvailable: String` (schema field; JS visibility unspecified)
- `locationCorrect: String` (schema field; JS visibility unspecified)
- `correctionType: String` (schema field; JS visibility unspecified)
- `comment: String` (schema field; JS visibility unspecified)
- `corrections: String` (schema field; JS visibility unspecified)
- `reviewStatus: String` (schema field; JS visibility unspecified)
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** dependency to GovernmentOffice

## DocumentConsent
**Type:** Mongoose-generated model  
**Module:** Identity  
**Source:** `backend/services/identity-service/models/DocumentConsent.js`  
**Responsibility:** Persists DocumentConsent documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- `userId: String` (schema field; JS visibility unspecified)
- `serviceId: String` (schema field; JS visibility unspecified)
- `purpose: String` (schema field; JS visibility unspecified)
- `documentIds: ObjectId` (schema field; JS visibility unspecified)
- `expiresAt: Date` (schema field; JS visibility unspecified)
- `usedAt: Date` (schema field; JS visibility unspecified)
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** association to IdentityDocument

## EIdentityProfile
**Type:** Mongoose-generated model  
**Module:** Identity  
**Source:** `backend/services/identity-service/models/EIdentityProfile.js`  
**Responsibility:** Persists EIdentityProfile documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- None declared.
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** No selected direct class relationship established.

## IdentityDocument
**Type:** Mongoose-generated model  
**Module:** Identity  
**Source:** `backend/services/identity-service/models/IdentityDocument.js`  
**Responsibility:** Persists IdentityDocument documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- `userId: String` (schema field; JS visibility unspecified)
- `displayName: String` (schema field; JS visibility unspecified)
- `dedupeKey: [` (schema field; JS visibility unspecified)
- `files: [` (schema field; JS visibility unspecified)
- `extractedData: Mixed` (schema field; JS visibility unspecified)
- `verificationStatus: String` (schema field; JS visibility unspecified)
- `lastUsedAt: String` (schema field; JS visibility unspecified)
- `cnicReview: String` (schema field; JS visibility unspecified)
- `retentionExpiresAt: Number` (schema field; JS visibility unspecified)
- `retentionExtensionCount: Number` (schema field; JS visibility unspecified)
- `inUseUntil: Date` (schema field; JS visibility unspecified)
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** No selected direct class relationship established.

## IdentityNotification
**Type:** Mongoose-generated model  
**Module:** Identity  
**Source:** `backend/services/identity-service/models/IdentityNotification.js`  
**Responsibility:** Persists IdentityNotification documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- `userId: String` (schema field; JS visibility unspecified)
- `title: String` (schema field; JS visibility unspecified)
- `message: String` (schema field; JS visibility unspecified)
- `documentId: ObjectId` (schema field; JS visibility unspecified)
- `dedupeKey: String` (schema field; JS visibility unspecified)
- `readAt: Date` (schema field; JS visibility unspecified)
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** association to IdentityDocument

## HealthFacility
**Type:** Mongoose-generated model  
**Module:** Health  
**Source:** `backend/services/health-service/models/HealthFacility.js`  
**Responsibility:** Persists HealthFacility documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- `enum: String` (schema field; JS visibility unspecified)
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** No selected direct class relationship established.

## Hospital
**Type:** Mongoose-generated model  
**Module:** Health  
**Source:** `backend/services/health-service/models/Hospital.js`  
**Responsibility:** Persists Hospital documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- None declared.
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** No selected direct class relationship established.

## Medicine
**Type:** Mongoose-generated model  
**Module:** Health  
**Source:** `backend/services/health-service/models/Medicine.js`  
**Responsibility:** Persists Medicine documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- None declared.
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** No selected direct class relationship established.

## MedicineFeedback
**Type:** Mongoose-generated model  
**Module:** Health  
**Source:** `backend/services/health-service/models/MedicineFeedback.js`  
**Responsibility:** Persists MedicineFeedback documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- None declared.
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** association to Medicine

## Institute
**Type:** Mongoose-generated model  
**Module:** Education  
**Source:** `backend/services/education-service/src/models/Institute.js`  
**Responsibility:** Persists Institute documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- `name: String` (schema field; JS visibility unspecified)
- `category: String` (schema field; JS visibility unspecified)
- `address: String` (schema field; JS visibility unspecified)
- `area: String` (schema field; JS visibility unspecified)
- `city: String` (schema field; JS visibility unspecified)
- `province: String` (schema field; JS visibility unspecified)
- `country: String` (schema field; JS visibility unspecified)
- `contact: String` (schema field; JS visibility unspecified)
- `admissionsContact: String` (schema field; JS visibility unspecified)
- `website: String` (schema field; JS visibility unspecified)
- `imageUrl: String` (schema field; JS visibility unspecified)
- `email: String` (schema field; JS visibility unspecified)
- `latitude: Number` (schema field; JS visibility unspecified)
- `longitude: Number` (schema field; JS visibility unspecified)
- `programs: [` (schema field; JS visibility unspecified)
- `scholarships: [` (schema field; JS visibility unspecified)
- `admissionInfo: String` (schema field; JS visibility unspecified)
- `feeRange: String` (schema field; JS visibility unspecified)
- `lastDateToApply: String` (schema field; JS visibility unspecified)
- `admissionOpenDate: Date` (schema field; JS visibility unspecified)
- `lastDateToApplyDate: Date` (schema field; JS visibility unspecified)
- `entryTestDate: Date` (schema field; JS visibility unspecified)
- `meritListDate: Date` (schema field; JS visibility unspecified)
- `admissionStatus: String` (schema field; JS visibility unspecified)
- `applicationPortalUrl: String` (schema field; JS visibility unspecified)
- `admissionUpdates: [` (schema field; JS visibility unspecified)
- `feeStructure: [` (schema field; JS visibility unspecified)
- `coursesOffered: [` (schema field; JS visibility unspecified)
- `timings: Object` (schema field; JS visibility unspecified)
- `scrapingMetadata: Object` (schema field; JS visibility unspecified)
- `source: Object` (schema field; JS visibility unspecified)
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** No selected direct class relationship established.

## AlertDevice
**Type:** Mongoose-generated model  
**Module:** Alerts & safety  
**Source:** `backend/services/alerts-service/src/models/AlertDevice.js`  
**Responsibility:** Persists AlertDevice documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- `ownerId: String` (schema field; JS visibility unspecified)
- `nearbyLocation: String` (schema field; JS visibility unspecified)
- `nearbyExpiresAt: Date` (schema field; JS visibility unspecified)
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** No selected direct class relationship established.

## AlertInteraction
**Type:** Mongoose-generated model  
**Module:** Alerts & safety  
**Source:** `backend/services/alerts-service/src/models/AlertInteraction.js`  
**Responsibility:** Persists AlertInteraction documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- `announcementId: ObjectId` (schema field; JS visibility unspecified)
- `actorId: String` (schema field; JS visibility unspecified)
- `kind: String` (schema field; JS visibility unspecified)
- `text: String` (schema field; JS visibility unspecified)
- `reason: String` (schema field; JS visibility unspecified)
- `rating: String` (schema field; JS visibility unspecified)
- `status: String` (schema field; JS visibility unspecified)
- `reviewedBy: String` (schema field; JS visibility unspecified)
- `reviewedAt: Date` (schema field; JS visibility unspecified)
- `decisionNote: String` (schema field; JS visibility unspecified)
- `dedupeKey: String` (schema field; JS visibility unspecified)
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** association to Announcement

## AlertPreferences
**Type:** Mongoose-generated model  
**Module:** Alerts & safety  
**Source:** `backend/services/alerts-service/src/models/AlertPreferences.js`  
**Responsibility:** Persists AlertPreferences documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- `pushEnabled: Boolean` (schema field; JS visibility unspecified)
- `locationEnabled: Boolean` (schema field; JS visibility unspecified)
- `historyHiddenBefore: Date` (schema field; JS visibility unspecified)
- `places: Array` (schema field; JS visibility unspecified)
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** No selected direct class relationship established.

## Announcement
**Type:** Mongoose-generated model  
**Module:** Alerts & safety  
**Source:** `backend/services/alerts-service/src/models/Announcement.js`  
**Responsibility:** Persists Announcement documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- `ownerId: String` (schema field; JS visibility unspecified)
- `submissionKey: String` (schema field; JS visibility unspecified)
- `fingerprint: String` (schema field; JS visibility unspecified)
- `kind: String` (schema field; JS visibility unspecified)
- `category: String` (schema field; JS visibility unspecified)
- `title: String` (schema field; JS visibility unspecified)
- `description: String` (schema field; JS visibility unspecified)
- `audience: String` (schema field; JS visibility unspecified)
- `anonymous: Boolean` (schema field; JS visibility unspecified)
- `radiusKm: String` (schema field; JS visibility unspecified)
- `status: String` (schema field; JS visibility unspecified)
- `attachments: Array` (schema field; JS visibility unspecified)
- `reviewedBy: String` (schema field; JS visibility unspecified)
- `reviewedAt: Date` (schema field; JS visibility unspecified)
- `publishedAt: Date` (schema field; JS visibility unspecified)
- `pushAfter: Date` (schema field; JS visibility unspecified)
- `pushAttempts: Number` (schema field; JS visibility unspecified)
- `verificationVotes: Object` (schema field; JS visibility unspecified)
- `rejectionReason: String` (schema field; JS visibility unspecified)
- `audit: Array` (schema field; JS visibility unspecified)
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** No selected direct class relationship established.

## SafetyNetwork
**Type:** Mongoose-generated model  
**Module:** Alerts & safety  
**Source:** `backend/services/alerts-service/src/models/SafetyNetwork.js`  
**Responsibility:** Persists SafetyNetwork documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- `ownerId: String` (schema field; JS visibility unspecified)
- `revision: Number` (schema field; JS visibility unspecified)
- `contacts: Array` (schema field; JS visibility unspecified)
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** No selected direct class relationship established.

## SosSession
**Type:** Mongoose-generated model  
**Module:** Alerts & safety  
**Source:** `backend/services/alerts-service/src/models/SosSession.js`  
**Responsibility:** Persists SosSession documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- `ownerId: String` (schema field; JS visibility unspecified)
- `key: String` (schema field; JS visibility unspecified)
- `shareLocation: String` (schema field; JS visibility unspecified)
- `status: String` (schema field; JS visibility unspecified)
- `expiresAt: Date` (schema field; JS visibility unspecified)
- `endedAt: Number` (schema field; JS visibility unspecified)
- `recipients: Number` (schema field; JS visibility unspecified)
- `locationSequence: Number` (schema field; JS visibility unspecified)
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** dependency to SafetyNetwork

## VerificationNetwork
**Type:** Mongoose-generated model  
**Module:** Alerts & safety  
**Source:** `backend/services/alerts-service/src/models/VerificationNetwork.js`  
**Responsibility:** Persists VerificationNetwork documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- `members: Array` (schema field; JS visibility unspecified)
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** No selected direct class relationship established.

## AsmaUlHusna
**Type:** Mongoose-generated model  
**Module:** Islamic  
**Source:** `backend/services/islamic-service/src/models/AsmaUlHusna.js`  
**Responsibility:** Persists AsmaUlHusna documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- None declared.
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** No selected direct class relationship established.

## Azkar
**Type:** Mongoose-generated model  
**Module:** Islamic  
**Source:** `backend/services/islamic-service/src/models/Azkar.js`  
**Responsibility:** Persists Azkar documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- None declared.
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** No selected direct class relationship established.

## JamaatTiming
**Type:** Mongoose-generated model  
**Module:** Islamic  
**Source:** `backend/services/islamic-service/src/models/JamaatTiming.js`  
**Responsibility:** Persists JamaatTiming documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- None declared.
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** association to Mosque, association to MosqueManager

## ManagerRating
**Type:** Mongoose-generated model  
**Module:** Islamic  
**Source:** `backend/services/islamic-service/src/models/ManagerRating.js`  
**Responsibility:** Persists ManagerRating documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- None declared.
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** association to MosqueManager, association to Mosque

## Mosque
**Type:** Mongoose-generated model  
**Module:** Islamic  
**Source:** `backend/services/islamic-service/src/models/Mosque.js`  
**Responsibility:** Persists Mosque documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- None declared.
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** No selected direct class relationship established.

## MosqueManager
**Type:** Mongoose-generated model  
**Module:** Islamic  
**Source:** `backend/services/islamic-service/src/models/MosqueManager.js`  
**Responsibility:** Persists MosqueManager documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- None declared.
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** association to Mosque

## PrayerTiming
**Type:** Mongoose-generated model  
**Module:** Islamic  
**Source:** `backend/services/islamic-service/src/models/PrayerTiming.js`  
**Responsibility:** Persists PrayerTiming documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- None declared.
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** No selected direct class relationship established.

## ProphetName
**Type:** Mongoose-generated model  
**Module:** Islamic  
**Source:** `backend/services/islamic-service/src/models/ProphetName.js`  
**Responsibility:** Persists ProphetName documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- None declared.
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** No selected direct class relationship established.

## SilentModeSubscription
**Type:** Mongoose-generated model  
**Module:** Islamic  
**Source:** `backend/services/islamic-service/src/models/SilentModeSubscription.js`  
**Responsibility:** Persists SilentModeSubscription documents  
**Parent:** none declared  
**Note:** No custom schema instance methods declared; standard Mongoose operations are library-provided.

**Attributes (selected top-level fields):**
- None declared.
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** association to Mosque

## ValidationError
**Type:** Concrete JavaScript class  
**Module:** Government  
**Source:** `backend/services/government-service/services/applicationService.js`  
**Responsibility:** Implements ValidationError behavior  
**Parent:** Error  
**Note:** Parameter/return types unspecified where source has no type annotations.

**Attributes (selected top-level fields):**
- None declared.
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** No selected direct class relationship established.

## NotFoundError
**Type:** Concrete JavaScript class  
**Module:** Government  
**Source:** `backend/services/government-service/services/applicationService.js`  
**Responsibility:** Implements NotFoundError behavior  
**Parent:** Error  
**Note:** Parameter/return types unspecified where source has no type annotations.

**Attributes (selected top-level fields):**
- None declared.
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** No selected direct class relationship established.

## ForbiddenError
**Type:** Concrete JavaScript class  
**Module:** Government  
**Source:** `backend/services/government-service/services/applicationService.js`  
**Responsibility:** Implements ForbiddenError behavior  
**Parent:** Error  
**Note:** Parameter/return types unspecified where source has no type annotations.

**Attributes (selected top-level fields):**
- None declared.
**Declared methods:**
- None; Mongoose persistence operations are inherited from the library.
**Relationships:** No selected direct class relationship established.

## ApplicationService
**Type:** Concrete JavaScript class  
**Module:** Government  
**Source:** `backend/services/government-service/services/applicationService.js`  
**Responsibility:** Implements ApplicationService behavior  
**Parent:** none declared  
**Note:** Parameter/return types unspecified where source has no type annotations.

**Attributes (selected top-level fields):**
- `provider: unspecified` (public (JS convention))
**Declared methods:**
- `constructor(provider): unspecified` — sync; public (JS convention); `backend/services/government-service/services/applicationService.js`
- `submitApplication(userId, serviceId, officeId, submittedData = {}): unspecified` — async; public (JS convention); `backend/services/government-service/services/applicationService.js`
- `prepareApplication(userId, payload, authorization): unspecified` — async; public (JS convention); `backend/services/government-service/services/applicationService.js`
- `getApplicationByTrackingId(trackingId, requestingUserId): unspecified` — async; public (JS convention); `backend/services/government-service/services/applicationService.js`
- `getApplicationsByUser(userId): unspecified` — sync; public (JS convention); `backend/services/government-service/services/applicationService.js`
**Relationships:** association to IGovernmentProvider

## IGovernmentProvider
**Type:** Base contract class (not JS interface)  
**Module:** Government  
**Source:** `backend/services/government-service/providers/IGovernmentProvider.js`  
**Responsibility:** Implements IGovernmentProvider behavior  
**Parent:** none declared  
**Note:** Parameter/return types unspecified where source has no type annotations.

**Attributes (selected top-level fields):**
- None declared.
**Declared methods:**
- `submitApplication(serviceId, submittedData): unspecified` — async; public (JS convention); `backend/services/government-service/providers/IGovernmentProvider.js`
- `getStatus(providerReference): unspecified` — async; public (JS convention); `backend/services/government-service/providers/IGovernmentProvider.js`
**Relationships:** No selected direct class relationship established.

## MockNadraProvider
**Type:** Concrete JavaScript class  
**Module:** Government  
**Source:** `backend/services/government-service/providers/MockNadraProvider.js`  
**Responsibility:** Implements MockNadraProvider behavior  
**Parent:** IGovernmentProvider  
**Note:** Parameter/return types unspecified where source has no type annotations.

**Attributes (selected top-level fields):**
- `statuses: unspecified` (public (JS convention))
**Declared methods:**
- `constructor(): unspecified` — sync; public (JS convention); `backend/services/government-service/providers/MockNadraProvider.js`
- `submitApplication(serviceId, submittedData): unspecified` — async; public (JS convention); `backend/services/government-service/providers/MockNadraProvider.js`
- `getStatus(providerReference): unspecified` — async; public (JS convention); `backend/services/government-service/providers/MockNadraProvider.js`
**Relationships:** generalization to IGovernmentProvider

## BaseCrawler
**Type:** Concrete JavaScript class  
**Module:** Government  
**Source:** `backend/services/government-service/crawlers/BaseCrawler.js`  
**Responsibility:** Implements BaseCrawler behavior  
**Parent:** none declared  
**Note:** Parameter/return types unspecified where source has no type annotations.

**Attributes (selected top-level fields):**
- `sourceKey: unspecified` (public (JS convention))
- `sourceName: unspecified` (public (JS convention))
- `entryPoints: unspecified` (public (JS convention))
- `allowlistPattern: unspecified` (public (JS convention))
- `allowedHost: unspecified` (public (JS convention))
- `collections: unspecified` (public (JS convention))
- `maxPages: unspecified` (public (JS convention))
- `delayMs: unspecified` (public (JS convention))
- `freshnessDays: unspecified` (public (JS convention))
- `snapshotRepository: unspecified` (public (JS convention))
- `currentUrl: unspecified` (public (JS convention))
**Declared methods:**
- `constructor({ sourceKey, sourceName, entryPoints, allowlistPattern, allowedHost, collections,
    maxPages = 40, delayMs = 250, freshnessDays = 30, snapshotRepository = crawlerRepository }): unspecified` — sync; public (JS convention); `backend/services/government-service/crawlers/BaseCrawler.js`
- `fetchPage(url): unspecified` — async; public (JS convention); `backend/services/government-service/crawlers/BaseCrawler.js`
- `discoverLinks(html, baseUrl, allowlistPattern = this.allowlistPattern): unspecified` — sync; public (JS convention); `backend/services/government-service/crawlers/BaseCrawler.js`
- `extract(): unspecified` — sync; public (JS convention); `backend/services/government-service/crawlers/BaseCrawler.js`
- `normalize(): unspecified` — sync; public (JS convention); `backend/services/government-service/crawlers/BaseCrawler.js`
- `saveToDb(data, targetCollection): unspecified` — async; public (JS convention); `backend/services/government-service/crawlers/BaseCrawler.js`
- `crawl(): unspecified` — async; public (JS convention); `backend/services/government-service/crawlers/BaseCrawler.js`
**Relationships:** No selected direct class relationship established.

## DgipPassportCrawler
**Type:** Concrete JavaScript class  
**Module:** Government  
**Source:** `backend/services/government-service/crawlers/DgipPassportCrawler.js`  
**Responsibility:** Implements DgipPassportCrawler behavior  
**Parent:** BaseCrawler  
**Note:** Parameter/return types unspecified where source has no type annotations.

**Attributes (selected top-level fields):**
- None declared.
**Declared methods:**
- `constructor(options = {}): unspecified` — sync; public (JS convention); `backend/services/government-service/crawlers/DgipPassportCrawler.js`
- `extract(html, url): unspecified` — sync; public (JS convention); `backend/services/government-service/crawlers/DgipPassportCrawler.js`
- `extractOrdinaryPassport($): unspecified` — sync; public (JS convention); `backend/services/government-service/crawlers/DgipPassportCrawler.js`
- `extractProcess($): unspecified` — sync; public (JS convention); `backend/services/government-service/crawlers/DgipPassportCrawler.js`
- `extractOffices($): unspecified` — sync; public (JS convention); `backend/services/government-service/crawlers/DgipPassportCrawler.js`
- `normalize(rawData, url): unspecified` — sync; public (JS convention); `backend/services/government-service/crawlers/DgipPassportCrawler.js`
**Relationships:** generalization to BaseCrawler

## StructuredOfficialCrawler
**Type:** Concrete JavaScript class  
**Module:** Government  
**Source:** `backend/services/government-service/crawlers/StructuredOfficialCrawler.js`  
**Responsibility:** Implements StructuredOfficialCrawler behavior  
**Parent:** BaseCrawler  
**Note:** Parameter/return types unspecified where source has no type annotations.

**Attributes (selected top-level fields):**
- `pages: unspecified` (public (JS convention))
**Declared methods:**
- `constructor({ sourceKey, sourceName, allowedHost, pages, freshnessDays = 30, ...options }): unspecified` — sync; public (JS convention); `backend/services/government-service/crawlers/StructuredOfficialCrawler.js`
- `discoverLinks(): unspecified` — sync; public (JS convention); `backend/services/government-service/crawlers/StructuredOfficialCrawler.js`
- `extract(html, url): unspecified` — sync; public (JS convention); `backend/services/government-service/crawlers/StructuredOfficialCrawler.js`
- `normalize(rawData, url): unspecified` — sync; public (JS convention); `backend/services/government-service/crawlers/StructuredOfficialCrawler.js`
**Relationships:** generalization to BaseCrawler

## AyubHospitalCrawler
**Type:** Concrete JavaScript class  
**Module:** Health  
**Source:** `backend/services/health-service/crawlers/AyubHospitalCrawler.js`  
**Responsibility:** Implements AyubHospitalCrawler behavior  
**Parent:** none declared  
**Note:** Parameter/return types unspecified where source has no type annotations.

**Attributes (selected top-level fields):**
- None declared.
**Declared methods:**
- `crawl(): unspecified` — async; public (JS convention); `backend/services/health-service/crawlers/AyubHospitalCrawler.js`
**Relationships:** No selected direct class relationship established.

## JinnahHospitalCrawler
**Type:** Concrete JavaScript class  
**Module:** Health  
**Source:** `backend/services/health-service/crawlers/JinnahHospitalCrawler.js`  
**Responsibility:** Implements JinnahHospitalCrawler behavior  
**Parent:** none declared  
**Note:** Parameter/return types unspecified where source has no type annotations.

**Attributes (selected top-level fields):**
- `url: unspecified` (public (JS convention))
**Declared methods:**
- `constructor(): unspecified` — sync; public (JS convention); `backend/services/health-service/crawlers/JinnahHospitalCrawler.js`
- `crawl(): unspecified` — async; public (JS convention); `backend/services/health-service/crawlers/JinnahHospitalCrawler.js`
- `extract(html): unspecified` — sync; public (JS convention); `backend/services/health-service/crawlers/JinnahHospitalCrawler.js`
**Relationships:** No selected direct class relationship established.

## MedicineCrawler
**Type:** Concrete JavaScript class  
**Module:** Health  
**Source:** `backend/services/health-service/crawlers/MedicineCrawler.js`  
**Responsibility:** Implements MedicineCrawler behavior  
**Parent:** none declared  
**Note:** Parameter/return types unspecified where source has no type annotations.

**Attributes (selected top-level fields):**
- `baseUrl: unspecified` (public (JS convention))
- `targetMedicines: unspecified` (public (JS convention))
- `maxPerMedicine: unspecified` (public (JS convention))
- `client: unspecified` (public (JS convention))
**Declared methods:**
- `constructor(): unspecified` — sync; public (JS convention); `backend/services/health-service/crawlers/MedicineCrawler.js`
- `cleanText(value = ''): unspecified` — sync; public (JS convention); `backend/services/health-service/crawlers/MedicineCrawler.js`
- `parsePrice(value = ''): unspecified` — sync; public (JS convention); `backend/services/health-service/crawlers/MedicineCrawler.js`
- `parseMedicines(html, sourceUrl): unspecified` — sync; public (JS convention); `backend/services/health-service/crawlers/MedicineCrawler.js`
- `fetchPage(page): unspecified` — async; public (JS convention); `backend/services/health-service/crawlers/MedicineCrawler.js`
- `createResultsObject(): unspecified` — sync; public (JS convention); `backend/services/health-service/crawlers/MedicineCrawler.js`
- `allTargetsComplete(results): unspecified` — sync; public (JS convention); `backend/services/health-service/crawlers/MedicineCrawler.js`
- `alreadyExists(results, formula, medicine): unspecified` — sync; public (JS convention); `backend/services/health-service/crawlers/MedicineCrawler.js`
- `crawlAll({
    maxPages = 1078,
  } = {}): unspecified` — async; public (JS convention); `backend/services/health-service/crawlers/MedicineCrawler.js`
- `printResults(results): unspecified` — sync; public (JS convention); `backend/services/health-service/crawlers/MedicineCrawler.js`
**Relationships:** No selected direct class relationship established.

## ServiceError
**Type:** Concrete JavaScript class  
**Module:** Shared auth  
**Source:** `backend/shared/authSession.js`  
**Responsibility:** Implements ServiceError behavior  
**Parent:** Error  
**Note:** Parameter/return types unspecified where source has no type annotations.

**Attributes (selected top-level fields):**
- `status: unspecified` (public (JS convention))
- `code: unspecified` (public (JS convention))
**Declared methods:**
- `constructor(status, code, message): unspecified` — sync; public (JS convention); `backend/shared/authSession.js`
**Relationships:** No selected direct class relationship established.
