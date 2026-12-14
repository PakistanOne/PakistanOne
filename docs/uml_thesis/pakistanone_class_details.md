# PakistanOne class details

Automated extraction from the local source. Types left null when not declared. Review the validation report before diagram generation.

## FinanceBook — `backend/services/auth-service/src/models/FinanceBook.js`
Type: Mongoose-generated model; module: Auth & finance; parent: none.
Attributes:
- `userId: ObjectId` — `backend/services/auth-service/src/models/FinanceBook.js`
- `bills: [` — `backend/services/auth-service/src/models/FinanceBook.js`
- `entries: [` — `backend/services/auth-service/src/models/FinanceBook.js`
- `budgets: [` — `backend/services/auth-service/src/models/FinanceBook.js`
- `goals: [` — `backend/services/auth-service/src/models/FinanceBook.js`
Methods:
- No application-defined methods extracted.

## Otp — `backend/services/auth-service/src/models/Otp.js`
Type: Mongoose-generated model; module: Auth & finance; parent: none.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## PaymentPlaceCache — `backend/services/auth-service/src/models/PaymentPlaceCache.js`
Type: Mongoose-generated model; module: Auth & finance; parent: none.
Attributes:
- `area: String` — `backend/services/auth-service/src/models/PaymentPlaceCache.js`
- `places: [` — `backend/services/auth-service/src/models/PaymentPlaceCache.js`
- `fetchedAt: Date` — `backend/services/auth-service/src/models/PaymentPlaceCache.js`
Methods:
- No application-defined methods extracted.

## ServiceRequest — `backend/services/auth-service/src/models/ServiceRequest.js`
Type: Mongoose-generated model; module: Auth & finance; parent: none.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## User — `backend/services/auth-service/src/models/User.js`
Type: Mongoose-generated model; module: Auth & finance; parent: none.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## UserPersonalization — `backend/services/auth-service/src/models/UserPersonalization.js`
Type: Mongoose-generated model; module: Auth & finance; parent: none.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## CrawlerRun — `backend/services/government-service/models/CrawlerRun.js`
Type: Mongoose-generated model; module: Government; parent: none.
Attributes:
- `sourceKey: String` — `backend/services/government-service/models/CrawlerRun.js`
- `sourceName: String` — `backend/services/government-service/models/CrawlerRun.js`
- `status: String` — `backend/services/government-service/models/CrawlerRun.js`
- `startedAt: Date` — `backend/services/government-service/models/CrawlerRun.js`
- `completedAt: Number` — `backend/services/government-service/models/CrawlerRun.js`
- `pagesVisited: Number` — `backend/services/government-service/models/CrawlerRun.js`
- `pagesFailed: Number` — `backend/services/government-service/models/CrawlerRun.js`
- `serviceUpdates: Number` — `backend/services/government-service/models/CrawlerRun.js`
- `officeUpdates: Number` — `backend/services/government-service/models/CrawlerRun.js`
- `failures: Array` — `backend/services/government-service/models/CrawlerRun.js`
Methods:
- No application-defined methods extracted.

## GovernmentApplication — `backend/services/government-service/models/GovernmentApplication.js`
Type: Mongoose-generated model; module: Government; parent: none.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## GovernmentOffice — `backend/services/government-service/models/GovernmentOffice.js`
Type: Mongoose-generated model; module: Government; parent: none.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## GovernmentService — `backend/services/government-service/models/GovernmentService.js`
Type: Mongoose-generated model; module: Government; parent: none.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## GovernmentServiceSnapshot — `backend/services/government-service/models/GovernmentServiceSnapshot.js`
Type: Mongoose-generated model; module: Government; parent: none.
Attributes:
- `serviceId: String` — `backend/services/government-service/models/GovernmentServiceSnapshot.js`
- `sourceKey: String` — `backend/services/government-service/models/GovernmentServiceSnapshot.js`
- `sourceName: String` — `backend/services/government-service/models/GovernmentServiceSnapshot.js`
- `priority: Number` — `backend/services/government-service/models/GovernmentServiceSnapshot.js`
- `payload: Mixed` — `backend/services/government-service/models/GovernmentServiceSnapshot.js`
- `fieldMeta: Mixed` — `backend/services/government-service/models/GovernmentServiceSnapshot.js`
- `lastSuccessAt: Date` — `backend/services/government-service/models/GovernmentServiceSnapshot.js`
Methods:
- No application-defined methods extracted.

## OfficeFeedback — `backend/services/government-service/models/OfficeFeedback.js`
Type: Mongoose-generated model; module: Government; parent: none.
Attributes:
- `userId: String` — `backend/services/government-service/models/OfficeFeedback.js`
- `officeId: ObjectId` — `backend/services/government-service/models/OfficeFeedback.js`
- `serviceId: String` — `backend/services/government-service/models/OfficeFeedback.js`
- `visited: Boolean` — `backend/services/government-service/models/OfficeFeedback.js`
- `serviceAvailable: String` — `backend/services/government-service/models/OfficeFeedback.js`
- `locationCorrect: String` — `backend/services/government-service/models/OfficeFeedback.js`
- `correctionType: String` — `backend/services/government-service/models/OfficeFeedback.js`
- `comment: String` — `backend/services/government-service/models/OfficeFeedback.js`
- `corrections: String` — `backend/services/government-service/models/OfficeFeedback.js`
- `reviewStatus: String` — `backend/services/government-service/models/OfficeFeedback.js`
Methods:
- No application-defined methods extracted.

## DocumentConsent — `backend/services/identity-service/models/DocumentConsent.js`
Type: Mongoose-generated model; module: Identity; parent: none.
Attributes:
- `userId: String` — `backend/services/identity-service/models/DocumentConsent.js`
- `serviceId: String` — `backend/services/identity-service/models/DocumentConsent.js`
- `purpose: String` — `backend/services/identity-service/models/DocumentConsent.js`
- `documentIds: ObjectId` — `backend/services/identity-service/models/DocumentConsent.js`
- `expiresAt: Date` — `backend/services/identity-service/models/DocumentConsent.js`
- `usedAt: Date` — `backend/services/identity-service/models/DocumentConsent.js`
Methods:
- No application-defined methods extracted.

## EIdentityProfile — `backend/services/identity-service/models/EIdentityProfile.js`
Type: Mongoose-generated model; module: Identity; parent: none.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## IdentityDocument — `backend/services/identity-service/models/IdentityDocument.js`
Type: Mongoose-generated model; module: Identity; parent: none.
Attributes:
- `userId: String` — `backend/services/identity-service/models/IdentityDocument.js`
- `displayName: String` — `backend/services/identity-service/models/IdentityDocument.js`
- `dedupeKey: [` — `backend/services/identity-service/models/IdentityDocument.js`
- `files: [` — `backend/services/identity-service/models/IdentityDocument.js`
- `extractedData: Mixed` — `backend/services/identity-service/models/IdentityDocument.js`
- `verificationStatus: String` — `backend/services/identity-service/models/IdentityDocument.js`
- `lastUsedAt: String` — `backend/services/identity-service/models/IdentityDocument.js`
- `cnicReview: String` — `backend/services/identity-service/models/IdentityDocument.js`
- `retentionExpiresAt: Number` — `backend/services/identity-service/models/IdentityDocument.js`
- `retentionExtensionCount: Number` — `backend/services/identity-service/models/IdentityDocument.js`
- `inUseUntil: Date` — `backend/services/identity-service/models/IdentityDocument.js`
Methods:
- No application-defined methods extracted.

## IdentityNotification — `backend/services/identity-service/models/IdentityNotification.js`
Type: Mongoose-generated model; module: Identity; parent: none.
Attributes:
- `userId: String` — `backend/services/identity-service/models/IdentityNotification.js`
- `title: String` — `backend/services/identity-service/models/IdentityNotification.js`
- `message: String` — `backend/services/identity-service/models/IdentityNotification.js`
- `documentId: ObjectId` — `backend/services/identity-service/models/IdentityNotification.js`
- `dedupeKey: String` — `backend/services/identity-service/models/IdentityNotification.js`
- `readAt: Date` — `backend/services/identity-service/models/IdentityNotification.js`
Methods:
- No application-defined methods extracted.

## HealthFacility — `backend/services/health-service/models/HealthFacility.js`
Type: Mongoose-generated model; module: Health; parent: none.
Attributes:
- `enum: String` — `backend/services/health-service/models/HealthFacility.js`
Methods:
- No application-defined methods extracted.

## Hospital — `backend/services/health-service/models/Hospital.js`
Type: Mongoose-generated model; module: Health; parent: none.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## Medicine — `backend/services/health-service/models/Medicine.js`
Type: Mongoose-generated model; module: Health; parent: none.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## MedicineFeedback — `backend/services/health-service/models/MedicineFeedback.js`
Type: Mongoose-generated model; module: Health; parent: none.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## Institute — `backend/services/education-service/src/models/Institute.js`
Type: Mongoose-generated model; module: Education; parent: none.
Attributes:
- `name: String` — `backend/services/education-service/src/models/Institute.js`
- `category: String` — `backend/services/education-service/src/models/Institute.js`
- `address: String` — `backend/services/education-service/src/models/Institute.js`
- `area: String` — `backend/services/education-service/src/models/Institute.js`
- `city: String` — `backend/services/education-service/src/models/Institute.js`
- `province: String` — `backend/services/education-service/src/models/Institute.js`
- `country: String` — `backend/services/education-service/src/models/Institute.js`
- `contact: String` — `backend/services/education-service/src/models/Institute.js`
- `admissionsContact: String` — `backend/services/education-service/src/models/Institute.js`
- `website: String` — `backend/services/education-service/src/models/Institute.js`
- `imageUrl: String` — `backend/services/education-service/src/models/Institute.js`
- `email: String` — `backend/services/education-service/src/models/Institute.js`
- `latitude: Number` — `backend/services/education-service/src/models/Institute.js`
- `longitude: Number` — `backend/services/education-service/src/models/Institute.js`
- `programs: [` — `backend/services/education-service/src/models/Institute.js`
- `scholarships: [` — `backend/services/education-service/src/models/Institute.js`
- `admissionInfo: String` — `backend/services/education-service/src/models/Institute.js`
- `feeRange: String` — `backend/services/education-service/src/models/Institute.js`
- `lastDateToApply: String` — `backend/services/education-service/src/models/Institute.js`
- `admissionOpenDate: Date` — `backend/services/education-service/src/models/Institute.js`
- `lastDateToApplyDate: Date` — `backend/services/education-service/src/models/Institute.js`
- `entryTestDate: Date` — `backend/services/education-service/src/models/Institute.js`
- `meritListDate: Date` — `backend/services/education-service/src/models/Institute.js`
- `admissionStatus: String` — `backend/services/education-service/src/models/Institute.js`
- `applicationPortalUrl: String` — `backend/services/education-service/src/models/Institute.js`
- `admissionUpdates: [` — `backend/services/education-service/src/models/Institute.js`
- `feeStructure: [` — `backend/services/education-service/src/models/Institute.js`
- `coursesOffered: [` — `backend/services/education-service/src/models/Institute.js`
- `timings: Object` — `backend/services/education-service/src/models/Institute.js`
- `scrapingMetadata: Object` — `backend/services/education-service/src/models/Institute.js`
- `source: Object` — `backend/services/education-service/src/models/Institute.js`
Methods:
- No application-defined methods extracted.

## AlertDevice — `backend/services/alerts-service/src/models/AlertDevice.js`
Type: Mongoose-generated model; module: Alerts & safety; parent: none.
Attributes:
- `ownerId: String` — `backend/services/alerts-service/src/models/AlertDevice.js`
- `nearbyLocation: String` — `backend/services/alerts-service/src/models/AlertDevice.js`
- `nearbyExpiresAt: Date` — `backend/services/alerts-service/src/models/AlertDevice.js`
Methods:
- No application-defined methods extracted.

## AlertInteraction — `backend/services/alerts-service/src/models/AlertInteraction.js`
Type: Mongoose-generated model; module: Alerts & safety; parent: none.
Attributes:
- `announcementId: ObjectId` — `backend/services/alerts-service/src/models/AlertInteraction.js`
- `actorId: String` — `backend/services/alerts-service/src/models/AlertInteraction.js`
- `kind: String` — `backend/services/alerts-service/src/models/AlertInteraction.js`
- `text: String` — `backend/services/alerts-service/src/models/AlertInteraction.js`
- `reason: String` — `backend/services/alerts-service/src/models/AlertInteraction.js`
- `rating: String` — `backend/services/alerts-service/src/models/AlertInteraction.js`
- `status: String` — `backend/services/alerts-service/src/models/AlertInteraction.js`
- `reviewedBy: String` — `backend/services/alerts-service/src/models/AlertInteraction.js`
- `reviewedAt: Date` — `backend/services/alerts-service/src/models/AlertInteraction.js`
- `decisionNote: String` — `backend/services/alerts-service/src/models/AlertInteraction.js`
- `dedupeKey: String` — `backend/services/alerts-service/src/models/AlertInteraction.js`
Methods:
- No application-defined methods extracted.

## AlertPreferences — `backend/services/alerts-service/src/models/AlertPreferences.js`
Type: Mongoose-generated model; module: Alerts & safety; parent: none.
Attributes:
- `pushEnabled: Boolean` — `backend/services/alerts-service/src/models/AlertPreferences.js`
- `locationEnabled: Boolean` — `backend/services/alerts-service/src/models/AlertPreferences.js`
- `historyHiddenBefore: Date` — `backend/services/alerts-service/src/models/AlertPreferences.js`
- `places: Array` — `backend/services/alerts-service/src/models/AlertPreferences.js`
Methods:
- No application-defined methods extracted.

## Announcement — `backend/services/alerts-service/src/models/Announcement.js`
Type: Mongoose-generated model; module: Alerts & safety; parent: none.
Attributes:
- `ownerId: String` — `backend/services/alerts-service/src/models/Announcement.js`
- `submissionKey: String` — `backend/services/alerts-service/src/models/Announcement.js`
- `fingerprint: String` — `backend/services/alerts-service/src/models/Announcement.js`
- `kind: String` — `backend/services/alerts-service/src/models/Announcement.js`
- `category: String` — `backend/services/alerts-service/src/models/Announcement.js`
- `title: String` — `backend/services/alerts-service/src/models/Announcement.js`
- `description: String` — `backend/services/alerts-service/src/models/Announcement.js`
- `audience: String` — `backend/services/alerts-service/src/models/Announcement.js`
- `anonymous: Boolean` — `backend/services/alerts-service/src/models/Announcement.js`
- `radiusKm: String` — `backend/services/alerts-service/src/models/Announcement.js`
- `status: String` — `backend/services/alerts-service/src/models/Announcement.js`
- `attachments: Array` — `backend/services/alerts-service/src/models/Announcement.js`
- `reviewedBy: String` — `backend/services/alerts-service/src/models/Announcement.js`
- `reviewedAt: Date` — `backend/services/alerts-service/src/models/Announcement.js`
- `publishedAt: Date` — `backend/services/alerts-service/src/models/Announcement.js`
- `pushAfter: Date` — `backend/services/alerts-service/src/models/Announcement.js`
- `pushAttempts: Number` — `backend/services/alerts-service/src/models/Announcement.js`
- `verificationVotes: Object` — `backend/services/alerts-service/src/models/Announcement.js`
- `rejectionReason: String` — `backend/services/alerts-service/src/models/Announcement.js`
- `audit: Array` — `backend/services/alerts-service/src/models/Announcement.js`
Methods:
- No application-defined methods extracted.

## SafetyNetwork — `backend/services/alerts-service/src/models/SafetyNetwork.js`
Type: Mongoose-generated model; module: Alerts & safety; parent: none.
Attributes:
- `ownerId: String` — `backend/services/alerts-service/src/models/SafetyNetwork.js`
- `revision: Number` — `backend/services/alerts-service/src/models/SafetyNetwork.js`
- `contacts: Array` — `backend/services/alerts-service/src/models/SafetyNetwork.js`
Methods:
- No application-defined methods extracted.

## SosSession — `backend/services/alerts-service/src/models/SosSession.js`
Type: Mongoose-generated model; module: Alerts & safety; parent: none.
Attributes:
- `ownerId: String` — `backend/services/alerts-service/src/models/SosSession.js`
- `key: String` — `backend/services/alerts-service/src/models/SosSession.js`
- `shareLocation: String` — `backend/services/alerts-service/src/models/SosSession.js`
- `status: String` — `backend/services/alerts-service/src/models/SosSession.js`
- `expiresAt: Date` — `backend/services/alerts-service/src/models/SosSession.js`
- `endedAt: Number` — `backend/services/alerts-service/src/models/SosSession.js`
- `recipients: Number` — `backend/services/alerts-service/src/models/SosSession.js`
- `locationSequence: Number` — `backend/services/alerts-service/src/models/SosSession.js`
Methods:
- No application-defined methods extracted.

## VerificationNetwork — `backend/services/alerts-service/src/models/VerificationNetwork.js`
Type: Mongoose-generated model; module: Alerts & safety; parent: none.
Attributes:
- `members: Array` — `backend/services/alerts-service/src/models/VerificationNetwork.js`
Methods:
- No application-defined methods extracted.

## AsmaUlHusna — `backend/services/islamic-service/src/models/AsmaUlHusna.js`
Type: Mongoose-generated model; module: Islamic; parent: none.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## Azkar — `backend/services/islamic-service/src/models/Azkar.js`
Type: Mongoose-generated model; module: Islamic; parent: none.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## JamaatTiming — `backend/services/islamic-service/src/models/JamaatTiming.js`
Type: Mongoose-generated model; module: Islamic; parent: none.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## ManagerRating — `backend/services/islamic-service/src/models/ManagerRating.js`
Type: Mongoose-generated model; module: Islamic; parent: none.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## Mosque — `backend/services/islamic-service/src/models/Mosque.js`
Type: Mongoose-generated model; module: Islamic; parent: none.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## MosqueManager — `backend/services/islamic-service/src/models/MosqueManager.js`
Type: Mongoose-generated model; module: Islamic; parent: none.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## PrayerTiming — `backend/services/islamic-service/src/models/PrayerTiming.js`
Type: Mongoose-generated model; module: Islamic; parent: none.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## ProphetName — `backend/services/islamic-service/src/models/ProphetName.js`
Type: Mongoose-generated model; module: Islamic; parent: none.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## SilentModeSubscription — `backend/services/islamic-service/src/models/SilentModeSubscription.js`
Type: Mongoose-generated model; module: Islamic; parent: none.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## ValidationError — `backend/services/government-service/services/applicationService.js`
Type: Concrete JavaScript class; module: Government; parent: Error.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## NotFoundError — `backend/services/government-service/services/applicationService.js`
Type: Concrete JavaScript class; module: Government; parent: Error.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## ForbiddenError — `backend/services/government-service/services/applicationService.js`
Type: Concrete JavaScript class; module: Government; parent: Error.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## ApplicationService — `backend/services/government-service/services/applicationService.js`
Type: Concrete JavaScript class; module: Government; parent: none.
Attributes:
- `provider: unknown` — `backend/services/government-service/services/applicationService.js`
Methods:
- `constructor(provider)` — `backend/services/government-service/services/applicationService.js`
- `submitApplication(userId, serviceId, officeId, submittedData = {})` — `backend/services/government-service/services/applicationService.js`
- `prepareApplication(userId, payload, authorization)` — `backend/services/government-service/services/applicationService.js`
- `getApplicationByTrackingId(trackingId, requestingUserId)` — `backend/services/government-service/services/applicationService.js`
- `getApplicationsByUser(userId)` — `backend/services/government-service/services/applicationService.js`

## IGovernmentProvider — `backend/services/government-service/providers/IGovernmentProvider.js`
Type: Base contract class (not JS interface); module: Government; parent: none.
Attributes:
- None extracted.
Methods:
- `submitApplication(serviceId, submittedData)` — `backend/services/government-service/providers/IGovernmentProvider.js`
- `getStatus(providerReference)` — `backend/services/government-service/providers/IGovernmentProvider.js`

## MockNadraProvider — `backend/services/government-service/providers/MockNadraProvider.js`
Type: Concrete JavaScript class; module: Government; parent: IGovernmentProvider.
Attributes:
- `statuses: unknown` — `backend/services/government-service/providers/MockNadraProvider.js`
Methods:
- `constructor()` — `backend/services/government-service/providers/MockNadraProvider.js`
- `submitApplication(serviceId, submittedData)` — `backend/services/government-service/providers/MockNadraProvider.js`
- `getStatus(providerReference)` — `backend/services/government-service/providers/MockNadraProvider.js`

## BaseCrawler — `backend/services/government-service/crawlers/BaseCrawler.js`
Type: Concrete JavaScript class; module: Government; parent: none.
Attributes:
- `sourceKey: unknown` — `backend/services/government-service/crawlers/BaseCrawler.js`
- `sourceName: unknown` — `backend/services/government-service/crawlers/BaseCrawler.js`
- `entryPoints: unknown` — `backend/services/government-service/crawlers/BaseCrawler.js`
- `allowlistPattern: unknown` — `backend/services/government-service/crawlers/BaseCrawler.js`
- `allowedHost: unknown` — `backend/services/government-service/crawlers/BaseCrawler.js`
- `collections: unknown` — `backend/services/government-service/crawlers/BaseCrawler.js`
- `maxPages: unknown` — `backend/services/government-service/crawlers/BaseCrawler.js`
- `delayMs: unknown` — `backend/services/government-service/crawlers/BaseCrawler.js`
- `freshnessDays: unknown` — `backend/services/government-service/crawlers/BaseCrawler.js`
- `snapshotRepository: unknown` — `backend/services/government-service/crawlers/BaseCrawler.js`
- `currentUrl: unknown` — `backend/services/government-service/crawlers/BaseCrawler.js`
Methods:
- `constructor({ sourceKey, sourceName, entryPoints, allowlistPattern, allowedHost, collections,
    maxPages = 40, delayMs = 250, freshnessDays = 30, snapshotRepository = crawlerRepository })` — `backend/services/government-service/crawlers/BaseCrawler.js`
- `fetchPage(url)` — `backend/services/government-service/crawlers/BaseCrawler.js`
- `discoverLinks(html, baseUrl, allowlistPattern = this.allowlistPattern)` — `backend/services/government-service/crawlers/BaseCrawler.js`
- `extract()` — `backend/services/government-service/crawlers/BaseCrawler.js`
- `normalize()` — `backend/services/government-service/crawlers/BaseCrawler.js`
- `saveToDb(data, targetCollection)` — `backend/services/government-service/crawlers/BaseCrawler.js`
- `crawl()` — `backend/services/government-service/crawlers/BaseCrawler.js`

## DgipPassportCrawler — `backend/services/government-service/crawlers/DgipPassportCrawler.js`
Type: Concrete JavaScript class; module: Government; parent: BaseCrawler.
Attributes:
- None extracted.
Methods:
- `constructor(options = {})` — `backend/services/government-service/crawlers/DgipPassportCrawler.js`
- `extract(html, url)` — `backend/services/government-service/crawlers/DgipPassportCrawler.js`
- `extractOrdinaryPassport($)` — `backend/services/government-service/crawlers/DgipPassportCrawler.js`
- `extractProcess($)` — `backend/services/government-service/crawlers/DgipPassportCrawler.js`
- `extractOffices($)` — `backend/services/government-service/crawlers/DgipPassportCrawler.js`
- `normalize(rawData, url)` — `backend/services/government-service/crawlers/DgipPassportCrawler.js`

## StructuredOfficialCrawler — `backend/services/government-service/crawlers/StructuredOfficialCrawler.js`
Type: Concrete JavaScript class; module: Government; parent: BaseCrawler.
Attributes:
- `pages: unknown` — `backend/services/government-service/crawlers/StructuredOfficialCrawler.js`
Methods:
- `constructor({ sourceKey, sourceName, allowedHost, pages, freshnessDays = 30, ...options })` — `backend/services/government-service/crawlers/StructuredOfficialCrawler.js`
- `discoverLinks()` — `backend/services/government-service/crawlers/StructuredOfficialCrawler.js`
- `extract(html, url)` — `backend/services/government-service/crawlers/StructuredOfficialCrawler.js`
- `normalize(rawData, url)` — `backend/services/government-service/crawlers/StructuredOfficialCrawler.js`

## AyubHospitalCrawler — `backend/services/health-service/crawlers/AyubHospitalCrawler.js`
Type: Concrete JavaScript class; module: Health; parent: none.
Attributes:
- None extracted.
Methods:
- `crawl()` — `backend/services/health-service/crawlers/AyubHospitalCrawler.js`

## JinnahHospitalCrawler — `backend/services/health-service/crawlers/JinnahHospitalCrawler.js`
Type: Concrete JavaScript class; module: Health; parent: none.
Attributes:
- `url: unknown` — `backend/services/health-service/crawlers/JinnahHospitalCrawler.js`
Methods:
- `constructor()` — `backend/services/health-service/crawlers/JinnahHospitalCrawler.js`
- `crawl()` — `backend/services/health-service/crawlers/JinnahHospitalCrawler.js`
- `extract(html)` — `backend/services/health-service/crawlers/JinnahHospitalCrawler.js`

## MedicineCrawler — `backend/services/health-service/crawlers/MedicineCrawler.js`
Type: Concrete JavaScript class; module: Health; parent: none.
Attributes:
- `baseUrl: unknown` — `backend/services/health-service/crawlers/MedicineCrawler.js`
- `targetMedicines: unknown` — `backend/services/health-service/crawlers/MedicineCrawler.js`
- `maxPerMedicine: unknown` — `backend/services/health-service/crawlers/MedicineCrawler.js`
- `client: unknown` — `backend/services/health-service/crawlers/MedicineCrawler.js`
Methods:
- `constructor()` — `backend/services/health-service/crawlers/MedicineCrawler.js`
- `cleanText(value = '')` — `backend/services/health-service/crawlers/MedicineCrawler.js`
- `parsePrice(value = '')` — `backend/services/health-service/crawlers/MedicineCrawler.js`
- `parseMedicines(html, sourceUrl)` — `backend/services/health-service/crawlers/MedicineCrawler.js`
- `fetchPage(page)` — `backend/services/health-service/crawlers/MedicineCrawler.js`
- `createResultsObject()` — `backend/services/health-service/crawlers/MedicineCrawler.js`
- `allTargetsComplete(results)` — `backend/services/health-service/crawlers/MedicineCrawler.js`
- `alreadyExists(results, formula, medicine)` — `backend/services/health-service/crawlers/MedicineCrawler.js`
- `crawlAll({
    maxPages = 1078,
  } = {})` — `backend/services/health-service/crawlers/MedicineCrawler.js`
- `printResults(results)` — `backend/services/health-service/crawlers/MedicineCrawler.js`

## ServiceError — `backend/shared/authSession.js`
Type: Concrete JavaScript class; module: Shared auth; parent: Error.
Attributes:
- `status: unknown` — `backend/shared/authSession.js`
- `code: unknown` — `backend/shared/authSession.js`
Methods:
- `constructor(status, code, message)` — `backend/shared/authSession.js`

## ApiConfig — `frontend/lib/core/network/api_config.dart`
Type: Flutter/Dart class; module: core; parent: none.
Attributes:
- `gatewayUrlDev: String` — `frontend/lib/core/network/api_config.dart:9`
- `gatewayUrlProd: String` — `frontend/lib/core/network/api_config.dart:13`
- `gatewayUrl: String` — `frontend/lib/core/network/api_config.dart:14`
- `baseUrlDev: String` — `frontend/lib/core/network/api_config.dart:15`
- `baseUrlProd: String` — `frontend/lib/core/network/api_config.dart:16`
- `baseUrl: String` — `frontend/lib/core/network/api_config.dart:17`
- `authRegister: String` — `frontend/lib/core/network/api_config.dart:22`
- `authLogin: String` — `frontend/lib/core/network/api_config.dart:24`
- `authProfile: String` — `frontend/lib/core/network/api_config.dart:25`
- `authForgotPassword: String` — `frontend/lib/core/network/api_config.dart:26`
- `authVerifyOtp: String` — `frontend/lib/core/network/api_config.dart:27`
- `authResetPassword: String` — `frontend/lib/core/network/api_config.dart:28`
- `authGoogle: String` — `frontend/lib/core/network/api_config.dart:29`
- `identityProfile: String` — `frontend/lib/core/network/api_config.dart:32`
- `connectTimeout: int` — `frontend/lib/core/network/api_config.dart:39`
- `receiveTimeout: int` — `frontend/lib/core/network/api_config.dart:42`
Methods:
- No application-defined methods extracted.

## AppSettingsProvider — `frontend/lib/core/providers/app_settings_provider.dart`
Type: Flutter/Dart class; module: core; parent: ChangeNotifier.
Attributes:
- `_themeMode: ThemeMode` — `frontend/lib/core/providers/app_settings_provider.dart:7`
- `_pushNotifications: bool` — `frontend/lib/core/providers/app_settings_provider.dart:9`
- `_serviceUpdates: bool` — `frontend/lib/core/providers/app_settings_provider.dart:10`
- `_billReminders: bool` — `frontend/lib/core/providers/app_settings_provider.dart:11`
- `_biometricLock: bool` — `frontend/lib/core/providers/app_settings_provider.dart:12`
- `_profileDiscoverable: bool` — `frontend/lib/core/providers/app_settings_provider.dart:13`
- `themeMode: ThemeMode get` — `frontend/lib/core/providers/app_settings_provider.dart:14`
- `pushNotifications: bool get` — `frontend/lib/core/providers/app_settings_provider.dart:16`
- `serviceUpdates: bool get` — `frontend/lib/core/providers/app_settings_provider.dart:17`
- `billReminders: bool get` — `frontend/lib/core/providers/app_settings_provider.dart:18`
- `biometricLock: bool get` — `frontend/lib/core/providers/app_settings_provider.dart:19`
- `profileDiscoverable: bool get` — `frontend/lib/core/providers/app_settings_provider.dart:20`
- `saved: final` — `frontend/lib/core/providers/app_settings_provider.dart:27`
- `_themeMode: unknown` — `frontend/lib/core/providers/app_settings_provider.dart:28`
- `_: unknown` — `frontend/lib/core/providers/app_settings_provider.dart:31`
- `_themeMode: unknown` — `frontend/lib/core/providers/app_settings_provider.dart:37`
- `_pushNotifications: unknown` — `frontend/lib/core/providers/app_settings_provider.dart:43`
- `_serviceUpdates: unknown` — `frontend/lib/core/providers/app_settings_provider.dart:48`
- `_billReminders: unknown` — `frontend/lib/core/providers/app_settings_provider.dart:53`
- `_biometricLock: unknown` — `frontend/lib/core/providers/app_settings_provider.dart:58`
- `_profileDiscoverable: unknown` — `frontend/lib/core/providers/app_settings_provider.dart:63`
Methods:
- `AppSettingsProvider()` — `frontend/lib/core/providers/app_settings_provider.dart:21`
- `_loadTheme()` — `frontend/lib/core/providers/app_settings_provider.dart:25`
- `setThemeMode(ThemeMode mode)` — `frontend/lib/core/providers/app_settings_provider.dart:35`
- `setPushNotifications(bool value)` — `frontend/lib/core/providers/app_settings_provider.dart:41`
- `setServiceUpdates(bool value)` — `frontend/lib/core/providers/app_settings_provider.dart:46`
- `setBillReminders(bool value)` — `frontend/lib/core/providers/app_settings_provider.dart:51`
- `setBiometricLock(bool value)` — `frontend/lib/core/providers/app_settings_provider.dart:56`
- `setProfileDiscoverable(bool value)` — `frontend/lib/core/providers/app_settings_provider.dart:61`

## AppRoutes — `frontend/lib/core/routing/app_routes.dart`
Type: Flutter/Dart class; module: core; parent: none.
Attributes:
- `arguments: final` — `frontend/lib/core/routing/app_routes.dart:93`
- `provider: final` — `frontend/lib/core/routing/app_routes.dart:235`
Methods:
- No application-defined methods extracted.

## RouteNames — `frontend/lib/core/routing/route_names.dart`
Type: Flutter/Dart class; module: core; parent: none.
Attributes:
- `splash: String` — `frontend/lib/core/routing/route_names.dart:3`
- `login: String` — `frontend/lib/core/routing/route_names.dart:4`
- `register: String` — `frontend/lib/core/routing/route_names.dart:5`
- `forgotPassword: String` — `frontend/lib/core/routing/route_names.dart:6`
- `otpVerification: String` — `frontend/lib/core/routing/route_names.dart:7`
- `resetPassword: String` — `frontend/lib/core/routing/route_names.dart:8`
- `dashboard: String` — `frontend/lib/core/routing/route_names.dart:11`
- `alerts: String` — `frontend/lib/core/routing/route_names.dart:12`
- `alertDetails: String` — `frontend/lib/core/routing/route_names.dart:13`
- `emergencyContacts: String` — `frontend/lib/core/routing/route_names.dart:14`
- `safetyNetwork: String` — `frontend/lib/core/routing/route_names.dart:15`
- `emergencySos: String` — `frontend/lib/core/routing/route_names.dart:16`
- `sosHistory: String` — `frontend/lib/core/routing/route_names.dart:17`
- `alertsProfile: String` — `frontend/lib/core/routing/route_names.dart:18`
- `alertsSettings: String` — `frontend/lib/core/routing/route_names.dart:19`
- `alertsSavedPlaces: String` — `frontend/lib/core/routing/route_names.dart:20`
- `alertsSupport: String` — `frontend/lib/core/routing/route_names.dart:21`
- `alertsAdmin: String` — `frontend/lib/core/routing/route_names.dart:22`
- `education: String` — `frontend/lib/core/routing/route_names.dart:25`
- `health: String` — `frontend/lib/core/routing/route_names.dart:26`
- `governmentServices: String` — `frontend/lib/core/routing/route_names.dart:27`
- `bills: String` — `frontend/lib/core/routing/route_names.dart:28`
- `transport: String` — `frontend/lib/core/routing/route_names.dart:29`
- `islamicServices: String` — `frontend/lib/core/routing/route_names.dart:30`
- `islamicAzanTimes: String` — `frontend/lib/core/routing/route_names.dart:31`
- `islamicQibla: String` — `frontend/lib/core/routing/route_names.dart:32`
- `islamicAzkar: String` — `frontend/lib/core/routing/route_names.dart:33`
- `islamicNames: String` — `frontend/lib/core/routing/route_names.dart:34`
- `islamicProphetNames: String` — `frontend/lib/core/routing/route_names.dart:35`
- `islamicTasbeeh: String` — `frontend/lib/core/routing/route_names.dart:36`
- `islamicJamaatTimings: String` — `frontend/lib/core/routing/route_names.dart:37`
- `dailyLife: String` — `frontend/lib/core/routing/route_names.dart:40`
- `tourism: String` — `frontend/lib/core/routing/route_names.dart:41`
- `profile: String` — `frontend/lib/core/routing/route_names.dart:42`
- `eIdentity: String` — `frontend/lib/core/routing/route_names.dart:43`
- `settings: String` — `frontend/lib/core/routing/route_names.dart:44`
Methods:
- `billLookup(String provider)` — `frontend/lib/core/routing/route_names.dart:38`

## AppColors — `frontend/lib/core/theme/app_colors.dart`
Type: Flutter/Dart class; module: core; parent: none.
Attributes:
- `primary: Color` — `frontend/lib/core/theme/app_colors.dart:5`
- `primaryDark: Color` — `frontend/lib/core/theme/app_colors.dart:6`
- `primaryLight: Color` — `frontend/lib/core/theme/app_colors.dart:7`
- `primaryGreen: static const Color` — `frontend/lib/core/theme/app_colors.dart:8`
- `darkGreen: Color` — `frontend/lib/core/theme/app_colors.dart:10`
- `lightGreenBackground: Color` — `frontend/lib/core/theme/app_colors.dart:11`
- `lightGreen: Color` — `frontend/lib/core/theme/app_colors.dart:12`
- `secondary: Color` — `frontend/lib/core/theme/app_colors.dart:15`
- `secondaryDark: Color` — `frontend/lib/core/theme/app_colors.dart:16`
- `secondaryLight: Color` — `frontend/lib/core/theme/app_colors.dart:17`
- `backgroundLight: Color` — `frontend/lib/core/theme/app_colors.dart:20`
- `backgroundDark: Color` — `frontend/lib/core/theme/app_colors.dart:21`
- `surfaceLight: Color` — `frontend/lib/core/theme/app_colors.dart:22`
- `surfaceDark: Color` — `frontend/lib/core/theme/app_colors.dart:23`
- `cardBackground: Color` — `frontend/lib/core/theme/app_colors.dart:24`
- `inputFieldBackground: Color` — `frontend/lib/core/theme/app_colors.dart:25`
- `backgroundColor: Color` — `frontend/lib/core/theme/app_colors.dart:26`
- `textPrimaryLight: Color` — `frontend/lib/core/theme/app_colors.dart:29`
- `textSecondaryLight: Color` — `frontend/lib/core/theme/app_colors.dart:30`
- `textPrimaryDark: Color` — `frontend/lib/core/theme/app_colors.dart:31`
- `textSecondaryDark: Color` — `frontend/lib/core/theme/app_colors.dart:32`
- `textPrimary: Color` — `frontend/lib/core/theme/app_colors.dart:33`
- `textSecondary: Color` — `frontend/lib/core/theme/app_colors.dart:34`
- `textDark: Color` — `frontend/lib/core/theme/app_colors.dart:35`
- `textGrey: Color` — `frontend/lib/core/theme/app_colors.dart:36`
- `success: Color` — `frontend/lib/core/theme/app_colors.dart:39`
- `error: Color` — `frontend/lib/core/theme/app_colors.dart:40`
- `warning: Color` — `frontend/lib/core/theme/app_colors.dart:41`
- `info: Color` — `frontend/lib/core/theme/app_colors.dart:42`
- `borderColor: Color` — `frontend/lib/core/theme/app_colors.dart:45`
- `shadowColor: Color` — `frontend/lib/core/theme/app_colors.dart:46`
- `buttonText: Color` — `frontend/lib/core/theme/app_colors.dart:49`
Methods:
- No application-defined methods extracted.

## AppTheme — `frontend/lib/core/theme/app_theme.dart`
Type: Flutter/Dart class; module: core; parent: none.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## SecureStorageUtil — `frontend/lib/core/utils/secure_storage_util.dart`
Type: Flutter/Dart class; module: core; parent: none.
Attributes:
- None extracted.
Methods:
- `saveToken(String token)` — `frontend/lib/core/utils/secure_storage_util.dart:7`
- `getToken()` — `frontend/lib/core/utils/secure_storage_util.dart:11`
- `deleteToken()` — `frontend/lib/core/utils/secure_storage_util.dart:15`

## SnackbarUtil — `frontend/lib/core/utils/snackbar_util.dart`
Type: Flutter/Dart class; module: core; parent: none.
Attributes:
- None extracted.
Methods:
- `_showSnackbar(
    BuildContext context,
    String message,
    Color backgroundColor,
    IconData icon,
  )` — `frontend/lib/core/utils/snackbar_util.dart:6`
- `showSuccess(BuildContext context, String message)` — `frontend/lib/core/utils/snackbar_util.dart:46`
- `showError(BuildContext context, String message)` — `frontend/lib/core/utils/snackbar_util.dart:56`
- `showWarning(BuildContext context, String message)` — `frontend/lib/core/utils/snackbar_util.dart:66`
- `showInfo(BuildContext context, String message)` — `frontend/lib/core/utils/snackbar_util.dart:76`

## CommunityAlert — `frontend/lib/features/alerts/models/community_alert.dart`
Type: Flutter/Dart class; module: alerts; parent: none.
Attributes:
- `title: unknown` — `frontend/lib/features/alerts/models/community_alert.dart:12`
- `description: unknown` — `frontend/lib/features/alerts/models/community_alert.dart:13`
- `category: unknown` — `frontend/lib/features/alerts/models/community_alert.dart:14`
- `status: unknown` — `frontend/lib/features/alerts/models/community_alert.dart:15`
- `rejectionReason: unknown` — `frontend/lib/features/alerts/models/community_alert.dart:16`
- `kind: unknown` — `frontend/lib/features/alerts/models/community_alert.dart:17`
- `isOwn: unknown` — `frontend/lib/features/alerts/models/community_alert.dart:18`
- `canReview: unknown` — `frontend/lib/features/alerts/models/community_alert.dart:19`
- `myVote: unknown` — `frontend/lib/features/alerts/models/community_alert.dart:20`
- `verification: unknown` — `frontend/lib/features/alerts/models/community_alert.dart:21`
- `canShare: unknown` — `frontend/lib/features/alerts/models/community_alert.dart:23`
- `media: unknown` — `frontend/lib/features/alerts/models/community_alert.dart:24`
- `anonymous: unknown` — `frontend/lib/features/alerts/models/community_alert.dart:26`
- `location: unknown` — `frontend/lib/features/alerts/models/community_alert.dart:27`
- `distanceKm: unknown` — `frontend/lib/features/alerts/models/community_alert.dart:28`
- `publishedAt: unknown` — `frontend/lib/features/alerts/models/community_alert.dart:29`
- `kind: String id, title, description, category, status,` — `frontend/lib/features/alerts/models/community_alert.dart:30`
- `canReview: bool anonymous, canShare, isOwn,` — `frontend/lib/features/alerts/models/community_alert.dart:32`
- `rejectionReason: String?` — `frontend/lib/features/alerts/models/community_alert.dart:33`
- `myVote: String?` — `frontend/lib/features/alerts/models/community_alert.dart:34`
- `verification: Map<String, int>` — `frontend/lib/features/alerts/models/community_alert.dart:35`
- `media: List<Map<String, dynamic>>` — `frontend/lib/features/alerts/models/community_alert.dart:36`
- `location: Map<String, dynamic>?` — `frontend/lib/features/alerts/models/community_alert.dart:37`
- `distanceKm: double?` — `frontend/lib/features/alerts/models/community_alert.dart:38`
- `publishedAt: DateTime?` — `frontend/lib/features/alerts/models/community_alert.dart:39`
- `locationLabel: String? get` — `frontend/lib/features/alerts/models/community_alert.dart:40`
- `lat: final` — `frontend/lib/features/alerts/models/community_alert.dart:43`
- `lng: final` — `frontend/lib/features/alerts/models/community_alert.dart:44`
Methods:
- No application-defined methods extracted.

## AlertDetailsArguments — `frontend/lib/features/alerts/models/community_alert.dart`
Type: Flutter/Dart class; module: alerts; parent: none.
Attributes:
- `id: String` — `frontend/lib/features/alerts/models/community_alert.dart:58`
- `viewer: LatLng?` — `frontend/lib/features/alerts/models/community_alert.dart:60`
- `ownSubmission: bool` — `frontend/lib/features/alerts/models/community_alert.dart:61`
- `review: bool` — `frontend/lib/features/alerts/models/community_alert.dart:62`
Methods:
- No application-defined methods extracted.

## AlertCreateScreen — `frontend/lib/features/alerts/screens/alert_create_screen.dart`
Type: Flutter/Dart class; module: alerts; parent: StatefulWidget.
Attributes:
- `viewer: LatLng?` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:55`
- `openAnnouncement: bool` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:56`
Methods:
- No application-defined methods extracted.

## _AlertCreateScreenState — `frontend/lib/features/alerts/screens/alert_create_screen.dart`
Type: Flutter/Dart class; module: alerts; parent: State.
Attributes:
- `_form: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:64`
- `_title: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:65`
- `_description: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:66`
- `_place: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:67`
- `_picker: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:68`
- `_files: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:69`
- `_error: String? _kind, _category, _key, _fingerprint,` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:70`
- `_audience: String` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:71`
- `_radius: double` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:72`
- `_point: LatLng?` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:73`
- `_anonymous: bool` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:74`
- `_review: unknown` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:75`
- `_submitting: unknown` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:76`
- `_usingDevice: unknown` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:77`
- `_submitted: Map<String, dynamic>?` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:78`
- `_options: Iterable<MapEntry<String, String>> get` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:85`
- `_kind: unknown` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:101`
- `_category: unknown` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:102`
- `words: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:114`
- `previous: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:116`
- `combined: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:117`
- `clipped: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:120`
- `file: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:155`
- `source: unknown` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:166`
- `permission: unknown` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:179`
- `position: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:187`
- `chosen: LatLng?` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:198`
- `result: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:199`
- `_point: unknown` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:254`
- `return: unknown` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:258`
- `_category: unknown` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:263`
- `return: unknown` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:267`
- `return: unknown` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:271`
- `_review: unknown` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:274`
- `_error: unknown` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:275`
- `point: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:284`
- `payload: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:285`
- `fingerprint: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:300`
- `random: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:305`
- `_key: unknown` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:306`
- `_fingerprint: unknown` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:310`
- `_submitting: unknown` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:313`
- `_error: unknown` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:314`
- `result: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:317`
- `_colors: ColorScheme get` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:393`
- `_dark: bool get` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:395`
- `_tileAccent: Color get` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:396`
- `_kind: unknown` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:461`
- `_kind: unknown` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:472`
- `scaledFont: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:555`
- `columns: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:556`
- `width: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:559`
- `height: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:560`
- `baseStyle: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:574`
- `painter: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:577`
- `words: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:582`
- `style: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:585`
- `wordsFit: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:586`
- `selected: bool` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:610`
- `option: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:669`
- `isIncident: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:707`
- `canAttach: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:708`
- `length: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:760`
- `length: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:773`
- `_point: unknown` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:796`
- `_audience: unknown` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:935`
- `_error: unknown` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:955`
- `status: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:992`
- `published: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:993`
- `category: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:994`
- `created: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:995`
- `localizations: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:998`
- `point: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:999`
- `location: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:1000`
- `count: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:1001`
- `message: final` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:1002`
- `_: unknown` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:1011`
- `point: unknown` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:1068`
- `count: unknown` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:1092`
- `_canPop: bool get` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:1130`
- `_submitted: unknown` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:1133`
- `_review: unknown` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:1147`
- `_kind: unknown` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:1149`
Methods:
- `initState()` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:79`
- `dispose()` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:91`
- `_open(String kind, [String? category])` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:99`
- `_say(String message)` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:104`
- `_dictate()` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:112`
- `setState(()` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:140`
- `_pick(ImageSource source, {bool video = false})` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:151`
- `_gps()` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:170`
- `_pickPoint()` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:196`
- `_next()` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:250`
- `setState(()` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:273`
- `_coordinates(LatLng point)` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:278`
- `_submit()` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:281`
- `setState(()` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:312`
- `_section(String title, List<Widget> children)` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:329`
- `_shortcuts()` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:349`
- `_iconBadge(IconData icon)` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:412`
- `_heading(String title)` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:421`
- `_hero()` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:429`
- `_choice(
    String title,
    String subtitle,
    IconData icon, {
    required bool selected,
    required VoidCallback onTap,
  })` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:487`
- `_choices(Widget first, Widget second)` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:541`
- `_tiles(List<Widget> tiles, {bool media = false})` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:552`
- `_tileLabel(String label)` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:571`
- `_tile(
    String label,
    IconData icon,
    VoidCallback? onTap, {
    bool selected = false,
    String? semanticsLabel,
  })` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:605`
- `_primaryButton(String label, VoidCallback? action)` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:656`
- `_locationOptions()` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:667`
- `_edit()` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:705`
- `_reviewPage()` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:919`
- `_viewSubmission(Map<String, dynamic> result)` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:964`
- `_detailRow(
    IconData icon,
    String label,
    String value, {
    VoidCallback? onTap,
  })` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:974`
- `_receipt(Map<String, dynamic> result)` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:990`
- `build(BuildContext context)` — `frontend/lib/features/alerts/screens/alert_create_screen.dart:1136`

## AlertDetailsScreen — `frontend/lib/features/alerts/screens/alert_details_screen.dart`
Type: Flutter/Dart class; module: alerts; parent: StatefulWidget.
Attributes:
- `arguments: AlertDetailsArguments` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:13`
Methods:
- No application-defined methods extracted.

## _AlertDetailsScreenState — `frontend/lib/features/alerts/screens/alert_details_screen.dart`
Type: Flutter/Dart class; module: alerts; parent: State.
Attributes:
- `_api: final` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:21`
- `_args: AlertDetailsArguments get` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:22`
- `_alert: Future<CommunityAlert>` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:23`
- `_engagement: Future<Map<String, dynamic>>` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:24`
- `_images: final` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:28`
- `_related: Future<AlertsPage>?` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:29`
- `_saving: bool` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:30`
- `method: String` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:52`
- `confirmed: final` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:62`
- `result: final` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:95`
- `reason: final` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:125`
- `response: final` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:153`
- `data: final` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:154`
- `text: final` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:155`
- `response: final` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:165`
- `url: final` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:251`
- `video: final` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:252`
- `refreshed: final` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:263`
- `data: final` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:326`
- `rows: final` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:327`
- `related: final` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:418`
- `alert: final` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:463`
- `point: final` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:472`
- `localTime: final` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:473`
- `_: unknown` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:503`
Methods:
- `_notify(String text)` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:31`
- `setState(()` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:40`
- `_send(
    String suffix, {
    String method = 'POST',
    Map<String, dynamic>? body,
  })` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:49`
- `setState(()` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:57`
- `_archive()` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:60`
- `_compose(String title, String suffix)` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:92`
- `_report()` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:123`
- `_share()` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:151`
- `_mediaUrl(int index)` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:163`
- `_launch(Uri uri)` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:168`
- `_review(String vote)` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:174`
- `setState(()` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:183`
- `_verification(CommunityAlert alert)` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:186`
- `_media(CommunityAlert alert)` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:239`
- `_discussion(CommunityAlert alert)` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:304`
- `_relatedAlerts(CommunityAlert alert)` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:407`
- `build(BuildContext context)` — `frontend/lib/features/alerts/screens/alert_details_screen.dart:449`

## AlertsActivity — `frontend/lib/features/alerts/screens/alerts_activity.dart`
Type: Flutter/Dart class; module: alerts; parent: StatefulWidget.
Attributes:
- `viewer: LatLng?` — `frontend/lib/features/alerts/screens/alerts_activity.dart:9`
Methods:
- No application-defined methods extracted.

## _AlertsActivityState — `frontend/lib/features/alerts/screens/alerts_activity.dart`
Type: Flutter/Dart class; module: alerts; parent: State.
Attributes:
- `_api: final` — `frontend/lib/features/alerts/screens/alerts_activity.dart:16`
- `_mine: bool` — `frontend/lib/features/alerts/screens/alerts_activity.dart:17`
- `_status: String?` — `frontend/lib/features/alerts/screens/alerts_activity.dart:18`
- `_items: Future<Map<String, dynamic>>` — `frontend/lib/features/alerts/screens/alerts_activity.dart:19`
- `next: final` — `frontend/lib/features/alerts/screens/alerts_activity.dart:28`
- `_mine: unknown` — `frontend/lib/features/alerts/screens/alerts_activity.dart:36`
- `_items: unknown` — `frontend/lib/features/alerts/screens/alerts_activity.dart:37`
- `_status: unknown` — `frontend/lib/features/alerts/screens/alerts_activity.dart:75`
- `_items: unknown` — `frontend/lib/features/alerts/screens/alerts_activity.dart:76`
- `rows: final` — `frontend/lib/features/alerts/screens/alerts_activity.dart:98`
- `status: final String` — `frontend/lib/features/alerts/screens/alerts_activity.dart:113`
- `_: unknown` — `frontend/lib/features/alerts/screens/alerts_activity.dart:114`
- `id: final String` — `frontend/lib/features/alerts/screens/alerts_activity.dart:120`
- `_: unknown` — `frontend/lib/features/alerts/screens/alerts_activity.dart:132`
Methods:
- `_select(bool mine)` — `frontend/lib/features/alerts/screens/alerts_activity.dart:34`
- `build(BuildContext context)` — `frontend/lib/features/alerts/screens/alerts_activity.dart:39`

## AlertsAdminScreen — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart`
Type: Flutter/Dart class; module: alerts; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _AlertsAdminScreenState — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart`
Type: Flutter/Dart class; module: alerts; parent: State.
Attributes:
- `_section: _Section` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:27`
- `_source: String` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:28`
- `_reportStatus: String` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:29`
- `_allowed: Future<bool>` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:30`
- `_page: Future<SafetyData>` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:31`
- `_busy: bool` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:32`
- `next: final` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:46`
- `uri: final` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:54`
- `response: final` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:62`
- `evidence: final` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:67`
- `section: final` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:102`
- `id: final` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:103`
- `requiresNote: final` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:104`
- `section: unknown` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:105`
- `confirmed: final` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:108`
- `path: final` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:136`
- `_: unknown` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:140`
- `id: final` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:167`
- `options: final` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:184`
- `_: unknown` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:191`
- `_section: unknown` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:276`
- `_page: unknown` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:277`
- `_section: in` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:286`
- `_source: unknown` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:297`
- `_reportStatus: unknown` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:299`
- `_page: unknown` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:301`
- `data: final` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:312`
- `rows: final` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:321`
Methods:
- `_checkRole()` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:33`
- `_load([String? cursor])` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:37`
- `_more(SafetyData current)` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:44`
- `_openEvidence(String url)` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:52`
- `_announcementEvidence(String id)` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:59`
- `_decision(SafetyData row, String status)` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:100`
- `setState(()` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:142`
- `_row(SafetyData row)` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:165`
- `build(BuildContext context)` — `frontend/lib/features/alerts/screens/alerts_admin_screen.dart:234`

## AlertsBrowseScreen — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart`
Type: Flutter/Dart class; module: alerts; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _AlertsBrowseScreenState — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart`
Type: Flutter/Dart class; module: alerts; parent: State.
Attributes:
- `_api: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:30`
- `_pendingReviews: Future<bool>` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:31`
- `_search: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:32`
- `_pinIcons: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:34`
- `_view: _View` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:35`
- `_center: LatLng` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:36`
- `_viewer: LatLng?` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:37`
- `_searchCenter: LatLng?` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:38`
- `_zoom: double` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:39`
- `_error: String? _bounds, _category, _cursor,` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:40`
- `_loading: bool` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:41`
- `_showAllRecentAlerts: bool` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:42`
- `_alerts: List<CommunityAlert>` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:43`
- `_recentMediaUrls: Map<String, Future<String?>>` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:44`
- `_selectedPins: List<CommunityAlert>` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:45`
- `_selectedPinIndex: int` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:46`
- `_debounce: Timer?` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:47`
- `_request: int` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:48`
- `_feed: bool get` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:49`
- `result: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:53`
- `_view: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:92`
- `generation: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:99`
- `_loading: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:101`
- `_error: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:102`
- `_selectedPins: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:104`
- `_cursor: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:105`
- `_alerts: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:106`
- `isFeed: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:110`
- `isMap: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:111`
- `result: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:114`
- `next: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:126`
- `expand: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:127`
- `_alerts: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:132`
- `_cursor: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:133`
- `_loading: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:134`
- `cursor: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:137`
- `_error: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:142`
- `_loading: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:143`
- `_debounce: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:163`
- `_center: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:167`
- `_zoom: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:168`
- `bounds: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:173`
- `value: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:175`
- `_bounds: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:182`
- `_searchCenter: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:183`
- `preferences: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:191`
- `permission: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:204`
- `position: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:212`
- `point: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:218`
- `_viewer: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:222`
- `_searchCenter: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:223`
- `_bounds: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:224`
- `_center: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:225`
- `message: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:244`
- `submitted: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:266`
- `_category: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:276`
- `_view: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:277`
- `_showAllRecentAlerts: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:278`
- `color: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:285`
- `rows: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:340`
- `recorder: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:479`
- `canvas: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:480`
- `paint: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:481`
- `icon: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:491`
- `painter: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:492`
- `image: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:508`
- `bytes: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:509`
- `alert: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:522`
- `location: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:523`
- `pins: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:628`
- `_selectedPins: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:662`
- `_selectedPinIndex: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:663`
- `response: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:1002`
- `future: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:1030`
- `url: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:1042`
- `age: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:1057`
- `color: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:1065`
- `recentAlerts: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:1270`
- `aDate: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:1272`
- `bDate: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:1273`
- `_error: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:1449`
- `title: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:1485`
- `_bounds: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:1520`
- `_searchCenter: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:1521`
- `_view: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:1539`
- `_: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:1556`
- `_error: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:1609`
- `_: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:1668`
- `return: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:1673`
- `return: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:1677`
- `_view: unknown` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:1682`
- `preferences: final` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:1719`
Methods:
- `_hasPendingReviews()` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:50`
- `_openSafetyNetwork({bool reviews = false})` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:62`
- `initState()` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:71`
- `dispose()` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:79`
- `didChangeAppLifecycleState(AppLifecycleState state)` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:88`
- `_load({bool more = false})` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:97`
- `setState(()` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:100`
- `_switch(_View view)` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:147`
- `setState(()` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:151`
- `_scheduleLoad()` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:158`
- `_positionChanged(maps.CameraPosition camera)` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:165`
- `_mapIdle()` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:170`
- `_locate()` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:186`
- `setState(()` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:189`
- `_open(CommunityAlert alert)` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:254`
- `_create({bool announcement = false})` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:264`
- `_row(CommunityAlert alert)` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:283`
- `_results({bool preview = false})` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:309`
- `_filters()` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:391`
- `_preparePins()` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:475`
- `_closePinPreview()` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:518`
- `_pinPreview()` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:520`
- `_mapPane()` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:626`
- `_viewSwitch()` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:686`
- `_toggleRecentAlerts()` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:745`
- `setState(()` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:747`
- `_homeBanner({required bool footer})` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:752`
- `_homeSearch()` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:870`
- `_quickActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color iconColor,
    required VoidCallback onTap,
  })` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:923`
- `_recentMediaUrl(CommunityAlert alert)` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:997`
- `_recentThumbnail(CommunityAlert alert, Color color)` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:1015`
- `fallback()` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:1017`
- `_alertAge(DateTime? publishedAt)` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:1054`
- `_recentAlertCard(CommunityAlert alert)` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:1063`
- `_showAllQuickActions()` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:1184`
- `_overview()` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:1268`
- `build(BuildContext context)` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:1482`
- `_openProfile()` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:1714`

## _SafetyBadge — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart`
Type: Flutter/Dart class; module: alerts; parent: StatelessWidget.
Attributes:
- `label: String` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:1732`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/alerts/screens/alerts_browse_screen.dart:1734`

## AlertsPreferencesScreen — `frontend/lib/features/alerts/screens/alerts_preferences_screen.dart`
Type: Flutter/Dart class; module: alerts; parent: StatefulWidget.
Attributes:
- `placesOnly: bool` — `frontend/lib/features/alerts/screens/alerts_preferences_screen.dart:10`
Methods:
- No application-defined methods extracted.

## _AlertsPreferencesScreenState — `frontend/lib/features/alerts/screens/alerts_preferences_screen.dart`
Type: Flutter/Dart class; module: alerts; parent: State.
Attributes:
- `_data: Future<SafetyData>` — `frontend/lib/features/alerts/screens/alerts_preferences_screen.dart:19`
- `_busy: bool` — `frontend/lib/features/alerts/screens/alerts_preferences_screen.dart:20`
- `_message: String?` — `frontend/lib/features/alerts/screens/alerts_preferences_screen.dart:21`
- `_busy: unknown` — `frontend/lib/features/alerts/screens/alerts_preferences_screen.dart:26`
- `_message: unknown` — `frontend/lib/features/alerts/screens/alerts_preferences_screen.dart:27`
- `updated: final` — `frontend/lib/features/alerts/screens/alerts_preferences_screen.dart:30`
- `ready: final` — `frontend/lib/features/alerts/screens/alerts_preferences_screen.dart:34`
- `result: final` — `frontend/lib/features/alerts/screens/alerts_preferences_screen.dart:56`
- `permission: unknown` — `frontend/lib/features/alerts/screens/alerts_preferences_screen.dart:96`
- `point: final` — `frontend/lib/features/alerts/screens/alerts_preferences_screen.dart:104`
- `latitude: unknown` — `frontend/lib/features/alerts/screens/alerts_preferences_screen.dart:111`
- `longitude: unknown` — `frontend/lib/features/alerts/screens/alerts_preferences_screen.dart:112`
- `lat: final` — `frontend/lib/features/alerts/screens/alerts_preferences_screen.dart:140`
- `lng: unknown` — `frontend/lib/features/alerts/screens/alerts_preferences_screen.dart:141`
- `lat: unknown` — `frontend/lib/features/alerts/screens/alerts_preferences_screen.dart:143`
- `lng: unknown` — `frontend/lib/features/alerts/screens/alerts_preferences_screen.dart:144`
- `return: unknown` — `frontend/lib/features/alerts/screens/alerts_preferences_screen.dart:154`
- `data: final` — `frontend/lib/features/alerts/screens/alerts_preferences_screen.dart:184`
- `places: final` — `frontend/lib/features/alerts/screens/alerts_preferences_screen.dart:194`
Methods:
- `_change(String path, String method, SafetyData body)` — `frontend/lib/features/alerts/screens/alerts_preferences_screen.dart:22`
- `setState(()` — `frontend/lib/features/alerts/screens/alerts_preferences_screen.dart:25`
- `_addPlace(bool locationAllowed)` — `frontend/lib/features/alerts/screens/alerts_preferences_screen.dart:53`
- `build(BuildContext context)` — `frontend/lib/features/alerts/screens/alerts_preferences_screen.dart:170`

## AlertsProfileScreen — `frontend/lib/features/alerts/screens/alerts_profile_screen.dart`
Type: Flutter/Dart class; module: alerts; parent: StatelessWidget.
Attributes:
- `user: final` — `frontend/lib/features/alerts/screens/alerts_profile_screen.dart:13`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/alerts/screens/alerts_profile_screen.dart:10`

## _ActivityWithBack — `frontend/lib/features/alerts/screens/alerts_profile_screen.dart`
Type: Flutter/Dart class; module: alerts; parent: StatelessWidget.
Attributes:
- None extracted.
Methods:
- `build(BuildContext context)` — `frontend/lib/features/alerts/screens/alerts_profile_screen.dart:77`

## AlertsSupportScreen — `frontend/lib/features/alerts/screens/alerts_support_screen.dart`
Type: Flutter/Dart class; module: alerts; parent: StatefulWidget.
Attributes:
- `alertId: String?` — `frontend/lib/features/alerts/screens/alerts_support_screen.dart:8`
Methods:
- No application-defined methods extracted.

## _AlertsSupportScreenState — `frontend/lib/features/alerts/screens/alerts_support_screen.dart`
Type: Flutter/Dart class; module: alerts; parent: State.
Attributes:
- `_feedback: final` — `frontend/lib/features/alerts/screens/alerts_support_screen.dart:16`
- `_rating: int` — `frontend/lib/features/alerts/screens/alerts_support_screen.dart:17`
- `_sending: bool` — `frontend/lib/features/alerts/screens/alerts_support_screen.dart:18`
- `_message: String?` — `frontend/lib/features/alerts/screens/alerts_support_screen.dart:19`
- `_sending: unknown` — `frontend/lib/features/alerts/screens/alerts_support_screen.dart:29`
- `_message: unknown` — `frontend/lib/features/alerts/screens/alerts_support_screen.dart:30`
- `text: final` — `frontend/lib/features/alerts/screens/alerts_support_screen.dart:33`
Methods:
- `dispose()` — `frontend/lib/features/alerts/screens/alerts_support_screen.dart:20`
- `_send()` — `frontend/lib/features/alerts/screens/alerts_support_screen.dart:26`
- `setState(()` — `frontend/lib/features/alerts/screens/alerts_support_screen.dart:28`
- `build(BuildContext context)` — `frontend/lib/features/alerts/screens/alerts_support_screen.dart:52`

## EmergencyContactsScreen — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart`
Type: Flutter/Dart class; module: alerts; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _EmergencyContactsScreenState — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart`
Type: Flutter/Dart class; module: alerts; parent: State.
Attributes:
- `_phoneFormat: final` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:19`
- `_localMobileFormat: final` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:20`
- `_network: Future<SafetyData>` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:21`
- `_saving: bool` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:22`
- `_network: unknown` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:25`
- `updated: final` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:34`
- `latest: final SafetyData` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:44`
- `latest: unknown` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:46`
- `saved: final` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:53`
- `contacts: final` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:73`
- `existing: final` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:74`
- `form: final` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:77`
- `number: final` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:79`
- `entry: final` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:84`
- `number: final` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:112`
- `updated: final` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:149`
- `error: final` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:155`
- `contacts: final` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:160`
- `confirmed: final` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:161`
- `error: final` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:181`
- `data: final` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:228`
- `loading: final` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:229`
- `contacts: final` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:230`
- `data: unknown` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:246`
Methods:
- `_reload()` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:23`
- `_persist(
    SafetyData network,
    List<SafetyData> contacts,
  )` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:27`
- `setState(()` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:32`
- `_editContact(SafetyData network, [int? index])` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:71`
- `normalizePhone(String value)` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:78`
- `_removeContact(SafetyData network, int index)` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:158`
- `_showError(String error)` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:184`
- `build(BuildContext context)` — `frontend/lib/features/alerts/screens/emergency_contacts_screen.dart:188`

## EmergencySosScreen — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart`
Type: Flutter/Dart class; module: alerts; parent: StatefulWidget.
Attributes:
- `sessionId: String?` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:15`
- `recipient: bool` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:17`
Methods:
- No application-defined methods extracted.

## _EmergencySosScreenState — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart`
Type: Flutter/Dart class; module: alerts; parent: State.
Attributes:
- `_network: Future<SafetyData>` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:29`
- `_session: SafetyData?` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:30`
- `_locationError: String? _sessionId, _startKey, _error,` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:31`
- `_smsPoll: Timer? _countdown, _poll,` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:32`
- `_remaining: int?` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:33`
- `_share: bool` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:34`
- `_busy: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:35`
- `_refreshing: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:36`
- `_readingLocation: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:37`
- `_sequence: int` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:38`
- `_sendingSms: bool` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:39`
- `_smsStates: Map<String, String>` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:40`
- `_position: Position?` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:41`
- `_active: bool get` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:42`
- `_path: String get` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:43`
- `_sessionId: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:48`
- `_smsPoll: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:50`
- `return: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:54`
- `_poll: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:60`
- `_sessionId: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:64`
- `return: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:66`
- `_refreshing: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:86`
- `_error: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:87`
- `current: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:90`
- `id: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:98`
- `record: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:99`
- `_sessionId: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:102`
- `_session: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:103`
- `_sequence: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:104`
- `_error: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:112`
- `return: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:128`
- `_countdown: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:131`
- `confirmed: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:145`
- `_busy: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:170`
- `_error: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:171`
- `random: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:173`
- `started: SafetyData?` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:178`
- `record: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:180`
- `started: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:184`
- `_session: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:186`
- `_sessionId: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:187`
- `point: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:221`
- `point: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:230`
- `location: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:231`
- `recipients: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:239`
- `allowed: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:242`
- `body: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:247`
- `statuses: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:248`
- `key: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:250`
- `state: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:252`
- `state: key,` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:257`
- `session: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:269`
- `recipients: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:270`
- `statuses: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:272`
- `key: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:274`
- `next: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:275`
- `next: key,` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:277`
- `permission: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:306`
- `_readingLocation: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:320`
- `_locationError: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:321`
- `location: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:324`
- `return: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:338`
- `_readingLocation: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:342`
- `_locationError: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:343`
- `point: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:346`
- `return: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:351`
- `record: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:354`
- `_busy: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:377`
- `_error: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:378`
- `record: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:381`
- `_colors: ColorScheme get` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:401`
- `_dark: bool get` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:403`
- `_accent: Color get` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:404`
- `padding: EdgeInsets` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:409`
- `latitude: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:515`
- `selected: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:541`
- `seconds: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:604`
- `confirmed: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:615`
- `session: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:638`
- `status: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:639`
- `location: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:640`
- `latitude: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:641`
- `longitude: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:642`
- `accuracy: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:643`
- `point: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:644`
- `deadline: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:647`
- `started: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:648`
- `startedText: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:651`
- `active: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:654`
- `sharing: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:655`
- `contacts: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:657`
- `sentCount: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:658`
- `_: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:790`
- `contacts: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:840`
- `canStart: final` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:841`
- `_remaining: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:846`
- `_startKey: unknown` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:931`
Methods:
- `initState()` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:44`
- `dispose()` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:74`
- `_refresh({bool checkActive = false})` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:82`
- `setState(()` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:85`
- `_cancelCountdown()` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:120`
- `setState(()` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:123`
- `_beginCountdown()` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:125`
- `setState(()` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:130`
- `_confirmStart()` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:143`
- `_start()` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:166`
- `setState(()` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:169`
- `setState(()` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:200`
- `_smsKey(SafetyData contact)` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:211`
- `_sendEmergencySms(SafetyData record)` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:237`
- `_refreshSms()` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:267`
- `_compose(
    String phone, {
    required bool emergency,
  })` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:289`
- `_readPosition({required bool ask})` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:299`
- `_previewLocation()` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:316`
- `setState(()` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:319`
- `_updateLocation({bool ask = false, Position? position})` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:332`
- `setState(()` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:341`
- `_end(String status)` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:373`
- `setState(()` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:376`
- `_contacts()` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:396`
- `_banner(String title, String subtitle)` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:419`
- `_badge(IconData icon, {Color color = _green})` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:475`
- `_heading(String text)` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:484`
- `_locationCard({
    required String title,
    required double? latitude,
    required double? longitude,
    required num? accuracy,
    VoidCallback? update,
    String? action,
    required String empty,
  })` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:489`
- `_contactAvatar(String name)` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:529`
- `_chooseContact(
    List<SafetyData> contacts, {
    required bool call,
  })` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:536`
- `_callOptions(List<SafetyData> contacts)` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:568`
- `_elapsed(DateTime? started)` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:602`
- `_confirmEnd()` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:613`
- `_status()` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:636`
- `_setup()` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:836`
- `build(BuildContext context)` — `frontend/lib/features/alerts/screens/emergency_sos_screen.dart:1036`

## SafetyNetworkScreen — `frontend/lib/features/alerts/screens/safety_network_screen.dart`
Type: Flutter/Dart class; module: alerts; parent: StatefulWidget.
Attributes:
- `openReviews: bool` — `frontend/lib/features/alerts/screens/safety_network_screen.dart:12`
Methods:
- No application-defined methods extracted.

## _SafetyNetworkScreenState — `frontend/lib/features/alerts/screens/safety_network_screen.dart`
Type: Flutter/Dart class; module: alerts; parent: State.
Attributes:
- `_reviewing: bool` — `frontend/lib/features/alerts/screens/safety_network_screen.dart:22`
- `_network: Future<SafetyData>` — `frontend/lib/features/alerts/screens/safety_network_screen.dart:23`
- `_inbox: Future<SafetyData>` — `frontend/lib/features/alerts/screens/safety_network_screen.dart:24`
- `_saving: bool` — `frontend/lib/features/alerts/screens/safety_network_screen.dart:25`
- `_inbox: unknown` — `frontend/lib/features/alerts/screens/safety_network_screen.dart:29`
- `_network: unknown` — `frontend/lib/features/alerts/screens/safety_network_screen.dart:31`
- `data: SafetyData` — `frontend/lib/features/alerts/screens/safety_network_screen.dart:41`
- `updated: final` — `frontend/lib/features/alerts/screens/safety_network_screen.dart:45`
- `form: final` — `frontend/lib/features/alerts/screens/safety_network_screen.dart:55`
- `contact: final` — `frontend/lib/features/alerts/screens/safety_network_screen.dart:57`
- `confirmed: final` — `frontend/lib/features/alerts/screens/safety_network_screen.dart:123`
- `members: final` — `frontend/lib/features/alerts/screens/safety_network_screen.dart:167`
- `next: final` — `frontend/lib/features/alerts/screens/safety_network_screen.dart:213`
- `rows: final` — `frontend/lib/features/alerts/screens/safety_network_screen.dart:223`
Methods:
- `_reload()` — `frontend/lib/features/alerts/screens/safety_network_screen.dart:26`
- `_message(String text)` — `frontend/lib/features/alerts/screens/safety_network_screen.dart:34`
- `_change(
    String path,
    String method, [
    SafetyData data = const {},
  ])` — `frontend/lib/features/alerts/screens/safety_network_screen.dart:37`
- `setState(()` — `frontend/lib/features/alerts/screens/safety_network_screen.dart:43`
- `_add(SafetyData network)` — `frontend/lib/features/alerts/screens/safety_network_screen.dart:53`
- `_remove(SafetyData contact)` — `frontend/lib/features/alerts/screens/safety_network_screen.dart:121`
- `_openReview(SafetyData post)` — `frontend/lib/features/alerts/screens/safety_network_screen.dart:146`
- `_card(Widget child)` — `frontend/lib/features/alerts/screens/safety_network_screen.dart:155`
- `_more(SafetyData current)` — `frontend/lib/features/alerts/screens/safety_network_screen.dart:211`
- `build(BuildContext context)` — `frontend/lib/features/alerts/screens/safety_network_screen.dart:261`

## SosHistoryScreen — `frontend/lib/features/alerts/screens/sos_history_screen.dart`
Type: Flutter/Dart class; module: alerts; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _SosHistoryScreenState — `frontend/lib/features/alerts/screens/sos_history_screen.dart`
Type: Flutter/Dart class; module: alerts; parent: State.
Attributes:
- `_inbox: bool` — `frontend/lib/features/alerts/screens/sos_history_screen.dart:16`
- `_status: String?` — `frontend/lib/features/alerts/screens/sos_history_screen.dart:17`
- `_items: Future<SafetyData>` — `frontend/lib/features/alerts/screens/sos_history_screen.dart:18`
- `next: final` — `frontend/lib/features/alerts/screens/sos_history_screen.dart:29`
- `_inbox: unknown` — `frontend/lib/features/alerts/screens/sos_history_screen.dart:61`
- `_items: unknown` — `frontend/lib/features/alerts/screens/sos_history_screen.dart:62`
- `_status: unknown` — `frontend/lib/features/alerts/screens/sos_history_screen.dart:85`
- `_status: unknown` — `frontend/lib/features/alerts/screens/sos_history_screen.dart:88`
- `_items: unknown` — `frontend/lib/features/alerts/screens/sos_history_screen.dart:89`
- `current: final` — `frontend/lib/features/alerts/screens/sos_history_screen.dart:111`
- `rows: final` — `frontend/lib/features/alerts/screens/sos_history_screen.dart:112`
- `local: final` — `frontend/lib/features/alerts/screens/sos_history_screen.dart:163`
- `formats: final` — `frontend/lib/features/alerts/screens/sos_history_screen.dart:165`
Methods:
- `_load([String? cursor])` — `frontend/lib/features/alerts/screens/sos_history_screen.dart:19`
- `_refresh()` — `frontend/lib/features/alerts/screens/sos_history_screen.dart:25`
- `_more(SafetyData previous)` — `frontend/lib/features/alerts/screens/sos_history_screen.dart:27`
- `build(BuildContext context)` — `frontend/lib/features/alerts/screens/sos_history_screen.dart:35`
- `_time(BuildContext context, Object? value)` — `frontend/lib/features/alerts/screens/sos_history_screen.dart:161`

## AlertsApiException — `frontend/lib/features/alerts/services/alerts_api.dart`
Type: Flutter/Dart class; module: alerts; parent: none.
Attributes:
- `message: String` — `frontend/lib/features/alerts/services/alerts_api.dart:13`
Methods:
- No application-defined methods extracted.

## AlertsPage — `frontend/lib/features/alerts/services/alerts_api.dart`
Type: Flutter/Dart class; module: alerts; parent: none.
Attributes:
- `alerts: List<CommunityAlert>` — `frontend/lib/features/alerts/services/alerts_api.dart:22`
- `nextCursor: String?` — `frontend/lib/features/alerts/services/alerts_api.dart:24`
- `publicFallback: bool` — `frontend/lib/features/alerts/services/alerts_api.dart:25`
Methods:
- No application-defined methods extracted.

## AlertsApi — `frontend/lib/features/alerts/services/alerts_api.dart`
Type: Flutter/Dart class; module: alerts; parent: none.
Attributes:
- `query: String` — `frontend/lib/features/alerts/services/alerts_api.dart:42`
- `feed: bool` — `frontend/lib/features/alerts/services/alerts_api.dart:44`
- `map: bool` — `frontend/lib/features/alerts/services/alerts_api.dart:45`
- `includeOwn: bool` — `frontend/lib/features/alerts/services/alerts_api.dart:46`
- `json: final` — `frontend/lib/features/alerts/services/alerts_api.dart:49`
- `json: final` — `frontend/lib/features/alerts/services/alerts_api.dart:78`
- `suffix: String` — `frontend/lib/features/alerts/services/alerts_api.dart:84`
- `params: Map<String, String>` — `frontend/lib/features/alerts/services/alerts_api.dart:85`
- `method: String` — `frontend/lib/features/alerts/services/alerts_api.dart:87`
- `method: String` — `frontend/lib/features/alerts/services/alerts_api.dart:104`
- `headers: Map<String, String>` — `frontend/lib/features/alerts/services/alerts_api.dart:105`
- `method: String` — `frontend/lib/features/alerts/services/alerts_api.dart:118`
- `headers: Map<String, String>` — `frontend/lib/features/alerts/services/alerts_api.dart:119`
- `token: final` — `frontend/lib/features/alerts/services/alerts_api.dart:121`
- `uri: final` — `frontend/lib/features/alerts/services/alerts_api.dart:125`
- `request: final` — `frontend/lib/features/alerts/services/alerts_api.dart:128`
- `token: final` — `frontend/lib/features/alerts/services/alerts_api.dart:146`
- `uri: final` — `frontend/lib/features/alerts/services/alerts_api.dart:150`
- `request: unknown` — `frontend/lib/features/alerts/services/alerts_api.dart:153`
- `multipart: final` — `frontend/lib/features/alerts/services/alerts_api.dart:157`
- `size: final` — `frontend/lib/features/alerts/services/alerts_api.dart:161`
- `rethrow: unknown` — `frontend/lib/features/alerts/services/alerts_api.dart:172`
- `request: unknown` — `frontend/lib/features/alerts/services/alerts_api.dart:179`
- `result: final` — `frontend/lib/features/alerts/services/alerts_api.dart:186`
- `rethrow: unknown` — `frontend/lib/features/alerts/services/alerts_api.dart:189`
- `client: final` — `frontend/lib/features/alerts/services/alerts_api.dart:201`
- `response: unknown` — `frontend/lib/features/alerts/services/alerts_api.dart:204`
- `code: final` — `frontend/lib/features/alerts/services/alerts_api.dart:213`
- `401: unknown` — `frontend/lib/features/alerts/services/alerts_api.dart:226`
- `403: unknown` — `frontend/lib/features/alerts/services/alerts_api.dart:227`
- `404: unknown` — `frontend/lib/features/alerts/services/alerts_api.dart:231`
- `409: unknown` — `frontend/lib/features/alerts/services/alerts_api.dart:232`
- `400: unknown` — `frontend/lib/features/alerts/services/alerts_api.dart:233`
- `413: unknown` — `frontend/lib/features/alerts/services/alerts_api.dart:234`
- `_: unknown` — `frontend/lib/features/alerts/services/alerts_api.dart:235`
- `value: final` — `frontend/lib/features/alerts/services/alerts_api.dart:244`
- `_: unknown` — `frontend/lib/features/alerts/services/alerts_api.dart:261`
- `size: final` — `frontend/lib/features/alerts/services/alerts_api.dart:270`
Methods:
- `nearby({
    LatLng? viewer,
    String? bounds,
    String? category,
    String query = '',
    String? cursor,
    bool feed = false,
    bool map = false,
    bool includeOwn = false,
    LatLng? center,
  })` — `frontend/lib/features/alerts/services/alerts_api.dart:37`
- `detail(AlertDetailsArguments args)` — `frontend/lib/features/alerts/services/alerts_api.dart:76`

## AlertsPush — `frontend/lib/features/alerts/services/alerts_push.dart`
Type: Flutter/Dart class; module: alerts; parent: none.
Attributes:
- `_token: String?` — `frontend/lib/features/alerts/services/alerts_push.dart:14`
- `_generation: int` — `frontend/lib/features/alerts/services/alerts_push.dart:15`
- `_registering: Future<bool>?` — `frontend/lib/features/alerts/services/alerts_push.dart:16`
- `requestPermission: bool` — `frontend/lib/features/alerts/services/alerts_push.dart:19`
- `current: final` — `frontend/lib/features/alerts/services/alerts_push.dart:22`
- `generation: final` — `frontend/lib/features/alerts/services/alerts_push.dart:34`
- `token: final` — `frontend/lib/features/alerts/services/alerts_push.dart:36`
- `settings: final` — `frontend/lib/features/alerts/services/alerts_push.dart:40`
- `point: final` — `frontend/lib/features/alerts/services/alerts_push.dart:42`
- `old: final` — `frontend/lib/features/alerts/services/alerts_push.dart:46`
- `_token: unknown` — `frontend/lib/features/alerts/services/alerts_push.dart:64`
- `permission: final` — `frontend/lib/features/alerts/services/alerts_push.dart:74`
- `point: final` — `frontend/lib/features/alerts/services/alerts_push.dart:78`
- `token: final` — `frontend/lib/features/alerts/services/alerts_push.dart:95`
- `_token: unknown` — `frontend/lib/features/alerts/services/alerts_push.dart:96`
- `response: final` — `frontend/lib/features/alerts/services/alerts_push.dart:128`
- `id: final` — `frontend/lib/features/alerts/services/alerts_push.dart:138`
- `generation: final` — `frontend/lib/features/alerts/services/alerts_push.dart:147`
- `viewer: LatLng?` — `frontend/lib/features/alerts/services/alerts_push.dart:148`
- `preferences: final` — `frontend/lib/features/alerts/services/alerts_push.dart:150`
- `permission: final` — `frontend/lib/features/alerts/services/alerts_push.dart:153`
- `permission: unknown` — `frontend/lib/features/alerts/services/alerts_push.dart:155`
- `point: final` — `frontend/lib/features/alerts/services/alerts_push.dart:156`
- `viewer: unknown` — `frontend/lib/features/alerts/services/alerts_push.dart:161`
Methods:
- `register({
    bool requestPermission = false,
    LatLng? location,
  })` — `frontend/lib/features/alerts/services/alerts_push.dart:17`
- `_register(
    bool requestPermission,
    LatLng? location,
  )` — `frontend/lib/features/alerts/services/alerts_push.dart:29`
- `_currentLocation()` — `frontend/lib/features/alerts/services/alerts_push.dart:71`
- `_delete(String token)` — `frontend/lib/features/alerts/services/alerts_push.dart:88`
- `unregister()` — `frontend/lib/features/alerts/services/alerts_push.dart:92`
- `attach(BuildContext context)` — `frontend/lib/features/alerts/services/alerts_push.dart:112`
- `detach()` — `frontend/lib/features/alerts/services/alerts_push.dart:123`
- `refresh({LatLng? location})` — `frontend/lib/features/alerts/services/alerts_push.dart:125`
- `_consume(BuildContext context)` — `frontend/lib/features/alerts/services/alerts_push.dart:135`
- `_open(BuildContext context, Object? id)` — `frontend/lib/features/alerts/services/alerts_push.dart:144`

## SafetyApi — `frontend/lib/features/alerts/services/safety_api.dart`
Type: Flutter/Dart class; module: alerts; parent: none.
Attributes:
- `SafetyData: as` — `frontend/lib/features/alerts/services/safety_api.dart:31`
Methods:
- `get(String path, [Map<String, String> query = const {}])` — `frontend/lib/features/alerts/services/safety_api.dart:11`
- `data(String path)` — `frontend/lib/features/alerts/services/safety_api.dart:14`
- `write(
    String path,
    String method,
    SafetyData body, {
    String? key,
  })` — `frontend/lib/features/alerts/services/safety_api.dart:17`

## EmergencyDirectory — `frontend/lib/features/alerts/widgets/emergency_directory.dart`
Type: Flutter/Dart class; module: alerts; parent: StatelessWidget.
Attributes:
- None extracted.
Methods:
- `build(BuildContext context)` — `frontend/lib/features/alerts/widgets/emergency_directory.dart:43`

## ContactActions — `frontend/lib/features/alerts/widgets/emergency_directory.dart`
Type: Flutter/Dart class; module: alerts; parent: StatelessWidget.
Attributes:
- `phone: String` — `frontend/lib/features/alerts/widgets/emergency_directory.dart:157`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/alerts/widgets/emergency_directory.dart:158`

## _ContactActionButton — `frontend/lib/features/alerts/widgets/emergency_directory.dart`
Type: Flutter/Dart class; module: alerts; parent: StatelessWidget.
Attributes:
- `icon: IconData` — `frontend/lib/features/alerts/widgets/emergency_directory.dart:184`
- `label: String` — `frontend/lib/features/alerts/widgets/emergency_directory.dart:186`
- `onTap: VoidCallback` — `frontend/lib/features/alerts/widgets/emergency_directory.dart:187`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/alerts/widgets/emergency_directory.dart:188`

## ForgotPasswordRequestModel — `frontend/lib/features/auth/models/forgot_password_request_model.dart`
Type: Flutter/Dart class; module: auth; parent: none.
Attributes:
- `email: String` — `frontend/lib/features/auth/models/forgot_password_request_model.dart:2`
Methods:
- No application-defined methods extracted.

## ForgotPasswordResponseModel — `frontend/lib/features/auth/models/forgot_password_response_model.dart`
Type: Flutter/Dart class; module: auth; parent: none.
Attributes:
- `message: String` — `frontend/lib/features/auth/models/forgot_password_response_model.dart:2`
Methods:
- No application-defined methods extracted.

## LoginRequestModel — `frontend/lib/features/auth/models/login_request_model.dart`
Type: Flutter/Dart class; module: auth; parent: none.
Attributes:
- `email: String` — `frontend/lib/features/auth/models/login_request_model.dart:2`
- `password: String` — `frontend/lib/features/auth/models/login_request_model.dart:3`
Methods:
- No application-defined methods extracted.

## LoginResponseModel — `frontend/lib/features/auth/models/login_response_model.dart`
Type: Flutter/Dart class; module: auth; parent: none.
Attributes:
- `token: String` — `frontend/lib/features/auth/models/login_response_model.dart:2`
- `message: String?` — `frontend/lib/features/auth/models/login_response_model.dart:3`
- `user: Map<String, dynamic>?` — `frontend/lib/features/auth/models/login_response_model.dart:4`
Methods:
- No application-defined methods extracted.

## RegisterRequestModel — `frontend/lib/features/auth/models/register_request_model.dart`
Type: Flutter/Dart class; module: auth; parent: none.
Attributes:
- `fullName: String` — `frontend/lib/features/auth/models/register_request_model.dart:2`
- `email: String` — `frontend/lib/features/auth/models/register_request_model.dart:3`
- `password: String` — `frontend/lib/features/auth/models/register_request_model.dart:4`
Methods:
- No application-defined methods extracted.

## RegisterResponseModel — `frontend/lib/features/auth/models/register_response_model.dart`
Type: Flutter/Dart class; module: auth; parent: none.
Attributes:
- `message: String` — `frontend/lib/features/auth/models/register_response_model.dart:2`
- `user: Map<String, dynamic>?` — `frontend/lib/features/auth/models/register_response_model.dart:3`
- `token: String?` — `frontend/lib/features/auth/models/register_response_model.dart:4`
Methods:
- No application-defined methods extracted.

## ResetPasswordRequestModel — `frontend/lib/features/auth/models/reset_password_request_model.dart`
Type: Flutter/Dart class; module: auth; parent: none.
Attributes:
- `email: String` — `frontend/lib/features/auth/models/reset_password_request_model.dart:2`
- `otp: String` — `frontend/lib/features/auth/models/reset_password_request_model.dart:3`
- `newPassword: String` — `frontend/lib/features/auth/models/reset_password_request_model.dart:4`
Methods:
- No application-defined methods extracted.

## ResetPasswordResponseModel — `frontend/lib/features/auth/models/reset_password_response_model.dart`
Type: Flutter/Dart class; module: auth; parent: none.
Attributes:
- `message: String` — `frontend/lib/features/auth/models/reset_password_response_model.dart:2`
Methods:
- No application-defined methods extracted.

## VerifyOtpRequestModel — `frontend/lib/features/auth/models/verify_otp_request_model.dart`
Type: Flutter/Dart class; module: auth; parent: none.
Attributes:
- `email: String` — `frontend/lib/features/auth/models/verify_otp_request_model.dart:2`
- `otp: String` — `frontend/lib/features/auth/models/verify_otp_request_model.dart:3`
Methods:
- No application-defined methods extracted.

## VerifyOtpResponseModel — `frontend/lib/features/auth/models/verify_otp_response_model.dart`
Type: Flutter/Dart class; module: auth; parent: none.
Attributes:
- `message: String` — `frontend/lib/features/auth/models/verify_otp_response_model.dart:2`
- `token: String?` — `frontend/lib/features/auth/models/verify_otp_response_model.dart:3`
Methods:
- No application-defined methods extracted.

## AuthProvider — `frontend/lib/features/auth/providers/auth_provider.dart`
Type: Flutter/Dart class; module: auth; parent: ChangeNotifier.
Attributes:
- `_authService: AuthService` — `frontend/lib/features/auth/providers/auth_provider.dart:16`
- `_isLoading: bool` — `frontend/lib/features/auth/providers/auth_provider.dart:17`
- `_errorMessage: String?` — `frontend/lib/features/auth/providers/auth_provider.dart:19`
- `_recoveryEmail: String?` — `frontend/lib/features/auth/providers/auth_provider.dart:20`
- `_recoveryOtp: String?` — `frontend/lib/features/auth/providers/auth_provider.dart:21`
- `_user: UserModel?` — `frontend/lib/features/auth/providers/auth_provider.dart:22`
- `_authState: AuthState` — `frontend/lib/features/auth/providers/auth_provider.dart:23`
- `isLoading: bool get` — `frontend/lib/features/auth/providers/auth_provider.dart:24`
- `errorMessage: String? get` — `frontend/lib/features/auth/providers/auth_provider.dart:26`
- `recoveryEmail: String? get` — `frontend/lib/features/auth/providers/auth_provider.dart:27`
- `user: UserModel? get` — `frontend/lib/features/auth/providers/auth_provider.dart:28`
- `isAuthenticated: bool get` — `frontend/lib/features/auth/providers/auth_provider.dart:29`
- `authState: AuthState get` — `frontend/lib/features/auth/providers/auth_provider.dart:30`
- `_isLoading: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:33`
- `_errorMessage: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:34`
- `request: final` — `frontend/lib/features/auth/providers/auth_provider.dart:38`
- `response: final` — `frontend/lib/features/auth/providers/auth_provider.dart:39`
- `_isLoading: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:44`
- `_errorMessage: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:48`
- `_isLoading: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:49`
- `_errorMessage: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:55`
- `_isLoading: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:56`
- `_isLoading: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:63`
- `_errorMessage: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:64`
- `response: final` — `frontend/lib/features/auth/providers/auth_provider.dart:68`
- `_isLoading: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:73`
- `_errorMessage: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:77`
- `_isLoading: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:78`
- `_errorMessage: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:84`
- `_isLoading: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:85`
- `_isLoading: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:92`
- `_errorMessage: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:93`
- `request: final` — `frontend/lib/features/auth/providers/auth_provider.dart:97`
- `_isLoading: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:103`
- `_errorMessage: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:109`
- `_isLoading: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:110`
- `_isLoading: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:117`
- `_errorMessage: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:118`
- `request: final` — `frontend/lib/features/auth/providers/auth_provider.dart:122`
- `_recoveryEmail: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:124`
- `email: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:126`
- `_isLoading: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:127`
- `_errorMessage: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:131`
- `_isLoading: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:132`
- `_errorMessage: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:140`
- `_isLoading: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:145`
- `_errorMessage: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:147`
- `request: final` — `frontend/lib/features/auth/providers/auth_provider.dart:151`
- `_recoveryOtp: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:153`
- `_isLoading: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:155`
- `_errorMessage: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:159`
- `_isLoading: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:160`
- `_recoveryOtp: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:169`
- `_errorMessage: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:171`
- `_isLoading: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:176`
- `_errorMessage: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:178`
- `request: final` — `frontend/lib/features/auth/providers/auth_provider.dart:182`
- `_recoveryEmail: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:190`
- `_recoveryOtp: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:191`
- `_isLoading: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:192`
- `_errorMessage: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:197`
- `_isLoading: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:198`
- `_authState: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:205`
- `_isLoading: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:206`
- `_errorMessage: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:207`
- `token: final` — `frontend/lib/features/auth/providers/auth_provider.dart:209`
- `_authState: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:212`
- `_user: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:213`
- `_isLoading: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:214`
- `return: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:216`
- `userProfile: final` — `frontend/lib/features/auth/providers/auth_provider.dart:220`
- `_user: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:221`
- `_authState: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:222`
- `_isLoading: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:223`
- `errorStr: final` — `frontend/lib/features/auth/providers/auth_provider.dart:226`
- `_errorMessage: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:227`
- `_user: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:228`
- `_authState: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:229`
- `_isLoading: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:230`
- `_isLoading: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:242`
- `_user: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:260`
- `_recoveryEmail: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:262`
- `_recoveryOtp: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:263`
- `_errorMessage: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:264`
- `_authState: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:265`
- `_isLoading: unknown` — `frontend/lib/features/auth/providers/auth_provider.dart:266`
Methods:
- `login(String email, String password)` — `frontend/lib/features/auth/providers/auth_provider.dart:31`
- `loginWithGoogle(String idToken)` — `frontend/lib/features/auth/providers/auth_provider.dart:61`
- `register(String fullName, String email, String password)` — `frontend/lib/features/auth/providers/auth_provider.dart:90`
- `forgotPassword(String email)` — `frontend/lib/features/auth/providers/auth_provider.dart:115`
- `verifyOtp(String otp)` — `frontend/lib/features/auth/providers/auth_provider.dart:137`
- `resetPassword(String newPassword)` — `frontend/lib/features/auth/providers/auth_provider.dart:165`
- `checkSession()` — `frontend/lib/features/auth/providers/auth_provider.dart:203`
- `logout()` — `frontend/lib/features/auth/providers/auth_provider.dart:240`

## ForgotPasswordScreen — `frontend/lib/features/auth/screens/forgot_password_screen.dart`
Type: Flutter/Dart class; module: auth; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _ForgotPasswordScreenState — `frontend/lib/features/auth/screens/forgot_password_screen.dart`
Type: Flutter/Dart class; module: auth; parent: State.
Attributes:
- `_formKey: final` — `frontend/lib/features/auth/screens/forgot_password_screen.dart:19`
- `_emailController: TextEditingController` — `frontend/lib/features/auth/screens/forgot_password_screen.dart:20`
- `emailRegex: final` — `frontend/lib/features/auth/screens/forgot_password_screen.dart:32`
- `authProvider: final` — `frontend/lib/features/auth/screens/forgot_password_screen.dart:41`
- `success: final` — `frontend/lib/features/auth/screens/forgot_password_screen.dart:43`
Methods:
- `dispose()` — `frontend/lib/features/auth/screens/forgot_password_screen.dart:21`
- `_handleSendOtp()` — `frontend/lib/features/auth/screens/forgot_password_screen.dart:38`
- `build(BuildContext context)` — `frontend/lib/features/auth/screens/forgot_password_screen.dart:64`

## LoginScreen — `frontend/lib/features/auth/screens/login_screen.dart`
Type: Flutter/Dart class; module: auth; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _LoginScreenState — `frontend/lib/features/auth/screens/login_screen.dart`
Type: Flutter/Dart class; module: auth; parent: State.
Attributes:
- `_formKey: final` — `frontend/lib/features/auth/screens/login_screen.dart:22`
- `_emailController: TextEditingController` — `frontend/lib/features/auth/screens/login_screen.dart:23`
- `_passwordController: TextEditingController` — `frontend/lib/features/auth/screens/login_screen.dart:24`
- `_rememberMe: bool` — `frontend/lib/features/auth/screens/login_screen.dart:25`
- `emailRegex: final` — `frontend/lib/features/auth/screens/login_screen.dart:38`
- `authProvider: final` — `frontend/lib/features/auth/screens/login_screen.dart:54`
- `success: final` — `frontend/lib/features/auth/screens/login_screen.dart:56`
- `_rememberMe: unknown` — `frontend/lib/features/auth/screens/login_screen.dart:154`
Methods:
- `dispose()` — `frontend/lib/features/auth/screens/login_screen.dart:26`
- `_handleLogin()` — `frontend/lib/features/auth/screens/login_screen.dart:51`
- `build(BuildContext context)` — `frontend/lib/features/auth/screens/login_screen.dart:75`

## OtpVerificationScreen — `frontend/lib/features/auth/screens/otp_verification_screen.dart`
Type: Flutter/Dart class; module: auth; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _OtpVerificationScreenState — `frontend/lib/features/auth/screens/otp_verification_screen.dart`
Type: Flutter/Dart class; module: auth; parent: State.
Attributes:
- `_formKey: final` — `frontend/lib/features/auth/screens/otp_verification_screen.dart:19`
- `_otpController: TextEditingController` — `frontend/lib/features/auth/screens/otp_verification_screen.dart:20`
- `authProvider: final` — `frontend/lib/features/auth/screens/otp_verification_screen.dart:43`
- `success: final` — `frontend/lib/features/auth/screens/otp_verification_screen.dart:45`
- `recoveryEmail: final` — `frontend/lib/features/auth/screens/otp_verification_screen.dart:64`
Methods:
- `dispose()` — `frontend/lib/features/auth/screens/otp_verification_screen.dart:21`
- `_handleVerifyOtp()` — `frontend/lib/features/auth/screens/otp_verification_screen.dart:40`
- `build(BuildContext context)` — `frontend/lib/features/auth/screens/otp_verification_screen.dart:61`

## RegisterScreen — `frontend/lib/features/auth/screens/register_screen.dart`
Type: Flutter/Dart class; module: auth; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _RegisterScreenState — `frontend/lib/features/auth/screens/register_screen.dart`
Type: Flutter/Dart class; module: auth; parent: State.
Attributes:
- `_formKey: final` — `frontend/lib/features/auth/screens/register_screen.dart:22`
- `_fullNameController: TextEditingController` — `frontend/lib/features/auth/screens/register_screen.dart:23`
- `_emailController: TextEditingController` — `frontend/lib/features/auth/screens/register_screen.dart:24`
- `_passwordController: TextEditingController` — `frontend/lib/features/auth/screens/register_screen.dart:25`
- `_confirmPasswordController: TextEditingController` — `frontend/lib/features/auth/screens/register_screen.dart:26`
- `_agreedToTerms: bool` — `frontend/lib/features/auth/screens/register_screen.dart:28`
- `emailRegex: final` — `frontend/lib/features/auth/screens/register_screen.dart:50`
- `return: unknown` — `frontend/lib/features/auth/screens/register_screen.dart:83`
- `authProvider: final` — `frontend/lib/features/auth/screens/register_screen.dart:87`
- `success: final` — `frontend/lib/features/auth/screens/register_screen.dart:89`
- `_agreedToTerms: unknown` — `frontend/lib/features/auth/screens/register_screen.dart:175`
Methods:
- `dispose()` — `frontend/lib/features/auth/screens/register_screen.dart:29`
- `_handleRegister()` — `frontend/lib/features/auth/screens/register_screen.dart:76`
- `build(BuildContext context)` — `frontend/lib/features/auth/screens/register_screen.dart:109`

## ResetPasswordScreen — `frontend/lib/features/auth/screens/reset_password_screen.dart`
Type: Flutter/Dart class; module: auth; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _ResetPasswordScreenState — `frontend/lib/features/auth/screens/reset_password_screen.dart`
Type: Flutter/Dart class; module: auth; parent: State.
Attributes:
- `_formKey: final` — `frontend/lib/features/auth/screens/reset_password_screen.dart:19`
- `_passwordController: TextEditingController` — `frontend/lib/features/auth/screens/reset_password_screen.dart:20`
- `_confirmPasswordController: TextEditingController` — `frontend/lib/features/auth/screens/reset_password_screen.dart:21`
- `authProvider: final` — `frontend/lib/features/auth/screens/reset_password_screen.dart:53`
- `success: final` — `frontend/lib/features/auth/screens/reset_password_screen.dart:55`
Methods:
- `dispose()` — `frontend/lib/features/auth/screens/reset_password_screen.dart:23`
- `_handleResetPassword()` — `frontend/lib/features/auth/screens/reset_password_screen.dart:50`
- `build(BuildContext context)` — `frontend/lib/features/auth/screens/reset_password_screen.dart:76`

## AuthService — `frontend/lib/features/auth/services/auth_service.dart`
Type: Flutter/Dart class; module: auth; parent: none.
Attributes:
- `url: final` — `frontend/lib/features/auth/services/auth_service.dart:20`
- `response: final` — `frontend/lib/features/auth/services/auth_service.dart:21`
- `responseBody: final` — `frontend/lib/features/auth/services/auth_service.dart:32`
- `errorMessage: final` — `frontend/lib/features/auth/services/auth_service.dart:38`
- `rethrow: unknown` — `frontend/lib/features/auth/services/auth_service.dart:43`
- `url: final` — `frontend/lib/features/auth/services/auth_service.dart:51`
- `response: final` — `frontend/lib/features/auth/services/auth_service.dart:52`
- `responseBody: final` — `frontend/lib/features/auth/services/auth_service.dart:63`
- `errorMessage: final` — `frontend/lib/features/auth/services/auth_service.dart:69`
- `rethrow: unknown` — `frontend/lib/features/auth/services/auth_service.dart:75`
- `url: final` — `frontend/lib/features/auth/services/auth_service.dart:83`
- `response: final` — `frontend/lib/features/auth/services/auth_service.dart:84`
- `responseBody: final` — `frontend/lib/features/auth/services/auth_service.dart:95`
- `errorMessage: final` — `frontend/lib/features/auth/services/auth_service.dart:101`
- `rethrow: unknown` — `frontend/lib/features/auth/services/auth_service.dart:106`
- `url: final` — `frontend/lib/features/auth/services/auth_service.dart:116`
- `response: final` — `frontend/lib/features/auth/services/auth_service.dart:119`
- `responseBody: final` — `frontend/lib/features/auth/services/auth_service.dart:130`
- `errorMessage: final` — `frontend/lib/features/auth/services/auth_service.dart:136`
- `rethrow: unknown` — `frontend/lib/features/auth/services/auth_service.dart:142`
- `url: final` — `frontend/lib/features/auth/services/auth_service.dart:152`
- `response: final` — `frontend/lib/features/auth/services/auth_service.dart:153`
- `responseBody: final` — `frontend/lib/features/auth/services/auth_service.dart:164`
- `errorMessage: final` — `frontend/lib/features/auth/services/auth_service.dart:170`
- `rethrow: unknown` — `frontend/lib/features/auth/services/auth_service.dart:175`
- `url: final` — `frontend/lib/features/auth/services/auth_service.dart:185`
- `response: final` — `frontend/lib/features/auth/services/auth_service.dart:188`
- `responseBody: final` — `frontend/lib/features/auth/services/auth_service.dart:199`
- `errorMessage: final` — `frontend/lib/features/auth/services/auth_service.dart:205`
- `rethrow: unknown` — `frontend/lib/features/auth/services/auth_service.dart:211`
- `token: final` — `frontend/lib/features/auth/services/auth_service.dart:219`
- `url: final` — `frontend/lib/features/auth/services/auth_service.dart:223`
- `response: final` — `frontend/lib/features/auth/services/auth_service.dart:225`
- `responseBody: final` — `frontend/lib/features/auth/services/auth_service.dart:236`
- `userData: final` — `frontend/lib/features/auth/services/auth_service.dart:240`
- `errorMessage: final` — `frontend/lib/features/auth/services/auth_service.dart:246`
- `rethrow: unknown` — `frontend/lib/features/auth/services/auth_service.dart:252`
Methods:
- `login(LoginRequestModel request)` — `frontend/lib/features/auth/services/auth_service.dart:18`
- `loginWithGoogle(String idToken)` — `frontend/lib/features/auth/services/auth_service.dart:48`
- `register(RegisterRequestModel request)` — `frontend/lib/features/auth/services/auth_service.dart:80`
- `forgotPassword(
    ForgotPasswordRequestModel request,
  )` — `frontend/lib/features/auth/services/auth_service.dart:111`
- `verifyOtp(
    VerifyOtpRequestModel request,
  )` — `frontend/lib/features/auth/services/auth_service.dart:147`
- `resetPassword(
    ResetPasswordRequestModel request,
  )` — `frontend/lib/features/auth/services/auth_service.dart:180`
- `getProfile()` — `frontend/lib/features/auth/services/auth_service.dart:216`

## GoogleAuthService — `frontend/lib/features/auth/services/google_auth_service.dart`
Type: Flutter/Dart class; module: auth; parent: none.
Attributes:
- `_initialized: bool` — `frontend/lib/features/auth/services/google_auth_service.dart:6`
- `_initialized: unknown` — `frontend/lib/features/auth/services/google_auth_service.dart:16`
- `account: final GoogleSignInAccount` — `frontend/lib/features/auth/services/google_auth_service.dart:34`
- `googleAuth: final GoogleSignInAuthentication` — `frontend/lib/features/auth/services/google_auth_service.dart:38`
Methods:
- `_initIfNeeded()` — `frontend/lib/features/auth/services/google_auth_service.dart:7`
- `signInWithGoogle()` — `frontend/lib/features/auth/services/google_auth_service.dart:22`

## BillsViewSwitch — `frontend/lib/features/bills/bills_view_switch.dart`
Type: Flutter/Dart class; module: bills; parent: StatelessWidget.
Attributes:
- `mapSelected: bool` — `frontend/lib/features/bills/bills_view_switch.dart:5`
- `onSwitch: VoidCallback` — `frontend/lib/features/bills/bills_view_switch.dart:6`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/bills/bills_view_switch.dart:13`
- `_option(
    BuildContext context,
    String label,
    IconData icon,
    bool selected,
  )` — `frontend/lib/features/bills/bills_view_switch.dart:25`

## FinanceApi — `frontend/lib/features/bills/finance_api.dart`
Type: Flutter/Dart class; module: bills; parent: none.
Attributes:
- `token: final` — `frontend/lib/features/bills/finance_api.dart:12`
- `uri: final` — `frontend/lib/features/bills/finance_api.dart:16`
- `headers: final` — `frontend/lib/features/bills/finance_api.dart:17`
- `request: final` — `frontend/lib/features/bills/finance_api.dart:21`
- `client: final` — `frontend/lib/features/bills/finance_api.dart:24`
- `sent: final` — `frontend/lib/features/bills/finance_api.dart:26`
- `result: final` — `frontend/lib/features/bills/finance_api.dart:29`
- `decoded: dynamic` — `frontend/lib/features/bills/finance_api.dart:30`
- `decoded: unknown` — `frontend/lib/features/bills/finance_api.dart:32`
- `query: final` — `frontend/lib/features/bills/finance_api.dart:58`
Methods:
- `request(
    String method,
    String path, [
    Map<String, dynamic>? body,
  ])` — `frontend/lib/features/bills/finance_api.dart:7`
- `addBill(Map<String, dynamic> data)` — `frontend/lib/features/bills/finance_api.dart:66`
- `updateBill(String id, Map<String, dynamic> data)` — `frontend/lib/features/bills/finance_api.dart:69`
- `markPaid(String id, num amount)` — `frontend/lib/features/bills/finance_api.dart:71`
- `removeBill(String id)` — `frontend/lib/features/bills/finance_api.dart:73`
- `addEntry(Map<String, dynamic> data)` — `frontend/lib/features/bills/finance_api.dart:74`
- `removeEntry(String id)` — `frontend/lib/features/bills/finance_api.dart:76`
- `setBudget(String category, num limit)` — `frontend/lib/features/bills/finance_api.dart:78`
- `removeBudget(String category)` — `frontend/lib/features/bills/finance_api.dart:83`
- `addGoal(String name, num target)` — `frontend/lib/features/bills/finance_api.dart:85`
- `contribute(String id, num amount)` — `frontend/lib/features/bills/finance_api.dart:87`
- `removeGoal(String id)` — `frontend/lib/features/bills/finance_api.dart:89`

## FinanceHubScreen — `frontend/lib/features/bills/finance_hub_screen.dart`
Type: Flutter/Dart class; module: bills; parent: StatefulWidget.
Attributes:
- `initialProvider: String?` — `frontend/lib/features/bills/finance_hub_screen.dart:11`
- `api: FinanceApi?` — `frontend/lib/features/bills/finance_hub_screen.dart:12`
Methods:
- No application-defined methods extracted.

## _FinanceHubScreenState — `frontend/lib/features/bills/finance_hub_screen.dart`
Type: Flutter/Dart class; module: bills; parent: State.
Attributes:
- `_api: FinanceApi` — `frontend/lib/features/bills/finance_hub_screen.dart:20`
- `_notificationsAllowed: bool?` — `frontend/lib/features/bills/finance_hub_screen.dart:21`
- `_data: Future<Map<String, dynamic>>` — `frontend/lib/features/bills/finance_hub_screen.dart:22`
- `next: final` — `frontend/lib/features/bills/finance_hub_screen.dart:35`
- `_data: unknown` — `frontend/lib/features/bills/finance_hub_screen.dart:40`
- `events: final` — `frontend/lib/features/bills/finance_hub_screen.dart:45`
- `continue: unknown` — `frontend/lib/features/bills/finance_hub_screen.dart:49`
- `due: final` — `frontend/lib/features/bills/finance_hub_screen.dart:51`
- `id: final` — `frontend/lib/features/bills/finance_hub_screen.dart:53`
- `estimate: final` — `frontend/lib/features/bills/finance_hub_screen.dart:54`
- `amountLabel: final` — `frontend/lib/features/bills/finance_hub_screen.dart:57`
- `original: final` — `frontend/lib/features/bills/finance_hub_screen.dart:60`
- `now: final` — `frontend/lib/features/bills/finance_hub_screen.dart:62`
- `recurring: final` — `frontend/lib/features/bills/finance_hub_screen.dart:63`
- `lastDay: final` — `frontend/lib/features/bills/finance_hub_screen.dart:67`
- `day: final` — `frontend/lib/features/bills/finance_hub_screen.dart:68`
- `month: unknown` — `frontend/lib/features/bills/finance_hub_screen.dart:107`
- `allowed: final` — `frontend/lib/features/bills/finance_hub_screen.dart:111`
- `summary: final` — `frontend/lib/features/bills/finance_hub_screen.dart:113`
- `budgets: final` — `frontend/lib/features/bills/finance_hub_screen.dart:114`
- `values: final` — `frontend/lib/features/bills/finance_hub_screen.dart:116`
- `now: final` — `frontend/lib/features/bills/finance_hub_screen.dart:118`
- `route: final` — `frontend/lib/features/bills/finance_hub_screen.dart:158`
- `existingProvider: final` — `frontend/lib/features/bills/finance_hub_screen.dart:170`
- `provider: final` — `frontend/lib/features/bills/finance_hub_screen.dart:179`
- `providerChoice: String?` — `frontend/lib/features/bills/finance_hub_screen.dart:180`
- `formError: String?` — `frontend/lib/features/bills/finance_hub_screen.dart:186`
- `reference: final` — `frontend/lib/features/bills/finance_hub_screen.dart:187`
- `amount: final` — `frontend/lib/features/bills/finance_hub_screen.dart:190`
- `data: final` — `frontend/lib/features/bills/finance_hub_screen.dart:200`
- `category: unknown` — `frontend/lib/features/bills/finance_hub_screen.dart:235`
- `providerChoice: unknown` — `frontend/lib/features/bills/finance_hub_screen.dart:236`
- `formError: unknown` — `frontend/lib/features/bills/finance_hub_screen.dart:238`
- `providerChoice: unknown` — `frontend/lib/features/bills/finance_hub_screen.dart:259`
- `formError: unknown` — `frontend/lib/features/bills/finance_hub_screen.dart:261`
- `source: final` — `frontend/lib/features/bills/finance_hub_screen.dart:305`
- `image: final` — `frontend/lib/features/bills/finance_hub_screen.dart:328`
- `recognizer: final` — `frontend/lib/features/bills/finance_hub_screen.dart:330`
- `text: final` — `frontend/lib/features/bills/finance_hub_screen.dart:334`
- `amountMatch: final` — `frontend/lib/features/bills/finance_hub_screen.dart:337`
- `referenceMatch: final` — `frontend/lib/features/bills/finance_hub_screen.dart:341`
- `category: unknown` — `frontend/lib/features/bills/finance_hub_screen.dart:362`
- `providerChoice: unknown` — `frontend/lib/features/bills/finance_hub_screen.dart:363`
- `break: unknown` — `frontend/lib/features/bills/finance_hub_screen.dart:365`
- `dateMatch: final` — `frontend/lib/features/bills/finance_hub_screen.dart:369`
- `parsed: final` — `frontend/lib/features/bills/finance_hub_screen.dart:377`
- `selected: final` — `frontend/lib/features/bills/finance_hub_screen.dart:414`
- `value: final` — `frontend/lib/features/bills/finance_hub_screen.dart:449`
- `value: unknown` — `frontend/lib/features/bills/finance_hub_screen.dart:451`
- `return: unknown` — `frontend/lib/features/bills/finance_hub_screen.dart:457`
- `category: final` — `frontend/lib/features/bills/finance_hub_screen.dart:485`
- `amount: final` — `frontend/lib/features/bills/finance_hub_screen.dart:486`
- `note: final` — `frontend/lib/features/bills/finance_hub_screen.dart:487`
- `data: final` — `frontend/lib/features/bills/finance_hub_screen.dart:488`
- `value: final` — `frontend/lib/features/bills/finance_hub_screen.dart:523`
- `return: unknown` — `frontend/lib/features/bills/finance_hub_screen.dart:525`
- `category: final` — `frontend/lib/features/bills/finance_hub_screen.dart:543`
- `limit: final` — `frontend/lib/features/bills/finance_hub_screen.dart:544`
- `result: final` — `frontend/lib/features/bills/finance_hub_screen.dart:545`
- `value: final` — `frontend/lib/features/bills/finance_hub_screen.dart:576`
- `name: final` — `frontend/lib/features/bills/finance_hub_screen.dart:594`
- `target: final` — `frontend/lib/features/bills/finance_hub_screen.dart:595`
- `result: final` — `frontend/lib/features/bills/finance_hub_screen.dart:596`
- `value: final` — `frontend/lib/features/bills/finance_hub_screen.dart:623`
- `controller: final` — `frontend/lib/features/bills/finance_hub_screen.dart:640`
- `value: final` — `frontend/lib/features/bills/finance_hub_screen.dart:641`
- `amount: final` — `frontend/lib/features/bills/finance_hub_screen.dart:658`
- `confirmed: final` — `frontend/lib/features/bills/finance_hub_screen.dart:684`
- `icon: IconData` — `frontend/lib/features/bills/finance_hub_screen.dart:709`
- `bills: final` — `frontend/lib/features/bills/finance_hub_screen.dart:741`
- `now: final` — `frontend/lib/features/bills/finance_hub_screen.dart:742`
- `due: final` — `frontend/lib/features/bills/finance_hub_screen.dart:743`
- `summary: final` — `frontend/lib/features/bills/finance_hub_screen.dart:794`
- `summary: final` — `frontend/lib/features/bills/finance_hub_screen.dart:851`
- `totals: final` — `frontend/lib/features/bills/finance_hub_screen.dart:852`
- `values: final` — `frontend/lib/features/bills/finance_hub_screen.dart:867`
- `spent: final` — `frontend/lib/features/bills/finance_hub_screen.dart:868`
- `limit: final` — `frontend/lib/features/bills/finance_hub_screen.dart:869`
- `data: final` — `frontend/lib/features/bills/finance_hub_screen.dart:1015`
Methods:
- `initState()` — `frontend/lib/features/bills/finance_hub_screen.dart:23`
- `_reload()` — `frontend/lib/features/bills/finance_hub_screen.dart:33`
- `setState(()` — `frontend/lib/features/bills/finance_hub_screen.dart:39`
- `_syncReminders(Map<String, dynamic> data)` — `frontend/lib/features/bills/finance_hub_screen.dart:43`
- `_money(num? value)` — `frontend/lib/features/bills/finance_hub_screen.dart:137`
- `_date(String? value)` — `frontend/lib/features/bills/finance_hub_screen.dart:138`
- `_addBill([Map<String, dynamic>? existing])` — `frontend/lib/features/bills/finance_hub_screen.dart:168`
- `_addEntry({String kind = 'expense'})` — `frontend/lib/features/bills/finance_hub_screen.dart:483`
- `_setBudget()` — `frontend/lib/features/bills/finance_hub_screen.dart:541`
- `_addGoal()` — `frontend/lib/features/bills/finance_hub_screen.dart:592`
- `_section(String title, List<Widget> children)` — `frontend/lib/features/bills/finance_hub_screen.dart:670`
- `_card({
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    VoidCallback? onEdit,
    VoidCallback? onRemove,
    IconData icon = Icons.receipt_outlined,
  })` — `frontend/lib/features/bills/finance_hub_screen.dart:702`
- `_bills(Map<String, dynamic> data)` — `frontend/lib/features/bills/finance_hub_screen.dart:739`
- `_ledger(Map<String, dynamic> data)` — `frontend/lib/features/bills/finance_hub_screen.dart:792`
- `_budgets(Map<String, dynamic> data)` — `frontend/lib/features/bills/finance_hub_screen.dart:849`
- `_goals(Map<String, dynamic> data)` — `frontend/lib/features/bills/finance_hub_screen.dart:915`
- `build(BuildContext context)` — `frontend/lib/features/bills/finance_hub_screen.dart:964`

## PaymentHelpScreen — `frontend/lib/features/bills/payment_help_screen.dart`
Type: Flutter/Dart class; module: bills; parent: StatefulWidget.
Attributes:
- `initialTab: int` — `frontend/lib/features/bills/payment_help_screen.dart:12`
- `showDashboardSwitch: bool` — `frontend/lib/features/bills/payment_help_screen.dart:13`
Methods:
- No application-defined methods extracted.

## _PaymentHelpScreenState — `frontend/lib/features/bills/payment_help_screen.dart`
Type: Flutter/Dart class; module: bills; parent: State.
Attributes:
- `_api: FinanceApi` — `frontend/lib/features/bills/payment_help_screen.dart:72`
- `_tabs: TabController` — `frontend/lib/features/bills/payment_help_screen.dart:74`
- `_places: List<Map<String, dynamic>>` — `frontend/lib/features/bills/payment_help_screen.dart:78`
- `_selected: Map<String, dynamic>?` — `frontend/lib/features/bills/payment_help_screen.dart:79`
- `_billCategory: String` — `frontend/lib/features/bills/payment_help_screen.dart:80`
- `_placeKind: String` — `frontend/lib/features/bills/payment_help_screen.dart:81`
- `_error: String?` — `frontend/lib/features/bills/payment_help_screen.dart:82`
- `_requested: bool` — `frontend/lib/features/bills/payment_help_screen.dart:83`
- `_loading: bool` — `frontend/lib/features/bills/payment_help_screen.dart:84`
- `_showSearch: bool` — `frontend/lib/features/bills/payment_help_screen.dart:85`
- `_placesFetchedAt: DateTime?` — `frontend/lib/features/bills/payment_help_screen.dart:86`
- `_savedPlaces: bool` — `frontend/lib/features/bills/payment_help_screen.dart:87`
- `_usingListedPlaces: bool` — `frontend/lib/features/bills/payment_help_screen.dart:88`
- `_tabs: unknown` — `frontend/lib/features/bills/payment_help_screen.dart:93`
- `latitude: final` — `frontend/lib/features/bills/payment_help_screen.dart:119`
- `longitude: final` — `frontend/lib/features/bills/payment_help_screen.dart:120`
- `7000: unknown` — `frontend/lib/features/bills/payment_help_screen.dart:131`
- `center: final` — `frontend/lib/features/bills/payment_help_screen.dart:136`
- `listed: final` — `frontend/lib/features/bills/payment_help_screen.dart:137`
- `previous: final` — `frontend/lib/features/bills/payment_help_screen.dart:138`
- `_requested: unknown` — `frontend/lib/features/bills/payment_help_screen.dart:139`
- `_loading: unknown` — `frontend/lib/features/bills/payment_help_screen.dart:141`
- `_error: unknown` — `frontend/lib/features/bills/payment_help_screen.dart:142`
- `_selected: unknown` — `frontend/lib/features/bills/payment_help_screen.dart:143`
- `_places: unknown` — `frontend/lib/features/bills/payment_help_screen.dart:144`
- `_placesFetchedAt: unknown` — `frontend/lib/features/bills/payment_help_screen.dart:146`
- `_savedPlaces: unknown` — `frontend/lib/features/bills/payment_help_screen.dart:147`
- `_usingListedPlaces: unknown` — `frontend/lib/features/bills/payment_help_screen.dart:148`
- `result: final` — `frontend/lib/features/bills/payment_help_screen.dart:152`
- `live: final` — `frontend/lib/features/bills/payment_help_screen.dart:157`
- `_places: unknown` — `frontend/lib/features/bills/payment_help_screen.dart:162`
- `_usingListedPlaces: unknown` — `frontend/lib/features/bills/payment_help_screen.dart:163`
- `_placesFetchedAt: unknown` — `frontend/lib/features/bills/payment_help_screen.dart:164`
- `_savedPlaces: unknown` — `frontend/lib/features/bills/payment_help_screen.dart:169`
- `_error: unknown` — `frontend/lib/features/bills/payment_help_screen.dart:175`
- `_savedPlaces: unknown` — `frontend/lib/features/bills/payment_help_screen.dart:176`
- `permission: unknown` — `frontend/lib/features/bills/payment_help_screen.dart:191`
- `position: final` — `frontend/lib/features/bills/payment_help_screen.dart:197`
- `target: final` — `frontend/lib/features/bills/payment_help_screen.dart:199`
- `_center: unknown` — `frontend/lib/features/bills/payment_help_screen.dart:200`
- `visible: final` — `frontend/lib/features/bills/payment_help_screen.dart:412`
- `_billCategory: unknown` — `frontend/lib/features/bills/payment_help_screen.dart:456`
- `_placeKind: unknown` — `frontend/lib/features/bills/payment_help_screen.dart:488`
- `_selected: unknown` — `frontend/lib/features/bills/payment_help_screen.dart:489`
- `_placeKind: unknown` — `frontend/lib/features/bills/payment_help_screen.dart:514`
Methods:
- `initState()` — `frontend/lib/features/bills/payment_help_screen.dart:89`
- `dispose()` — `frontend/lib/features/bills/payment_help_screen.dart:107`
- `_refreshPlaces({maps.LatLng? target})` — `frontend/lib/features/bills/payment_help_screen.dart:133`
- `setState(()` — `frontend/lib/features/bills/payment_help_screen.dart:140`
- `_locate()` — `frontend/lib/features/bills/payment_help_screen.dart:183`
- `_openGuide(String url)` — `frontend/lib/features/bills/payment_help_screen.dart:214`
- `_selectPlace(Map<String, dynamic> place)` — `frontend/lib/features/bills/payment_help_screen.dart:228`
- `setState(()` — `frontend/lib/features/bills/payment_help_screen.dart:230`
- `_showLegend()` — `frontend/lib/features/bills/payment_help_screen.dart:296`
- `_guide(String title, String steps, String url)` — `frontend/lib/features/bills/payment_help_screen.dart:323`
- `_guides()` — `frontend/lib/features/bills/payment_help_screen.dart:343`
- `_filters()` — `frontend/lib/features/bills/payment_help_screen.dart:378`
- `_placeSheet()` — `frontend/lib/features/bills/payment_help_screen.dart:410`
- `_mapView()` — `frontend/lib/features/bills/payment_help_screen.dart:567`
- `build(BuildContext context)` — `frontend/lib/features/bills/payment_help_screen.dart:680`

## ServiceShortcut — `frontend/lib/features/dashboard/models/service_shortcut.dart`
Type: Flutter/Dart class; module: dashboard; parent: none.
Attributes:
- `key: String` — `frontend/lib/features/dashboard/models/service_shortcut.dart:4`
- `module: String` — `frontend/lib/features/dashboard/models/service_shortcut.dart:5`
- `title: String` — `frontend/lib/features/dashboard/models/service_shortcut.dart:6`
- `subtitle: String` — `frontend/lib/features/dashboard/models/service_shortcut.dart:7`
- `kind: String` — `frontend/lib/features/dashboard/models/service_shortcut.dart:8`
- `targetId: String` — `frontend/lib/features/dashboard/models/service_shortcut.dart:9`
- `iconKey: String` — `frontend/lib/features/dashboard/models/service_shortcut.dart:10`
- `icon: IconData get` — `frontend/lib/features/dashboard/models/service_shortcut.dart:42`
- `_: unknown` — `frontend/lib/features/dashboard/models/service_shortcut.dart:63`
Methods:
- No application-defined methods extracted.

## PersonalizationSnapshot — `frontend/lib/features/dashboard/models/service_shortcut.dart`
Type: Flutter/Dart class; module: dashboard; parent: none.
Attributes:
- `recent: List<ServiceShortcut>` — `frontend/lib/features/dashboard/models/service_shortcut.dart:68`
- `saved: List<ServiceShortcut>` — `frontend/lib/features/dashboard/models/service_shortcut.dart:69`
Methods:
- No application-defined methods extracted.

## DashboardHomeScreen — `frontend/lib/features/dashboard/screens/dashboard_home_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: StatelessWidget.
Attributes:
- None extracted.
Methods:
- `build(BuildContext context)` — `frontend/lib/features/dashboard/screens/dashboard_home_screen.dart:5`

## DashboardSearchScreen — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _DashboardSearchScreenState — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: State.
Attributes:
- `_controller: final` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:22`
- `_query: String` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:23`
- `_governmentSearchDelay: Timer?` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:24`
- `_governmentResults: List<GovernmentServiceItem>` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:25`
- `query: final` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:247`
- `return: unknown` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:250`
- `_governmentSearchDelay: unknown` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:252`
- `results: final` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:254`
- `q: final` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:266`
- `modules: final` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:268`
- `government: final` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:278`
- `scheme: final` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:286`
- `dark: final` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:287`
- `results: final` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:288`
- `return: unknown` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:352`
- `shortcut: final` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:354`
- `return: unknown` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:358`
Methods:
- `dispose()` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:236`
- `_onQueryChanged(String value)` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:243`
- `setState(()` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:245`
- `build(BuildContext context)` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:283`
- `_open(_SearchItem item)` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:343`

## _ResultCard — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: StatelessWidget.
Attributes:
- `item: _SearchItem` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:368`
- `onTap: VoidCallback` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:369`
- `dark: final` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:373`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:371`

## _NoResults — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: StatelessWidget.
Attributes:
- `query: String` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:445`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:447`

## _SearchItem — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: none.
Attributes:
- `subtitle: String title,` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:489`
- `icon: IconData` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:490`
- `route: String?` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:491`
- `keywords: List<String>` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:492`
- `kind: String` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:493`
- `targetId: String?` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:494`
- `iconKey: String` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:495`
- `governmentService: GovernmentServiceItem?` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:496`
- `destination: final` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:509`
- `subtitle: unknown` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:527`
- `icon: unknown` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:530`
- `route: unknown` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:531`
- `keywords: unknown` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:532`
- `kind: unknown` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:533`
- `targetId: unknown` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:534`
- `iconKey: unknown` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:535`
- `governmentService: unknown` — `frontend/lib/features/dashboard/screens/dashboard_search_screen.dart:536`
Methods:
- No application-defined methods extracted.

## HomeScreen — `frontend/lib/features/dashboard/screens/home_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _HomeScreenState — `frontend/lib/features/dashboard/screens/home_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: State.
Attributes:
- `_selectedIndex: int` — `frontend/lib/features/dashboard/screens/home_screen.dart:30`
- `_locationText: String` — `frontend/lib/features/dashboard/screens/home_screen.dart:31`
- `_temperatureText: String` — `frontend/lib/features/dashboard/screens/home_screen.dart:32`
- `_quickAccessLoading: bool` — `frontend/lib/features/dashboard/screens/home_screen.dart:33`
- `_recentServices: List<ServiceShortcut>` — `frontend/lib/features/dashboard/screens/home_screen.dart:34`
- `snapshot: final` — `frontend/lib/features/dashboard/screens/home_screen.dart:54`
- `_recentServices: unknown` — `frontend/lib/features/dashboard/screens/home_screen.dart:57`
- `isLocationOn: final` — `frontend/lib/features/dashboard/screens/home_screen.dart:87`
- `_locationText: unknown` — `frontend/lib/features/dashboard/screens/home_screen.dart:122`
- `_temperatureText: unknown` — `frontend/lib/features/dashboard/screens/home_screen.dart:123`
- `return: unknown` — `frontend/lib/features/dashboard/screens/home_screen.dart:125`
- `position: final` — `frontend/lib/features/dashboard/screens/home_screen.dart:127`
- `weatherData: final` — `frontend/lib/features/dashboard/screens/home_screen.dart:129`
- `_locationText: unknown` — `frontend/lib/features/dashboard/screens/home_screen.dart:135`
- `temperature: final` — `frontend/lib/features/dashboard/screens/home_screen.dart:136`
- `_temperatureText: unknown` — `frontend/lib/features/dashboard/screens/home_screen.dart:137`
- `_locationText: unknown` — `frontend/lib/features/dashboard/screens/home_screen.dart:143`
- `_temperatureText: unknown` — `frontend/lib/features/dashboard/screens/home_screen.dart:144`
- `return: unknown` — `frontend/lib/features/dashboard/screens/home_screen.dart:152`
- `_selectedIndex: unknown` — `frontend/lib/features/dashboard/screens/home_screen.dart:156`
- `theme: final` — `frontend/lib/features/dashboard/screens/home_screen.dart:162`
- `scheme: final` — `frontend/lib/features/dashboard/screens/home_screen.dart:163`
- `isDark: final` — `frontend/lib/features/dashboard/screens/home_screen.dart:164`
- `secondaryText: final` — `frontend/lib/features/dashboard/screens/home_screen.dart:165`
- `allServiceItems: final` — `frontend/lib/features/dashboard/screens/home_screen.dart:166`
Methods:
- `initState()` — `frontend/lib/features/dashboard/screens/home_screen.dart:35`
- `dispose()` — `frontend/lib/features/dashboard/screens/home_screen.dart:45`
- `_loadPersonalization()` — `frontend/lib/features/dashboard/screens/home_screen.dart:51`
- `_openShortcut(ServiceShortcut shortcut)` — `frontend/lib/features/dashboard/screens/home_screen.dart:65`
- `_openQuickAccess()` — `frontend/lib/features/dashboard/screens/home_screen.dart:76`
- `_loadWeather()` — `frontend/lib/features/dashboard/screens/home_screen.dart:84`
- `_onNavTap(int index)` — `frontend/lib/features/dashboard/screens/home_screen.dart:148`
- `setState(()` — `frontend/lib/features/dashboard/screens/home_screen.dart:155`
- `build(BuildContext context)` — `frontend/lib/features/dashboard/screens/home_screen.dart:159`

## _HomeServiceItem — `frontend/lib/features/dashboard/screens/home_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: none.
Attributes:
- `icon: IconData` — `frontend/lib/features/dashboard/screens/home_screen.dart:509`
- `label: String` — `frontend/lib/features/dashboard/screens/home_screen.dart:510`
- `onTap: VoidCallback` — `frontend/lib/features/dashboard/screens/home_screen.dart:511`
Methods:
- No application-defined methods extracted.

## _NewsCarousel — `frontend/lib/features/dashboard/screens/home_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _NewsCarouselState — `frontend/lib/features/dashboard/screens/home_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: State.
Attributes:
- `_news: NearbyNews` — `frontend/lib/features/dashboard/screens/home_screen.dart:528`
- `_pageController: PageController` — `frontend/lib/features/dashboard/screens/home_screen.dart:529`
- `_items: List<PakistanNewsItem>` — `frontend/lib/features/dashboard/screens/home_screen.dart:530`
- `_timer: Timer?` — `frontend/lib/features/dashboard/screens/home_screen.dart:531`
- `_current: int` — `frontend/lib/features/dashboard/screens/home_screen.dart:532`
- `_timer: unknown` — `frontend/lib/features/dashboard/screens/home_screen.dart:539`
- `return: unknown` — `frontend/lib/features/dashboard/screens/home_screen.dart:545`
- `articles: final` — `frontend/lib/features/dashboard/screens/home_screen.dart:556`
- `items: final` — `frontend/lib/features/dashboard/screens/home_screen.dart:557`
- `resetPage: final` — `frontend/lib/features/dashboard/screens/home_screen.dart:560`
- `_items: unknown` — `frontend/lib/features/dashboard/screens/home_screen.dart:564`
- `colors: final` — `frontend/lib/features/dashboard/screens/home_screen.dart:586`
Methods:
- `initState()` — `frontend/lib/features/dashboard/screens/home_screen.dart:533`
- `_updateItems()` — `frontend/lib/features/dashboard/screens/home_screen.dart:554`
- `setState(()` — `frontend/lib/features/dashboard/screens/home_screen.dart:563`
- `dispose()` — `frontend/lib/features/dashboard/screens/home_screen.dart:575`
- `build(BuildContext context)` — `frontend/lib/features/dashboard/screens/home_screen.dart:583`

## _QuickAccessSection — `frontend/lib/features/dashboard/screens/home_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: StatelessWidget.
Attributes:
- `loading: bool` — `frontend/lib/features/dashboard/screens/home_screen.dart:659`
- `items: List<ServiceShortcut>` — `frontend/lib/features/dashboard/screens/home_screen.dart:660`
- `item: final` — `frontend/lib/features/dashboard/screens/home_screen.dart:710`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/dashboard/screens/home_screen.dart:668`

## _IconServiceGrid — `frontend/lib/features/dashboard/screens/home_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: StatelessWidget.
Attributes:
- `items: List<_HomeServiceItem>` — `frontend/lib/features/dashboard/screens/home_screen.dart:771`
- `item: final` — `frontend/lib/features/dashboard/screens/home_screen.dart:788`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/dashboard/screens/home_screen.dart:774`

## _IconServiceCard — `frontend/lib/features/dashboard/screens/home_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: StatelessWidget.
Attributes:
- `icon: IconData` — `frontend/lib/features/dashboard/screens/home_screen.dart:801`
- `label: String` — `frontend/lib/features/dashboard/screens/home_screen.dart:802`
- `onTap: VoidCallback` — `frontend/lib/features/dashboard/screens/home_screen.dart:803`
- `theme: final` — `frontend/lib/features/dashboard/screens/home_screen.dart:813`
- `isDark: final` — `frontend/lib/features/dashboard/screens/home_screen.dart:814`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/dashboard/screens/home_screen.dart:810`

## NewsListScreen — `frontend/lib/features/dashboard/screens/news_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: StatelessWidget.
Attributes:
- `news: NearbyNews` — `frontend/lib/features/dashboard/screens/news_screen.dart:30`
- `selected: final` — `frontend/lib/features/dashboard/screens/news_screen.dart:34`
- `apply: final` — `frontend/lib/features/dashboard/screens/news_screen.dart:35`
Methods:
- `_editFilters(BuildContext context)` — `frontend/lib/features/dashboard/screens/news_screen.dart:32`
- `build(BuildContext context)` — `frontend/lib/features/dashboard/screens/news_screen.dart:123`

## _NewsCategoryMarker — `frontend/lib/features/dashboard/screens/news_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: StatelessWidget.
Attributes:
- `item: PakistanNewsItem` — `frontend/lib/features/dashboard/screens/news_screen.dart:211`
- `large: bool` — `frontend/lib/features/dashboard/screens/news_screen.dart:213`
- `colors: final` — `frontend/lib/features/dashboard/screens/news_screen.dart:217`
- `icon: final` — `frontend/lib/features/dashboard/screens/news_screen.dart:218`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/dashboard/screens/news_screen.dart:214`

## NewsDetailScreen — `frontend/lib/features/dashboard/screens/news_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: StatefulWidget.
Attributes:
- `item: PakistanNewsItem` — `frontend/lib/features/dashboard/screens/news_screen.dart:251`
Methods:
- No application-defined methods extracted.

## _NewsDetailScreenState — `frontend/lib/features/dashboard/screens/news_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: State.
Attributes:
- `item: PakistanNewsItem get` — `frontend/lib/features/dashboard/screens/news_screen.dart:259`
- `_publisherPreview: final` — `frontend/lib/features/dashboard/screens/news_screen.dart:260`
- `headlineOnly: bool` — `frontend/lib/features/dashboard/screens/news_screen.dart:265`
- `source: final` — `frontend/lib/features/dashboard/screens/news_screen.dart:284`
- `location: final` — `frontend/lib/features/dashboard/screens/news_screen.dart:285`
- `latest: final` — `frontend/lib/features/dashboard/screens/news_screen.dart:331`
- `summary: final` — `frontend/lib/features/dashboard/screens/news_screen.dart:332`
- `opened: final` — `frontend/lib/features/dashboard/screens/news_screen.dart:344`
Methods:
- `_preview(
    BuildContext context,
    String summary, {
    bool headlineOnly = false,
  })` — `frontend/lib/features/dashboard/screens/news_screen.dart:261`
- `build(BuildContext context)` — `frontend/lib/features/dashboard/screens/news_screen.dart:290`

## NewsListCard — `frontend/lib/features/dashboard/screens/news_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: StatelessWidget.
Attributes:
- `item: PakistanNewsItem` — `frontend/lib/features/dashboard/screens/news_screen.dart:367`
- `_carousel: bool` — `frontend/lib/features/dashboard/screens/news_screen.dart:368`
- `theme: final` — `frontend/lib/features/dashboard/screens/news_screen.dart:376`
- `colors: final` — `frontend/lib/features/dashboard/screens/news_screen.dart:377`
- `radius: final` — `frontend/lib/features/dashboard/screens/news_screen.dart:378`
- `tint: final` — `frontend/lib/features/dashboard/screens/news_screen.dart:379`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/dashboard/screens/news_screen.dart:373`

## QuickAccessScreen — `frontend/lib/features/dashboard/screens/quick_access_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _QuickAccessScreenState — `frontend/lib/features/dashboard/screens/quick_access_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: State.
Attributes:
- `_loading: bool` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:17`
- `_error: String?` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:18`
- `_recent: List<ServiceShortcut>` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:19`
- `_catalog: List<ServiceShortcut>` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:20`
- `_builtInServices: final` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:21`
- `_loading: unknown` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:168`
- `_error: unknown` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:169`
- `snapshot: final` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:172`
- `government: List<ServiceShortcut>` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:173`
- `services: final` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:175`
- `categories: final` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:176`
- `government: unknown` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:183`
- `_recent: unknown` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:201`
- `_catalog: unknown` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:202`
Methods:
- `initState()` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:159`
- `_load()` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:165`
- `setState(()` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:167`
- `_remove(ServiceShortcut item)` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:214`
- `_save(ServiceShortcut item)` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:219`
- `_openAddServices()` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:238`
- `build(BuildContext context)` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:251`

## _ShortcutList — `frontend/lib/features/dashboard/screens/quick_access_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: StatelessWidget.
Attributes:
- `items: List<ServiceShortcut>` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:287`
- `emptyIcon: IconData` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:288`
- `emptyTitle: String` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:289`
- `emptyMessage: String` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:290`
- `onOpen: ValueChanged<ServiceShortcut>` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:291`
- `item: final` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:319`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:304`

## _AddServicesScreen — `frontend/lib/features/dashboard/screens/quick_access_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: StatefulWidget.
Attributes:
- `catalog: List<ServiceShortcut>` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:375`
- `addedKeys: Set<String>` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:376`
Methods:
- No application-defined methods extracted.

## _AddServicesScreenState — `frontend/lib/features/dashboard/screens/quick_access_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: State.
Attributes:
- `_addedKeys: Set<String>` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:384`
- `_addingKey: String?` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:385`
Methods:
- `_add(ServiceShortcut item)` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:386`
- `setState(()` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:388`
- `build(BuildContext context)` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:404`

## _CatalogList — `frontend/lib/features/dashboard/screens/quick_access_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: StatelessWidget.
Attributes:
- `items: List<ServiceShortcut>` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:418`
- `addedKeys: Set<String>` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:419`
- `addingKey: String?` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:420`
- `item: final` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:444`
- `added: final` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:445`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:429`

## _EmptyState — `frontend/lib/features/dashboard/screens/quick_access_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: StatelessWidget.
Attributes:
- `icon: IconData` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:476`
- `title: String` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:477`
- `message: String` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:478`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:484`

## _ErrorState — `frontend/lib/features/dashboard/screens/quick_access_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: StatelessWidget.
Attributes:
- `message: String` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:507`
- `onRetry: VoidCallback` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:508`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/dashboard/screens/quick_access_screen.dart:510`

## SavedServicesScreen — `frontend/lib/features/dashboard/screens/saved_services_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _SavedServicesScreenState — `frontend/lib/features/dashboard/screens/saved_services_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: State.
Attributes:
- `_loading: bool` — `frontend/lib/features/dashboard/screens/saved_services_screen.dart:15`
- `_error: String?` — `frontend/lib/features/dashboard/screens/saved_services_screen.dart:16`
- `_services: List<ServiceShortcut>` — `frontend/lib/features/dashboard/screens/saved_services_screen.dart:17`
- `_loading: unknown` — `frontend/lib/features/dashboard/screens/saved_services_screen.dart:27`
- `_error: unknown` — `frontend/lib/features/dashboard/screens/saved_services_screen.dart:28`
- `data: final` — `frontend/lib/features/dashboard/screens/saved_services_screen.dart:31`
- `item: final` — `frontend/lib/features/dashboard/screens/saved_services_screen.dart:114`
Methods:
- `initState()` — `frontend/lib/features/dashboard/screens/saved_services_screen.dart:18`
- `_load()` — `frontend/lib/features/dashboard/screens/saved_services_screen.dart:24`
- `setState(()` — `frontend/lib/features/dashboard/screens/saved_services_screen.dart:26`
- `_remove(ServiceShortcut item)` — `frontend/lib/features/dashboard/screens/saved_services_screen.dart:43`
- `build(BuildContext context)` — `frontend/lib/features/dashboard/screens/saved_services_screen.dart:54`

## ServiceRequestScreen — `frontend/lib/features/dashboard/screens/service_request_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _ServiceRequestScreenState — `frontend/lib/features/dashboard/screens/service_request_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: State.
Attributes:
- `_formKey: final` — `frontend/lib/features/dashboard/screens/service_request_screen.dart:13`
- `_title: final` — `frontend/lib/features/dashboard/screens/service_request_screen.dart:14`
- `_description: final` — `frontend/lib/features/dashboard/screens/service_request_screen.dart:15`
- `_location: final` — `frontend/lib/features/dashboard/screens/service_request_screen.dart:16`
- `_notes: final` — `frontend/lib/features/dashboard/screens/service_request_screen.dart:17`
- `_category: String` — `frontend/lib/features/dashboard/screens/service_request_screen.dart:18`
- `_audience: String` — `frontend/lib/features/dashboard/screens/service_request_screen.dart:19`
- `_priority: String` — `frontend/lib/features/dashboard/screens/service_request_screen.dart:20`
- `_mayContact: bool` — `frontend/lib/features/dashboard/screens/service_request_screen.dart:21`
- `_submitting: bool` — `frontend/lib/features/dashboard/screens/service_request_screen.dart:22`
- `_features: Set<String>` — `frontend/lib/features/dashboard/screens/service_request_screen.dart:23`
- `scheme: final` — `frontend/lib/features/dashboard/screens/service_request_screen.dart:111`
Methods:
- `dispose()` — `frontend/lib/features/dashboard/screens/service_request_screen.dart:34`
- `_submit()` — `frontend/lib/features/dashboard/screens/service_request_screen.dart:57`
- `setState(()` — `frontend/lib/features/dashboard/screens/service_request_screen.dart:60`
- `build(BuildContext context)` — `frontend/lib/features/dashboard/screens/service_request_screen.dart:108`

## _FormSectionTitle — `frontend/lib/features/dashboard/screens/service_request_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: StatelessWidget.
Attributes:
- `title: String` — `frontend/lib/features/dashboard/screens/service_request_screen.dart:358`
- `subtitle: String` — `frontend/lib/features/dashboard/screens/service_request_screen.dart:359`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/dashboard/screens/service_request_screen.dart:361`

## PakistanNewsItem — `frontend/lib/features/dashboard/services/nearby_news.dart`
Type: Flutter/Dart class; module: dashboard; parent: none.
Attributes:
- `category: NewsCategory` — `frontend/lib/features/dashboard/services/nearby_news.dart:37`
- `source: String headline, summary, time, articleUrl, place,` — `frontend/lib/features/dashboard/services/nearby_news.dart:39`
- `distanceKm: double?` — `frontend/lib/features/dashboard/services/nearby_news.dart:40`
- `cardLabel: String?` — `frontend/lib/features/dashboard/services/nearby_news.dart:41`
- `markerCategory: NewsCategory?` — `frontend/lib/features/dashboard/services/nearby_news.dart:42`
- `label: String get` — `frontend/lib/features/dashboard/services/nearby_news.dart:43`
- `distance: final` — `frontend/lib/features/dashboard/services/nearby_news.dart:45`
- `locality: final` — `frontend/lib/features/dashboard/services/nearby_news.dart:46`
- `timestamp: final` — `frontend/lib/features/dashboard/services/nearby_news.dart:53`
- `age: final` — `frontend/lib/features/dashboard/services/nearby_news.dart:54`
- `relative: final` — `frontend/lib/features/dashboard/services/nearby_news.dart:55`
- `null: unknown` — `frontend/lib/features/dashboard/services/nearby_news.dart:56`
- `_: unknown` — `frontend/lib/features/dashboard/services/nearby_news.dart:59`
- `label: String` — `frontend/lib/features/dashboard/services/nearby_news.dart:117`
Methods:
- No application-defined methods extracted.

## NearbyNews — `frontend/lib/features/dashboard/services/nearby_news.dart`
Type: Flutter/Dart class; module: dashboard; parent: ChangeNotifier.
Attributes:
- `response: final` — `frontend/lib/features/dashboard/services/nearby_news.dart:123`
- `json: final` — `frontend/lib/features/dashboard/services/nearby_news.dart:131`
- `area: NewsArea` — `frontend/lib/features/dashboard/services/nearby_news.dart:142`
- `categories: Set<NewsCategory>` — `frontend/lib/features/dashboard/services/nearby_news.dart:143`
- `ready: bool` — `frontend/lib/features/dashboard/services/nearby_news.dart:144`
- `failure: String?` — `frontend/lib/features/dashboard/services/nearby_news.dart:145`
- `articles: List<PakistanNewsItem>` — `frontend/lib/features/dashboard/services/nearby_news.dart:146`
- `_requestId: int` — `frontend/lib/features/dashboard/services/nearby_news.dart:147`
- `_disposed: bool` — `frontend/lib/features/dashboard/services/nearby_news.dart:148`
- `_pendingSave: Future<void>` — `frontend/lib/features/dashboard/services/nearby_news.dart:149`
- `visibleArticles: List<PakistanNewsItem> get` — `frontend/lib/features/dashboard/services/nearby_news.dart:150`
- `updates: List<PakistanNewsItem> get` — `frontend/lib/features/dashboard/services/nearby_news.dart:153`
- `raw: final` — `frontend/lib/features/dashboard/services/nearby_news.dart:158`
- `saved: final` — `frontend/lib/features/dashboard/services/nearby_news.dart:160`
- `area: unknown` — `frontend/lib/features/dashboard/services/nearby_news.dart:161`
- `selected: final` — `frontend/lib/features/dashboard/services/nearby_news.dart:165`
- `categories: unknown` — `frontend/lib/features/dashboard/services/nearby_news.dart:167`
- `ready: unknown` — `frontend/lib/features/dashboard/services/nearby_news.dart:176`
- `categories: unknown` — `frontend/lib/features/dashboard/services/nearby_news.dart:181`
- `area: unknown` — `frontend/lib/features/dashboard/services/nearby_news.dart:187`
- `value: final` — `frontend/lib/features/dashboard/services/nearby_news.dart:192`
- `write: final` — `frontend/lib/features/dashboard/services/nearby_news.dart:196`
- `_pendingSave: unknown` — `frontend/lib/features/dashboard/services/nearby_news.dart:199`
- `request: final` — `frontend/lib/features/dashboard/services/nearby_news.dart:205`
- `loading: unknown` — `frontend/lib/features/dashboard/services/nearby_news.dart:206`
- `failure: unknown` — `frontend/lib/features/dashboard/services/nearby_news.dart:207`
- `response: final` — `frontend/lib/features/dashboard/services/nearby_news.dart:211`
- `failure: unknown` — `frontend/lib/features/dashboard/services/nearby_news.dart:220`
- `503: unknown` — `frontend/lib/features/dashboard/services/nearby_news.dart:222`
- `_: unknown` — `frontend/lib/features/dashboard/services/nearby_news.dart:223`
- `return: unknown` — `frontend/lib/features/dashboard/services/nearby_news.dart:225`
- `json: final` — `frontend/lib/features/dashboard/services/nearby_news.dart:227`
- `results: final` — `frontend/lib/features/dashboard/services/nearby_news.dart:228`
- `articles: unknown` — `frontend/lib/features/dashboard/services/nearby_news.dart:229`
- `failure: unknown` — `frontend/lib/features/dashboard/services/nearby_news.dart:231`
- `failure: unknown` — `frontend/lib/features/dashboard/services/nearby_news.dart:235`
- `loading: unknown` — `frontend/lib/features/dashboard/services/nearby_news.dart:240`
- `_disposed: unknown` — `frontend/lib/features/dashboard/services/nearby_news.dart:248`
Methods:
- `loadPreview(String articleUrl)` — `frontend/lib/features/dashboard/services/nearby_news.dart:121`
- `initialize()` — `frontend/lib/features/dashboard/services/nearby_news.dart:155`
- `saveFilters(Set<NewsCategory> selected)` — `frontend/lib/features/dashboard/services/nearby_news.dart:179`
- `selectArea(NewsArea selected)` — `frontend/lib/features/dashboard/services/nearby_news.dart:185`
- `_save()` — `frontend/lib/features/dashboard/services/nearby_news.dart:190`
- `refresh({bool clear = false})` — `frontend/lib/features/dashboard/services/nearby_news.dart:202`
- `dispose()` — `frontend/lib/features/dashboard/services/nearby_news.dart:245`

## PersonalizationService — `frontend/lib/features/dashboard/services/personalization_service.dart`
Type: Flutter/Dart class; module: dashboard; parent: none.
Attributes:
- `instance: final` — `frontend/lib/features/dashboard/services/personalization_service.dart:10`
- `token: final` — `frontend/lib/features/dashboard/services/personalization_service.dart:15`
- `headers: final` — `frontend/lib/features/dashboard/services/personalization_service.dart:30`
- `uri: final` — `frontend/lib/features/dashboard/services/personalization_service.dart:31`
- `response: unknown` — `frontend/lib/features/dashboard/services/personalization_service.dart:34`
- `response: unknown` — `frontend/lib/features/dashboard/services/personalization_service.dart:36`
- `response: unknown` — `frontend/lib/features/dashboard/services/personalization_service.dart:38`
- `decoded: final` — `frontend/lib/features/dashboard/services/personalization_service.dart:40`
- `json: final` — `frontend/lib/features/dashboard/services/personalization_service.dart:48`
Methods:
- `load()` — `frontend/lib/features/dashboard/services/personalization_service.dart:46`
- `addToQuickAccess(ServiceShortcut shortcut)` — `frontend/lib/features/dashboard/services/personalization_service.dart:53`
- `removeFromQuickAccess(String key)` — `frontend/lib/features/dashboard/services/personalization_service.dart:61`
- `save(ServiceShortcut shortcut)` — `frontend/lib/features/dashboard/services/personalization_service.dart:68`
- `removeSaved(String key)` — `frontend/lib/features/dashboard/services/personalization_service.dart:76`
- `submitServiceRequest(Map<String, dynamic> request)` — `frontend/lib/features/dashboard/services/personalization_service.dart:83`

## ServiceActivityTracker — `frontend/lib/features/dashboard/services/service_activity_tracker.dart`
Type: Flutter/Dart class; module: dashboard; parent: none.
Attributes:
- `iconKey: String` — `frontend/lib/features/dashboard/services/service_activity_tracker.dart:25`
- `shortcut: final` — `frontend/lib/features/dashboard/services/service_activity_tracker.dart:27`
Methods:
- `record(ServiceShortcut shortcut)` — `frontend/lib/features/dashboard/services/service_activity_tracker.dart:9`

## ServiceShortcutNavigation — `frontend/lib/features/dashboard/services/service_shortcut_navigation.dart`
Type: Flutter/Dart class; module: dashboard; parent: none.
Attributes:
- `return: unknown` — `frontend/lib/features/dashboard/services/service_shortcut_navigation.dart:18`
- `return: unknown` — `frontend/lib/features/dashboard/services/service_shortcut_navigation.dart:30`
- `return: unknown` — `frontend/lib/features/dashboard/services/service_shortcut_navigation.dart:39`
- `service: final` — `frontend/lib/features/dashboard/services/service_shortcut_navigation.dart:42`
- `return: unknown` — `frontend/lib/features/dashboard/services/service_shortcut_navigation.dart:52`
- `return: unknown` — `frontend/lib/features/dashboard/services/service_shortcut_navigation.dart:61`
- `return: unknown` — `frontend/lib/features/dashboard/services/service_shortcut_navigation.dart:68`
- `return: unknown` — `frontend/lib/features/dashboard/services/service_shortcut_navigation.dart:75`
Methods:
- `open(
    BuildContext context,
    ServiceShortcut shortcut,
  )` — `frontend/lib/features/dashboard/services/service_shortcut_navigation.dart:12`

## WeatherService — `frontend/lib/features/dashboard/services/weather_service.dart`
Type: Flutter/Dart class; module: dashboard; parent: none.
Attributes:
- `apiKey: String` — `frontend/lib/features/dashboard/services/weather_service.dart:6`
- `serviceEnabled: bool` — `frontend/lib/features/dashboard/services/weather_service.dart:10`
- `permission: LocationPermission` — `frontend/lib/features/dashboard/services/weather_service.dart:14`
- `permission: unknown` — `frontend/lib/features/dashboard/services/weather_service.dart:17`
- `url: final` — `frontend/lib/features/dashboard/services/weather_service.dart:28`
- `response: final` — `frontend/lib/features/dashboard/services/weather_service.dart:31`
Methods:
- `getCurrentLocation()` — `frontend/lib/features/dashboard/services/weather_service.dart:9`

## ModuleCard — `frontend/lib/features/dashboard/widgets/module_card.dart`
Type: Flutter/Dart class; module: dashboard; parent: StatelessWidget.
Attributes:
- `icon: IconData` — `frontend/lib/features/dashboard/widgets/module_card.dart:5`
- `label: String` — `frontend/lib/features/dashboard/widgets/module_card.dart:6`
- `onTap: VoidCallback` — `frontend/lib/features/dashboard/widgets/module_card.dart:7`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/dashboard/widgets/module_card.dart:15`

## PlaceholderScreen — `frontend/lib/features/dashboard/widgets/placeholder_screen.dart`
Type: Flutter/Dart class; module: dashboard; parent: StatelessWidget.
Attributes:
- `title: String` — `frontend/lib/features/dashboard/widgets/placeholder_screen.dart:5`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/dashboard/widgets/placeholder_screen.dart:8`

## EIdentityProfile — `frontend/lib/features/e_identity/models/e_identity_profile.dart`
Type: Flutter/Dart class; module: e_identity; parent: none.
Attributes:
- `personalInfo: Map<String, dynamic>` — `frontend/lib/features/e_identity/models/e_identity_profile.dart:2`
- `nationalIdentity: Map<String, dynamic>` — `frontend/lib/features/e_identity/models/e_identity_profile.dart:3`
- `contactInfo: Map<String, dynamic>` — `frontend/lib/features/e_identity/models/e_identity_profile.dart:4`
- `raw: final` — `frontend/lib/features/e_identity/models/e_identity_profile.dart:34`
Methods:
- `value(Map<String, dynamic> section, String key)` — `frontend/lib/features/e_identity/models/e_identity_profile.dart:32`

## IdentityDocumentItem — `frontend/lib/features/e_identity/models/identity_document.dart`
Type: Flutter/Dart class; module: e_identity; parent: none.
Attributes:
- `id: String` — `frontend/lib/features/e_identity/models/identity_document.dart:2`
- `type: String` — `frontend/lib/features/e_identity/models/identity_document.dart:3`
- `displayName: String` — `frontend/lib/features/e_identity/models/identity_document.dart:4`
- `extractedData: Map<String, dynamic>` — `frontend/lib/features/e_identity/models/identity_document.dart:5`
- `fileCount: int` — `frontend/lib/features/e_identity/models/identity_document.dart:6`
- `retentionExpiresAt: DateTime?` — `frontend/lib/features/e_identity/models/identity_document.dart:7`
- `inUseUntil: DateTime?` — `frontend/lib/features/e_identity/models/identity_document.dart:8`
- `isPermanent: bool get` — `frontend/lib/features/e_identity/models/identity_document.dart:19`
- `isExpired: bool get` — `frontend/lib/features/e_identity/models/identity_document.dart:21`
- `value: final` — `frontend/lib/features/e_identity/models/identity_document.dart:34`
Methods:
- `maskedValue(String key)` — `frontend/lib/features/e_identity/models/identity_document.dart:32`

## DocumentConsentItem — `frontend/lib/features/e_identity/models/identity_document.dart`
Type: Flutter/Dart class; module: e_identity; parent: none.
Attributes:
- `id: String` — `frontend/lib/features/e_identity/models/identity_document.dart:45`
- `expiresAt: DateTime?` — `frontend/lib/features/e_identity/models/identity_document.dart:46`
Methods:
- No application-defined methods extracted.

## IdentityNotificationItem — `frontend/lib/features/e_identity/models/identity_document.dart`
Type: Flutter/Dart class; module: e_identity; parent: none.
Attributes:
- `id: String` — `frontend/lib/features/e_identity/models/identity_document.dart:51`
- `type: String` — `frontend/lib/features/e_identity/models/identity_document.dart:52`
- `title: String` — `frontend/lib/features/e_identity/models/identity_document.dart:53`
- `message: String` — `frontend/lib/features/e_identity/models/identity_document.dart:54`
- `documentId: String?` — `frontend/lib/features/e_identity/models/identity_document.dart:55`
- `readAt: DateTime?` — `frontend/lib/features/e_identity/models/identity_document.dart:56`
- `createdAt: DateTime?` — `frontend/lib/features/e_identity/models/identity_document.dart:57`
- `isUnread: bool get` — `frontend/lib/features/e_identity/models/identity_document.dart:68`
Methods:
- No application-defined methods extracted.

## DocumentVaultScreen — `frontend/lib/features/e_identity/screens/document_vault_screen.dart`
Type: Flutter/Dart class; module: e_identity; parent: StatefulWidget.
Attributes:
- `requiredType: String?` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:10`
- `requiredLabel: String?` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:11`
Methods:
- No application-defined methods extracted.

## _DocumentVaultScreenState — `frontend/lib/features/e_identity/screens/document_vault_screen.dart`
Type: Flutter/Dart class; module: e_identity; parent: State.
Attributes:
- `_service: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:19`
- `_documents: List<IdentityDocumentItem>` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:20`
- `_notifications: List<IdentityNotificationItem>` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:21`
- `_loading: bool` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:22`
- `_error: String?` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:23`
- `_loading: unknown` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:33`
- `_error: unknown` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:34`
- `results: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:37`
- `_documents: unknown` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:43`
- `_notifications: unknown` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:44`
- `saved: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:55`
- `confirmed: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:75`
- `expires: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:207`
- `days: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:209`
Methods:
- `initState()` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:24`
- `_load()` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:30`
- `setState(()` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:32`
- `_add([String? type, String? label])` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:53`
- `_delete(IdentityDocumentItem document)` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:73`
- `build(BuildContext context)` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:102`
- `_retentionText(IdentityDocumentItem document)` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:204`
- `_snack(String message)` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:214`

## _NotificationCard — `frontend/lib/features/e_identity/screens/document_vault_screen.dart`
Type: Flutter/Dart class; module: e_identity; parent: StatelessWidget.
Attributes:
- `notification: IdentityNotificationItem` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:221`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:230`

## AddVaultDocumentScreen — `frontend/lib/features/e_identity/screens/document_vault_screen.dart`
Type: Flutter/Dart class; module: e_identity; parent: StatefulWidget.
Attributes:
- `initialType: String?` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:276`
- `initialLabel: String?` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:277`
Methods:
- No application-defined methods extracted.

## _AddVaultDocumentScreenState — `frontend/lib/features/e_identity/screens/document_vault_screen.dart`
Type: Flutter/Dart class; module: e_identity; parent: State.
Attributes:
- `_service: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:289`
- `_formKey: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:290`
- `_picker: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:291`
- `_displayName: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:292`
- `_fields: Map<String, TextEditingController>` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:293`
- `_paths: List<String>` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:294`
- `_type: String` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:295`
- `_saving: bool` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:296`
- `_reading: bool` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:297`
- `_type: unknown` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:317`
- `file: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:342`
- `source: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:355`
- `file: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:377`
- `return: unknown` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:387`
- `result: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:389`
- `paths: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:394`
- `recognizer: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:403`
- `recognized: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:405`
- `text: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:408`
- `lines: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:409`
- `cnic: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:414`
- `dates: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:420`
- `fullName: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:433`
- `fatherName: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:437`
- `match: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:459`
- `inline: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:461`
- `candidate: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:468`
- `candidate: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:476`
- `return: unknown` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:494`
- `extracted: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:498`
- `document: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:503`
- `cnic: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:519`
- `fieldKeys: final` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:520`
- `_type: unknown` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:563`
Methods:
- `initState()` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:313`
- `dispose()` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:331`
- `_camera()` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:340`
- `_files()` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:353`
- `setState(()` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:398`
- `_readImage(String path)` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:400`
- `setState(()` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:402`
- `_save()` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:489`
- `setState(()` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:496`
- `build(BuildContext context)` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:516`
- `_snack(String message)` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:666`

## _EmptyVault — `frontend/lib/features/e_identity/screens/document_vault_screen.dart`
Type: Flutter/Dart class; module: e_identity; parent: StatelessWidget.
Attributes:
- `onAdd: VoidCallback` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:673`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/e_identity/screens/document_vault_screen.dart:675`

## EIdentityScreen — `frontend/lib/features/e_identity/screens/e_identity_screen.dart`
Type: Flutter/Dart class; module: e_identity; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _EIdentityScreenState — `frontend/lib/features/e_identity/screens/e_identity_screen.dart`
Type: Flutter/Dart class; module: e_identity; parent: State.
Attributes:
- `_service: final` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:18`
- `_profile: EIdentityProfile?` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:19`
- `_loading: bool` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:20`
- `_error: String?` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:21`
- `_loading: unknown` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:31`
- `_error: unknown` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:32`
- `profile: final` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:35`
- `saved: final` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:45`
Methods:
- `initState()` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:22`
- `_load()` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:28`
- `setState(()` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:30`
- `_openForm()` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:43`
- `_openVault()` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:51`
- `MaterialPageRoute(builder: (_)` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:54`
- `build(BuildContext context)` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:56`

## EIdentityFormScreen — `frontend/lib/features/e_identity/screens/e_identity_screen.dart`
Type: Flutter/Dart class; module: e_identity; parent: StatefulWidget.
Attributes:
- `initial: EIdentityProfile?` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:157`
Methods:
- No application-defined methods extracted.

## _EIdentityFormScreenState — `frontend/lib/features/e_identity/screens/e_identity_screen.dart`
Type: Flutter/Dart class; module: e_identity; parent: State.
Attributes:
- `_key: final` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:165`
- `_service: final` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:166`
- `_fields: Map<String, TextEditingController>` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:167`
- `_saving: bool` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:168`
- `profile: final` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:196`
- `section: final` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:198`
- `profile: final` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:228`
Methods:
- `initState()` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:192`
- `dispose()` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:212`
- `_save()` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:224`
- `setState(()` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:227`
- `build(BuildContext context)` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:248`

## _IdentityHeader — `frontend/lib/features/e_identity/screens/e_identity_screen.dart`
Type: Flutter/Dart class; module: e_identity; parent: StatelessWidget.
Attributes:
- `profile: EIdentityProfile` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:304`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:306`

## _SectionCard — `frontend/lib/features/e_identity/screens/e_identity_screen.dart`
Type: Flutter/Dart class; module: e_identity; parent: StatelessWidget.
Attributes:
- `title: String` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:348`
- `values: Map<String, String>` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:349`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:351`

## _MessageState — `frontend/lib/features/e_identity/screens/e_identity_screen.dart`
Type: Flutter/Dart class; module: e_identity; parent: StatelessWidget.
Attributes:
- `message: String` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:387`
- `onPressed: VoidCallback` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:388`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/e_identity/screens/e_identity_screen.dart:393`

## EIdentityService — `frontend/lib/features/e_identity/services/e_identity_service.dart`
Type: Flutter/Dart class; module: e_identity; parent: none.
Attributes:
- `_url: Uri get` — `frontend/lib/features/e_identity/services/e_identity_service.dart:12`
- `token: final` — `frontend/lib/features/e_identity/services/e_identity_service.dart:16`
- `response: final` — `frontend/lib/features/e_identity/services/e_identity_service.dart:27`
- `response: final` — `frontend/lib/features/e_identity/services/e_identity_service.dart:35`
- `response: final` — `frontend/lib/features/e_identity/services/e_identity_service.dart:46`
- `body: final` — `frontend/lib/features/e_identity/services/e_identity_service.dart:57`
- `_documentsUrl: Uri get` — `frontend/lib/features/e_identity/services/e_identity_service.dart:63`
- `response: final` — `frontend/lib/features/e_identity/services/e_identity_service.dart:68`
- `data: final` — `frontend/lib/features/e_identity/services/e_identity_service.dart:71`
- `request: final` — `frontend/lib/features/e_identity/services/e_identity_service.dart:84`
- `headers: final` — `frontend/lib/features/e_identity/services/e_identity_service.dart:85`
- `file: final` — `frontend/lib/features/e_identity/services/e_identity_service.dart:92`
- `streamed: final` — `frontend/lib/features/e_identity/services/e_identity_service.dart:107`
- `response: final` — `frontend/lib/features/e_identity/services/e_identity_service.dart:108`
- `extension: final` — `frontend/lib/features/e_identity/services/e_identity_service.dart:115`
- `_: unknown` — `frontend/lib/features/e_identity/services/e_identity_service.dart:120`
- `response: final` — `frontend/lib/features/e_identity/services/e_identity_service.dart:125`
- `response: final` — `frontend/lib/features/e_identity/services/e_identity_service.dart:133`
- `response: final` — `frontend/lib/features/e_identity/services/e_identity_service.dart:144`
- `data: final` — `frontend/lib/features/e_identity/services/e_identity_service.dart:153`
- `response: final` — `frontend/lib/features/e_identity/services/e_identity_service.dart:161`
- `data: final` — `frontend/lib/features/e_identity/services/e_identity_service.dart:167`
- `response: final` — `frontend/lib/features/e_identity/services/e_identity_service.dart:175`
- `decoded: final` — `frontend/lib/features/e_identity/services/e_identity_service.dart:183`
Methods:
- `getProfile()` — `frontend/lib/features/e_identity/services/e_identity_service.dart:25`
- `createProfile(EIdentityProfile profile)` — `frontend/lib/features/e_identity/services/e_identity_service.dart:33`
- `updateProfile(EIdentityProfile profile)` — `frontend/lib/features/e_identity/services/e_identity_service.dart:44`
- `uploadDocument({
    required String type,
    required String displayName,
    required List<String> filePaths,
    required Map<String, dynamic> extractedData,
  })` — `frontend/lib/features/e_identity/services/e_identity_service.dart:77`
- `extendDocument(String id)` — `frontend/lib/features/e_identity/services/e_identity_service.dart:123`
- `deleteDocument(String id)` — `frontend/lib/features/e_identity/services/e_identity_service.dart:131`
- `createDocumentConsent({
    required String serviceId,
    required List<String> documentIds,
  })` — `frontend/lib/features/e_identity/services/e_identity_service.dart:139`
- `markDocumentNotificationRead(String id)` — `frontend/lib/features/e_identity/services/e_identity_service.dart:173`

## BestUniversityResultsScreen — `frontend/lib/features/education/screens/best_university_results_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatelessWidget.
Attributes:
- `recommendations: List<Map<String, dynamic>>` — `frontend/lib/features/education/screens/best_university_results_screen.dart:4`
- `response: Map<String, dynamic>` — `frontend/lib/features/education/screens/best_university_results_screen.dart:5`
- `enteredBudget: double` — `frontend/lib/features/education/screens/best_university_results_screen.dart:6`
- `desiredProgram: String` — `frontend/lib/features/education/screens/best_university_results_screen.dart:7`
- `preferredCity: String` — `frontend/lib/features/education/screens/best_university_results_screen.dart:8`
- `value: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:24`
- `normalized: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:31`
- `parsed: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:35`
- `withinBudget: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:46`
- `fee: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:51`
- `enteredBudget: return fee >` — `frontend/lib/features/education/screens/best_university_results_screen.dart:60`
- `value: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:68`
- `buffer: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:70`
- `positionFromEnd: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:73`
- `withinBudget: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:85`
- `fundingRequired: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:88`
Methods:
- `_isAboveBudget(Map<String, dynamic> item)` — `frontend/lib/features/education/screens/best_university_results_screen.dart:44`
- `_formatAmount(num? amount)` — `frontend/lib/features/education/screens/best_university_results_screen.dart:63`
- `build(BuildContext context)` — `frontend/lib/features/education/screens/best_university_results_screen.dart:82`

## _ResultsSummaryCard — `frontend/lib/features/education/screens/best_university_results_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatelessWidget.
Attributes:
- `total: int` — `frontend/lib/features/education/screens/best_university_results_screen.dart:176`
- `withinBudget: int` — `frontend/lib/features/education/screens/best_university_results_screen.dart:177`
- `fundingRequired: int` — `frontend/lib/features/education/screens/best_university_results_screen.dart:178`
- `desiredProgram: String` — `frontend/lib/features/education/screens/best_university_results_screen.dart:179`
- `preferredCity: String` — `frontend/lib/features/education/screens/best_university_results_screen.dart:180`
- `enteredBudget: double` — `frontend/lib/features/education/screens/best_university_results_screen.dart:181`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/education/screens/best_university_results_screen.dart:193`

## _SummaryChip — `frontend/lib/features/education/screens/best_university_results_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatelessWidget.
Attributes:
- `icon: IconData` — `frontend/lib/features/education/screens/best_university_results_screen.dart:286`
- `text: String` — `frontend/lib/features/education/screens/best_university_results_screen.dart:287`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/education/screens/best_university_results_screen.dart:293`

## _SectionTitle — `frontend/lib/features/education/screens/best_university_results_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatelessWidget.
Attributes:
- `icon: IconData` — `frontend/lib/features/education/screens/best_university_results_screen.dart:333`
- `title: String` — `frontend/lib/features/education/screens/best_university_results_screen.dart:334`
- `subtitle: String` — `frontend/lib/features/education/screens/best_university_results_screen.dart:335`
- `color: Color` — `frontend/lib/features/education/screens/best_university_results_screen.dart:336`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/education/screens/best_university_results_screen.dart:344`

## _UniversityMatchCard — `frontend/lib/features/education/screens/best_university_results_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatelessWidget.
Attributes:
- `rank: int` — `frontend/lib/features/education/screens/best_university_results_screen.dart:390`
- `recommendation: Map<String, dynamic>` — `frontend/lib/features/education/screens/best_university_results_screen.dart:391`
- `enteredBudget: double` — `frontend/lib/features/education/screens/best_university_results_screen.dart:392`
- `fundingRequired: bool` — `frontend/lib/features/education/screens/best_university_results_screen.dart:393`
- `fallback: String` — `frontend/lib/features/education/screens/best_university_results_screen.dart:404`
- `continue: unknown` — `frontend/lib/features/education/screens/best_university_results_screen.dart:408`
- `text: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:410`
- `normalized: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:424`
- `parsed: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:428`
- `value: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:445`
- `buffer: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:447`
- `positionFromEnd: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:450`
- `customImage: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:461`
- `normalized: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:485`
- `universityName: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:521`
- `city: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:526`
- `address: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:533`
- `program: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:540`
- `level: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:545`
- `aggregate: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:553`
- `closingMerit: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:557`
- `semesterFee: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:561`
- `matchScore: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:566`
- `minimumMarks: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:570`
- `admissionStatus: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:574`
- `lastDate: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:578`
- `scholarships: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:582`
- `reasons: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:586`
- `levelColor: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:587`
Methods:
- `_text(
    List<dynamic> values, {
    String fallback = 'Not available',
  })` — `frontend/lib/features/education/screens/best_university_results_screen.dart:401`
- `_formatAmount(num? amount)` — `frontend/lib/features/education/screens/best_university_results_screen.dart:440`
- `_campusImage(String universityName)` — `frontend/lib/features/education/screens/best_university_results_screen.dart:459`
- `_showSelectionProof(BuildContext context)` — `frontend/lib/features/education/screens/best_university_results_screen.dart:502`
- `build(BuildContext context)` — `frontend/lib/features/education/screens/best_university_results_screen.dart:518`

## _Badge — `frontend/lib/features/education/screens/best_university_results_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatelessWidget.
Attributes:
- `label: String` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1025`
- `color: Color` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1026`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1032`

## _MetricBox — `frontend/lib/features/education/screens/best_university_results_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatelessWidget.
Attributes:
- `label: String` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1060`
- `value: String` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1061`
- `icon: IconData` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1062`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1069`

## _InformationPill — `frontend/lib/features/education/screens/best_university_results_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatelessWidget.
Attributes:
- `icon: IconData` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1116`
- `label: String` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1117`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1123`

## _ScholarshipSection — `frontend/lib/features/education/screens/best_university_results_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatelessWidget.
Attributes:
- `scholarships: List<dynamic>` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1162`
- `fundingRequired: bool` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1163`
- `detail: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1241`
Methods:
- `_scholarshipTitle(dynamic scholarship)` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1169`
- `_scholarshipDetail(dynamic scholarship)` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1179`
- `build(BuildContext context)` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1190`

## _SelectionProofSheet — `frontend/lib/features/education/screens/best_university_results_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatelessWidget.
Attributes:
- `recommendation: Map<String, dynamic>` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1294`
- `enteredBudget: double` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1295`
- `fundingRequired: bool` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1296`
- `fallback: String` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1316`
- `continue: unknown` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1320`
- `text: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1322`
- `normalized: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1339`
- `parsed: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1343`
- `normalized: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1359`
- `isNegative: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1375`
- `value: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1377`
- `buffer: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1378`
- `positionFromEnd: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1381`
- `text: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1408`
- `parsed: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1413`
- `proof: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1439`
- `programMatch: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1440`
- `eligibility: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1441`
- `matric: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1442`
- `intermediate: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1443`
- `entryTest: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1444`
- `resultAwaiting: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1445`
- `merit: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1446`
- `budget: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1447`
- `admission: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1448`
- `ranking: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1449`
- `scholarships: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1450`
- `universityName: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1451`
- `matchedProgram: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1457`
- `matchedField: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1461`
- `aggregate: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1465`
- `closingMerit: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1469`
- `meritDifference: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1474`
- `semesterFee: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1478`
- `semesterBudget: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1482`
- `budgetDifference: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1487`
- `withinBudget: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1491`
- `matchScore: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1494`
- `matchedScholarships: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1498`
- `availableScholarships: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1499`
- `scholarship: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1781`
Methods:
- `_text(
    List<dynamic> values, {
    String fallback = 'Not available',
  })` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1313`
- `_formatAmount(num? amount)` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1370`
- `_formatPercent(num? value)` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1390`
- `_formatStatus(bool? value)` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1398`
- `_formatDate(dynamic value)` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1406`
- `build(BuildContext context)` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1436`

## _ProofMetricCard — `frontend/lib/features/education/screens/best_university_results_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatelessWidget.
Attributes:
- `label: String` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1824`
- `value: String` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1825`
- `icon: IconData` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1826`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1833`

## _ProofSection — `frontend/lib/features/education/screens/best_university_results_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatelessWidget.
Attributes:
- `title: String` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1882`
- `icon: IconData` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1883`
- `children: List<Widget>` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1884`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1891`

## _ProofRow — `frontend/lib/features/education/screens/best_university_results_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatelessWidget.
Attributes:
- `label: String` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1944`
- `value: String` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1945`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1951`

## _EmptyResultsCard — `frontend/lib/features/education/screens/best_university_results_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatelessWidget.
Attributes:
- `response: Map<String, dynamic>` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1989`
- `matchingPrograms: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1995`
- `ineligiblePrograms: final` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1996`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/education/screens/best_university_results_screen.dart:1992`

## BestUniversityScreen — `frontend/lib/features/education/screens/best_university_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _BestUniversityScreenState — `frontend/lib/features/education/screens/best_university_screen.dart`
Type: Flutter/Dart class; module: education; parent: State.
Attributes:
- `_formKey: final` — `frontend/lib/features/education/screens/best_university_screen.dart:16`
- `_matricController: final` — `frontend/lib/features/education/screens/best_university_screen.dart:17`
- `_intermediateController: final` — `frontend/lib/features/education/screens/best_university_screen.dart:19`
- `_entryTestController: final` — `frontend/lib/features/education/screens/best_university_screen.dart:20`
- `_budgetController: final` — `frontend/lib/features/education/screens/best_university_screen.dart:21`
- `_manualProgramController: final` — `frontend/lib/features/education/screens/best_university_screen.dart:22`
- `_manualCityController: final` — `frontend/lib/features/education/screens/best_university_screen.dart:23`
- `_programOptions: List<String>` — `frontend/lib/features/education/screens/best_university_screen.dart:24`
- `_cityOptions: List<String>` — `frontend/lib/features/education/screens/best_university_screen.dart:37`
- `_selectedProgram: String?` — `frontend/lib/features/education/screens/best_university_screen.dart:46`
- `_selectedCity: String` — `frontend/lib/features/education/screens/best_university_screen.dart:48`
- `_resultAwaiting: bool` — `frontend/lib/features/education/screens/best_university_screen.dart:49`
- `_isLoading: bool` — `frontend/lib/features/education/screens/best_university_screen.dart:50`
- `_errorMessage: String?` — `frontend/lib/features/education/screens/best_university_screen.dart:51`
- `_isManualProgram: bool get` — `frontend/lib/features/education/screens/best_university_screen.dart:52`
- `_selectedProgram: unknown` — `frontend/lib/features/education/screens/best_university_screen.dart:54`
- `_isManualCity: bool get` — `frontend/lib/features/education/screens/best_university_screen.dart:55`
- `_selectedCity: unknown` — `frontend/lib/features/education/screens/best_university_screen.dart:57`
- `normalized: unknown` — `frontend/lib/features/education/screens/best_university_screen.dart:77`
- `normalized: unknown` — `frontend/lib/features/education/screens/best_university_screen.dart:81`
- `number: final` — `frontend/lib/features/education/screens/best_university_screen.dart:102`
- `number: final` — `frontend/lib/features/education/screens/best_university_screen.dart:120`
- `list: dynamic` — `frontend/lib/features/education/screens/best_university_screen.dart:149`
- `list: unknown` — `frontend/lib/features/education/screens/best_university_screen.dart:156`
- `return: unknown` — `frontend/lib/features/education/screens/best_university_screen.dart:176`
- `program: final` — `frontend/lib/features/education/screens/best_university_screen.dart:178`
- `city: final` — `frontend/lib/features/education/screens/best_university_screen.dart:180`
- `budget: final` — `frontend/lib/features/education/screens/best_university_screen.dart:181`
- `_errorMessage: unknown` — `frontend/lib/features/education/screens/best_university_screen.dart:185`
- `return: unknown` — `frontend/lib/features/education/screens/best_university_screen.dart:187`
- `_errorMessage: unknown` — `frontend/lib/features/education/screens/best_university_screen.dart:192`
- `return: unknown` — `frontend/lib/features/education/screens/best_university_screen.dart:194`
- `_isLoading: unknown` — `frontend/lib/features/education/screens/best_university_screen.dart:198`
- `_errorMessage: unknown` — `frontend/lib/features/education/screens/best_university_screen.dart:199`
- `response: final` — `frontend/lib/features/education/screens/best_university_screen.dart:203`
- `recommendations: final` — `frontend/lib/features/education/screens/best_university_screen.dart:214`
- `return: unknown` — `frontend/lib/features/education/screens/best_university_screen.dart:218`
- `_isLoading: unknown` — `frontend/lib/features/education/screens/best_university_screen.dart:222`
- `return: unknown` — `frontend/lib/features/education/screens/best_university_screen.dart:238`
- `_isLoading: unknown` — `frontend/lib/features/education/screens/best_university_screen.dart:242`
- `_errorMessage: unknown` — `frontend/lib/features/education/screens/best_university_screen.dart:243`
- `_selectedProgram: unknown` — `frontend/lib/features/education/screens/best_university_screen.dart:261`
- `_selectedCity: unknown` — `frontend/lib/features/education/screens/best_university_screen.dart:262`
- `_resultAwaiting: unknown` — `frontend/lib/features/education/screens/best_university_screen.dart:263`
- `_isLoading: unknown` — `frontend/lib/features/education/screens/best_university_screen.dart:264`
- `_errorMessage: unknown` — `frontend/lib/features/education/screens/best_university_screen.dart:265`
- `_resultAwaiting: unknown` — `frontend/lib/features/education/screens/best_university_screen.dart:530`
- `_selectedProgram: unknown` — `frontend/lib/features/education/screens/best_university_screen.dart:580`
- `return: unknown` — `frontend/lib/features/education/screens/best_university_screen.dart:629`
- `_selectedCity: unknown` — `frontend/lib/features/education/screens/best_university_screen.dart:632`
Methods:
- `dispose()` — `frontend/lib/features/education/screens/best_university_screen.dart:58`
- `_selectedProgramValue()` — `frontend/lib/features/education/screens/best_university_screen.dart:129`
- `_selectedCityValue()` — `frontend/lib/features/education/screens/best_university_screen.dart:137`
- `_submitForm()` — `frontend/lib/features/education/screens/best_university_screen.dart:171`
- `setState(()` — `frontend/lib/features/education/screens/best_university_screen.dart:197`
- `_resetForm()` — `frontend/lib/features/education/screens/best_university_screen.dart:250`
- `setState(()` — `frontend/lib/features/education/screens/best_university_screen.dart:260`
- `build(BuildContext context)` — `frontend/lib/features/education/screens/best_university_screen.dart:268`
- `_buildCompactHero()` — `frontend/lib/features/education/screens/best_university_screen.dart:348`
- `_buildAcademicCard()` — `frontend/lib/features/education/screens/best_university_screen.dart:426`
- `_buildPreferencesCard()` — `frontend/lib/features/education/screens/best_university_screen.dart:541`
- `_buildErrorCard()` — `frontend/lib/features/education/screens/best_university_screen.dart:724`

## _TinyLabel — `frontend/lib/features/education/screens/best_university_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatelessWidget.
Attributes:
- `icon: IconData` — `frontend/lib/features/education/screens/best_university_screen.dart:761`
- `text: String` — `frontend/lib/features/education/screens/best_university_screen.dart:762`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/education/screens/best_university_screen.dart:768`

## _FormSectionCard — `frontend/lib/features/education/screens/best_university_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatelessWidget.
Attributes:
- `icon: IconData` — `frontend/lib/features/education/screens/best_university_screen.dart:808`
- `title: String` — `frontend/lib/features/education/screens/best_university_screen.dart:809`
- `subtitle: String` — `frontend/lib/features/education/screens/best_university_screen.dart:810`
- `child: Widget` — `frontend/lib/features/education/screens/best_university_screen.dart:811`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/education/screens/best_university_screen.dart:819`

## _CompactNumberField — `frontend/lib/features/education/screens/best_university_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatelessWidget.
Attributes:
- `controller: TextEditingController` — `frontend/lib/features/education/screens/best_university_screen.dart:891`
- `label: String` — `frontend/lib/features/education/screens/best_university_screen.dart:892`
- `hint: String` — `frontend/lib/features/education/screens/best_university_screen.dart:893`
- `helper: String` — `frontend/lib/features/education/screens/best_university_screen.dart:894`
- `icon: IconData` — `frontend/lib/features/education/screens/best_university_screen.dart:895`
- `prefix: String?` — `frontend/lib/features/education/screens/best_university_screen.dart:896`
- `suffix: String?` — `frontend/lib/features/education/screens/best_university_screen.dart:897`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/education/screens/best_university_screen.dart:910`

## EducationChatScreen — `frontend/lib/features/education/screens/education_chat_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _EducationChatScreenState — `frontend/lib/features/education/screens/education_chat_screen.dart`
Type: Flutter/Dart class; module: education; parent: State.
Attributes:
- `_messageController: TextEditingController` — `frontend/lib/features/education/screens/education_chat_screen.dart:15`
- `_scrollController: ScrollController` — `frontend/lib/features/education/screens/education_chat_screen.dart:17`
- `_messages: List<_ChatMessage>` — `frontend/lib/features/education/screens/education_chat_screen.dart:20`
- `_isLoading: bool` — `frontend/lib/features/education/screens/education_chat_screen.dart:29`
- `question: final` — `frontend/lib/features/education/screens/education_chat_screen.dart:33`
- `return: unknown` — `frontend/lib/features/education/screens/education_chat_screen.dart:36`
- `_isLoading: unknown` — `frontend/lib/features/education/screens/education_chat_screen.dart:46`
- `answer: final` — `frontend/lib/features/education/screens/education_chat_screen.dart:55`
- `return: unknown` — `frontend/lib/features/education/screens/education_chat_screen.dart:59`
- `_isLoading: unknown` — `frontend/lib/features/education/screens/education_chat_screen.dart:69`
- `return: unknown` — `frontend/lib/features/education/screens/education_chat_screen.dart:74`
- `_isLoading: unknown` — `frontend/lib/features/education/screens/education_chat_screen.dart:86`
- `return: unknown` — `frontend/lib/features/education/screens/education_chat_screen.dart:97`
- `theme: final` — `frontend/lib/features/education/screens/education_chat_screen.dart:117`
- `index: unknown` — `frontend/lib/features/education/screens/education_chat_screen.dart:151`
Methods:
- `_sendMessage()` — `frontend/lib/features/education/screens/education_chat_screen.dart:31`
- `setState(()` — `frontend/lib/features/education/screens/education_chat_screen.dart:39`
- `_scrollToBottom()` — `frontend/lib/features/education/screens/education_chat_screen.dart:93`
- `dispose()` — `frontend/lib/features/education/screens/education_chat_screen.dart:107`
- `build(BuildContext context)` — `frontend/lib/features/education/screens/education_chat_screen.dart:114`

## _ChatMessage — `frontend/lib/features/education/screens/education_chat_screen.dart`
Type: Flutter/Dart class; module: education; parent: none.
Attributes:
- `text: String` — `frontend/lib/features/education/screens/education_chat_screen.dart:224`
- `isUser: bool` — `frontend/lib/features/education/screens/education_chat_screen.dart:225`
Methods:
- No application-defined methods extracted.

## _MessageBubble — `frontend/lib/features/education/screens/education_chat_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatelessWidget.
Attributes:
- `message: _ChatMessage` — `frontend/lib/features/education/screens/education_chat_screen.dart:234`
- `theme: final` — `frontend/lib/features/education/screens/education_chat_screen.dart:242`
- `bubbleColor: final` — `frontend/lib/features/education/screens/education_chat_screen.dart:243`
- `textColor: final` — `frontend/lib/features/education/screens/education_chat_screen.dart:247`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/education/screens/education_chat_screen.dart:239`

## _TypingBubble — `frontend/lib/features/education/screens/education_chat_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatelessWidget.
Attributes:
- `theme: final` — `frontend/lib/features/education/screens/education_chat_screen.dart:288`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/education/screens/education_chat_screen.dart:285`

## EducationHomeScreen — `frontend/lib/features/education/screens/education_home_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatelessWidget.
Attributes:
- `shortcut: final` — `frontend/lib/features/education/screens/education_home_screen.dart:19`
Methods:
- `_openCategory(
    BuildContext context, {
    required String category,
    required String title,
  })` — `frontend/lib/features/education/screens/education_home_screen.dart:13`
- `build(BuildContext context)` — `frontend/lib/features/education/screens/education_home_screen.dart:41`

## _EducationSearchField — `frontend/lib/features/education/screens/education_home_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _EducationSearchFieldState — `frontend/lib/features/education/screens/education_home_screen.dart`
Type: Flutter/Dart class; module: education; parent: State.
Attributes:
- `_controller: TextEditingController` — `frontend/lib/features/education/screens/education_home_screen.dart:294`
- `query: final` — `frontend/lib/features/education/screens/education_home_screen.dart:325`
- `return: unknown` — `frontend/lib/features/education/screens/education_home_screen.dart:331`
- `normalized: final` — `frontend/lib/features/education/screens/education_home_screen.dart:333`
- `return: unknown` — `frontend/lib/features/education/screens/education_home_screen.dart:340`
- `return: unknown` — `frontend/lib/features/education/screens/education_home_screen.dart:352`
- `return: unknown` — `frontend/lib/features/education/screens/education_home_screen.dart:363`
- `return: unknown` — `frontend/lib/features/education/screens/education_home_screen.dart:384`
- `compact: final` — `frontend/lib/features/education/screens/education_home_screen.dart:398`
Methods:
- `dispose()` — `frontend/lib/features/education/screens/education_home_screen.dart:295`
- `_openBestUniversity()` — `frontend/lib/features/education/screens/education_home_screen.dart:301`
- `_openList({
    required String category,
    required String title,
    required String searchText,
  })` — `frontend/lib/features/education/screens/education_home_screen.dart:307`
- `_runSearch()` — `frontend/lib/features/education/screens/education_home_screen.dart:323`
- `_categoryOnlySearch(String normalized, List<String> words)` — `frontend/lib/features/education/screens/education_home_screen.dart:396`
- `build(BuildContext context)` — `frontend/lib/features/education/screens/education_home_screen.dart:401`

## _CategoryCard — `frontend/lib/features/education/screens/education_home_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatelessWidget.
Attributes:
- `title: String` — `frontend/lib/features/education/screens/education_home_screen.dart:443`
- `subtitle: String` — `frontend/lib/features/education/screens/education_home_screen.dart:444`
- `icon: IconData` — `frontend/lib/features/education/screens/education_home_screen.dart:445`
- `backgroundColor: Color` — `frontend/lib/features/education/screens/education_home_screen.dart:446`
- `iconColor: Color` — `frontend/lib/features/education/screens/education_home_screen.dart:447`
- `onTap: VoidCallback` — `frontend/lib/features/education/screens/education_home_screen.dart:448`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/education/screens/education_home_screen.dart:458`

## _BestUniversityCard — `frontend/lib/features/education/screens/education_home_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _BestUniversityCardState — `frontend/lib/features/education/screens/education_home_screen.dart`
Type: Flutter/Dart class; module: education; parent: State.
Attributes:
- `_animationController: AnimationController` — `frontend/lib/features/education/screens/education_home_screen.dart:545`
- `_animationController: unknown` — `frontend/lib/features/education/screens/education_home_screen.dart:550`
- `value: final` — `frontend/lib/features/education/screens/education_home_screen.dart:574`
- `arrowOffset: final` — `frontend/lib/features/education/screens/education_home_screen.dart:575`
Methods:
- `initState()` — `frontend/lib/features/education/screens/education_home_screen.dart:546`
- `dispose()` — `frontend/lib/features/education/screens/education_home_screen.dart:556`
- `_openBestUniversityScreen()` — `frontend/lib/features/education/screens/education_home_screen.dart:562`
- `build(BuildContext context)` — `frontend/lib/features/education/screens/education_home_screen.dart:568`

## EducationLocationGate — `frontend/lib/features/education/screens/education_location_gate.dart`
Type: Flutter/Dart class; module: education; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _EducationLocationGateState — `frontend/lib/features/education/screens/education_location_gate.dart`
Type: Flutter/Dart class; module: education; parent: State.
Attributes:
- `_isCheckingLocation: bool` — `frontend/lib/features/education/screens/education_location_gate.dart:17`
- `_showEducationScreen: bool` — `frontend/lib/features/education/screens/education_location_gate.dart:18`
- `_waitingForLocationSettings: bool` — `frontend/lib/features/education/screens/education_location_gate.dart:19`
- `_isPromptOpen: bool` — `frontend/lib/features/education/screens/education_location_gate.dart:20`
- `_errorMessage: String?` — `frontend/lib/features/education/screens/education_location_gate.dart:21`
- `_waitingForLocationSettings: unknown` — `frontend/lib/features/education/screens/education_location_gate.dart:47`
- `permission: unknown` — `frontend/lib/features/education/screens/education_location_gate.dart:64`
- `serviceEnabled: final` — `frontend/lib/features/education/screens/education_location_gate.dart:69`
- `permission: final` — `frontend/lib/features/education/screens/education_location_gate.dart:71`
- `return: unknown` — `frontend/lib/features/education/screens/education_location_gate.dart:86`
- `_isCheckingLocation: unknown` — `frontend/lib/features/education/screens/education_location_gate.dart:90`
- `_showEducationScreen: unknown` — `frontend/lib/features/education/screens/education_location_gate.dart:91`
- `return: unknown` — `frontend/lib/features/education/screens/education_location_gate.dart:93`
- `return: unknown` — `frontend/lib/features/education/screens/education_location_gate.dart:99`
- `_isCheckingLocation: unknown` — `frontend/lib/features/education/screens/education_location_gate.dart:103`
- `return: unknown` — `frontend/lib/features/education/screens/education_location_gate.dart:109`
- `_isCheckingLocation: unknown` — `frontend/lib/features/education/screens/education_location_gate.dart:113`
- `_errorMessage: unknown` — `frontend/lib/features/education/screens/education_location_gate.dart:114`
- `return: unknown` — `frontend/lib/features/education/screens/education_location_gate.dart:127`
- `_isPromptOpen: unknown` — `frontend/lib/features/education/screens/education_location_gate.dart:129`
- `_showEducationScreen: unknown` — `frontend/lib/features/education/screens/education_location_gate.dart:226`
- `_isPromptOpen: unknown` — `frontend/lib/features/education/screens/education_location_gate.dart:242`
- `return: unknown` — `frontend/lib/features/education/screens/education_location_gate.dart:248`
- `_isCheckingLocation: unknown` — `frontend/lib/features/education/screens/education_location_gate.dart:252`
- `_errorMessage: unknown` — `frontend/lib/features/education/screens/education_location_gate.dart:253`
- `serviceEnabled: final` — `frontend/lib/features/education/screens/education_location_gate.dart:257`
- `_waitingForLocationSettings: unknown` — `frontend/lib/features/education/screens/education_location_gate.dart:261`
- `_isCheckingLocation: unknown` — `frontend/lib/features/education/screens/education_location_gate.dart:264`
- `return: unknown` — `frontend/lib/features/education/screens/education_location_gate.dart:268`
- `permission: LocationPermission` — `frontend/lib/features/education/screens/education_location_gate.dart:270`
- `permission: unknown` — `frontend/lib/features/education/screens/education_location_gate.dart:275`
- `return: unknown` — `frontend/lib/features/education/screens/education_location_gate.dart:299`
- `_isCheckingLocation: unknown` — `frontend/lib/features/education/screens/education_location_gate.dart:303`
- `_showEducationScreen: unknown` — `frontend/lib/features/education/screens/education_location_gate.dart:304`
- `return: unknown` — `frontend/lib/features/education/screens/education_location_gate.dart:308`
- `_isCheckingLocation: unknown` — `frontend/lib/features/education/screens/education_location_gate.dart:312`
- `_errorMessage: unknown` — `frontend/lib/features/education/screens/education_location_gate.dart:313`
Methods:
- `initState()` — `frontend/lib/features/education/screens/education_location_gate.dart:23`
- `dispose()` — `frontend/lib/features/education/screens/education_location_gate.dart:34`
- `didChangeAppLifecycleState(
    AppLifecycleState state,
  )` — `frontend/lib/features/education/screens/education_location_gate.dart:40`
- `_hasLocationPermission(
    LocationPermission permission,
  )` — `frontend/lib/features/education/screens/education_location_gate.dart:59`
- `_checkInitialLocationState()` — `frontend/lib/features/education/screens/education_location_gate.dart:66`
- `_showLocationPrompt()` — `frontend/lib/features/education/screens/education_location_gate.dart:122`
- `_enableLocation()` — `frontend/lib/features/education/screens/education_location_gate.dart:245`
- `setState(()` — `frontend/lib/features/education/screens/education_location_gate.dart:251`
- `build(BuildContext context)` — `frontend/lib/features/education/screens/education_location_gate.dart:319`

## InstituteDetailScreen — `frontend/lib/features/education/screens/institute_detail_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatefulWidget.
Attributes:
- `institute: Institute` — `frontend/lib/features/education/screens/institute_detail_screen.dart:10`
Methods:
- No application-defined methods extracted.

## _InstituteDetailScreenState — `frontend/lib/features/education/screens/institute_detail_screen.dart`
Type: Flutter/Dart class; module: education; parent: State.
Attributes:
- `_mapController: MapController` — `frontend/lib/features/education/screens/institute_detail_screen.dart:19`
- `_institute: Institute` — `frontend/lib/features/education/screens/institute_detail_screen.dart:20`
- `_userPosition: Position?` — `frontend/lib/features/education/screens/institute_detail_screen.dart:22`
- `_isRefreshingDetails: bool` — `frontend/lib/features/education/screens/institute_detail_screen.dart:24`
- `_isLoadingLocation: bool` — `frontend/lib/features/education/screens/institute_detail_screen.dart:26`
- `_showInstituteLabel: bool` — `frontend/lib/features/education/screens/institute_detail_screen.dart:27`
- `_locationError: String?` — `frontend/lib/features/education/screens/institute_detail_screen.dart:28`
- `_institute: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:34`
- `return: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:43`
- `_isRefreshingDetails: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:47`
- `freshInstitute: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:51`
- `return: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:56`
- `_institute: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:60`
- `_isRefreshingDetails: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:61`
- `return: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:65`
- `_isRefreshingDetails: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:69`
- `_isLoadingLocation: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:76`
- `_locationError: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:77`
- `serviceEnabled: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:81`
- `permission: LocationPermission` — `frontend/lib/features/education/screens/institute_detail_screen.dart:86`
- `permission: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:90`
- `lastKnownPosition: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:100`
- `position: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:102`
- `return: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:112`
- `_userPosition: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:116`
- `_isLoadingLocation: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:117`
- `return: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:125`
- `_isLoadingLocation: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:129`
- `_locationError: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:130`
- `return: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:137`
- `institutePoint: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:139`
- `return: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:146`
- `userPoint: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:149`
- `centrePoint: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:151`
- `distance: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:156`
- `zoom: double` — `frontend/lib/features/education/screens/institute_detail_screen.dart:163`
- `zoom: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:167`
- `zoom: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:169`
- `zoom: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:171`
- `zoom: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:173`
- `zoom: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:175`
- `zoom: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:177`
- `phone: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:186`
- `return: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:192`
- `cleanedPhone: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:194`
- `uri: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:196`
- `launched: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:198`
- `website: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:207`
- `return: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:211`
- `normalizedWebsite: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:213`
- `uri: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:218`
- `return: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:223`
- `launched: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:225`
- `email: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:234`
- `return: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:238`
- `uri: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:240`
- `launched: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:246`
- `return: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:259`
- `uri: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:261`
- `launched: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:267`
- `category: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:282`
- `cleanUrl: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:296`
- `names: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:310`
- `continue: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:315`
- `possibleName: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:319`
- `fees: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:335`
- `text: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:338`
- `label: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:341`
- `programNames: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:364`
- `courseNames: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:365`
- `scholarshipNames: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:367`
- `feeEntries: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:369`
- `feeEntry: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:764`
- `allNames: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:788`
- `institutePoint: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:929`
- `userPoint: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:931`
- `initialCentre: final` — `frontend/lib/features/education/screens/institute_detail_screen.dart:935`
- `_showInstituteLabel: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:972`
- `_showInstituteLabel: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:1020`
- `_showInstituteLabel: unknown` — `frontend/lib/features/education/screens/institute_detail_screen.dart:1119`
Methods:
- `initState()` — `frontend/lib/features/education/screens/institute_detail_screen.dart:30`
- `_refreshInstituteDetails()` — `frontend/lib/features/education/screens/institute_detail_screen.dart:40`
- `setState(()` — `frontend/lib/features/education/screens/institute_detail_screen.dart:46`
- `_loadUserLocation()` — `frontend/lib/features/education/screens/institute_detail_screen.dart:73`
- `setState(()` — `frontend/lib/features/education/screens/institute_detail_screen.dart:75`
- `_centreMapOnBothLocations()` — `frontend/lib/features/education/screens/institute_detail_screen.dart:134`
- `_makePhoneCall()` — `frontend/lib/features/education/screens/institute_detail_screen.dart:184`
- `_openWebsite()` — `frontend/lib/features/education/screens/institute_detail_screen.dart:205`
- `_sendEmail()` — `frontend/lib/features/education/screens/institute_detail_screen.dart:232`
- `_openDirections()` — `frontend/lib/features/education/screens/institute_detail_screen.dart:253`
- `_showMessage(String message)` — `frontend/lib/features/education/screens/institute_detail_screen.dart:274`
- `_categoryLabel()` — `frontend/lib/features/education/screens/institute_detail_screen.dart:280`
- `_optimizedImageUrl(String url, {int width = 1200, int height = 720})` — `frontend/lib/features/education/screens/institute_detail_screen.dart:294`
- `build(BuildContext context)` — `frontend/lib/features/education/screens/institute_detail_screen.dart:361`
- `_buildHeroImage()` — `frontend/lib/features/education/screens/institute_detail_screen.dart:501`
- `_heroFallback({bool showLoader = false})` — `frontend/lib/features/education/screens/institute_detail_screen.dart:552`
- `_buildTitleSection()` — `frontend/lib/features/education/screens/institute_detail_screen.dart:572`
- `_buildActionButtons()` — `frontend/lib/features/education/screens/institute_detail_screen.dart:654`
- `_buildOverviewCard()` — `frontend/lib/features/education/screens/institute_detail_screen.dart:691`
- `_buildFeeSection(List<MapEntry<String, String>> feeEntries)` — `frontend/lib/features/education/screens/institute_detail_screen.dart:749`
- `_buildProgramsSection(
    List<String> programNames,
    List<String> courseNames,
  )` — `frontend/lib/features/education/screens/institute_detail_screen.dart:783`
- `_buildScholarshipsSection(List<String> scholarshipNames)` — `frontend/lib/features/education/screens/institute_detail_screen.dart:822`
- `_buildLocationActions()` — `frontend/lib/features/education/screens/institute_detail_screen.dart:862`
- `_buildMapSection()` — `frontend/lib/features/education/screens/institute_detail_screen.dart:901`

## _ActionButton — `frontend/lib/features/education/screens/institute_detail_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatelessWidget.
Attributes:
- `icon: IconData` — `frontend/lib/features/education/screens/institute_detail_screen.dart:1241`
- `label: String` — `frontend/lib/features/education/screens/institute_detail_screen.dart:1242`
- `onTap: VoidCallback` — `frontend/lib/features/education/screens/institute_detail_screen.dart:1243`
- `isPrimary: bool` — `frontend/lib/features/education/screens/institute_detail_screen.dart:1244`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/education/screens/institute_detail_screen.dart:1252`

## _DetailSection — `frontend/lib/features/education/screens/institute_detail_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatelessWidget.
Attributes:
- `title: String` — `frontend/lib/features/education/screens/institute_detail_screen.dart:1286`
- `icon: IconData` — `frontend/lib/features/education/screens/institute_detail_screen.dart:1287`
- `child: Widget` — `frontend/lib/features/education/screens/institute_detail_screen.dart:1288`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/education/screens/institute_detail_screen.dart:1295`

## _InformationRow — `frontend/lib/features/education/screens/institute_detail_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatelessWidget.
Attributes:
- `icon: IconData` — `frontend/lib/features/education/screens/institute_detail_screen.dart:1349`
- `label: String` — `frontend/lib/features/education/screens/institute_detail_screen.dart:1350`
- `value: String` — `frontend/lib/features/education/screens/institute_detail_screen.dart:1351`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/education/screens/institute_detail_screen.dart:1358`

## InstitutesListScreen — `frontend/lib/features/education/screens/institutes_list_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatefulWidget.
Attributes:
- `category: String` — `frontend/lib/features/education/screens/institutes_list_screen.dart:10`
- `title: String` — `frontend/lib/features/education/screens/institutes_list_screen.dart:11`
- `initialSearch: String` — `frontend/lib/features/education/screens/institutes_list_screen.dart:12`
Methods:
- No application-defined methods extracted.

## _InstitutesListScreenState — `frontend/lib/features/education/screens/institutes_list_screen.dart`
Type: Flutter/Dart class; module: education; parent: State.
Attributes:
- `_searchController: TextEditingController` — `frontend/lib/features/education/screens/institutes_list_screen.dart:29`
- `_headerAnimationController: AnimationController` — `frontend/lib/features/education/screens/institutes_list_screen.dart:31`
- `_allInstitutes: List<Institute>` — `frontend/lib/features/education/screens/institutes_list_screen.dart:33`
- `_visibleInstitutes: List<Institute>` — `frontend/lib/features/education/screens/institutes_list_screen.dart:35`
- `_isLoading: bool` — `frontend/lib/features/education/screens/institutes_list_screen.dart:36`
- `_errorMessage: String?` — `frontend/lib/features/education/screens/institutes_list_screen.dart:38`
- `_headerAnimationController: unknown` — `frontend/lib/features/education/screens/institutes_list_screen.dart:47`
- `lastKnownPosition: final` — `frontend/lib/features/education/screens/institutes_list_screen.dart:94`
- `_isLoading: unknown` — `frontend/lib/features/education/screens/institutes_list_screen.dart:111`
- `_errorMessage: unknown` — `frontend/lib/features/education/screens/institutes_list_screen.dart:112`
- `serviceEnabled: final` — `frontend/lib/features/education/screens/institutes_list_screen.dart:117`
- `permission: LocationPermission` — `frontend/lib/features/education/screens/institutes_list_screen.dart:125`
- `permission: unknown` — `frontend/lib/features/education/screens/institutes_list_screen.dart:130`
- `position: final` — `frontend/lib/features/education/screens/institutes_list_screen.dart:146`
- `institutes: final` — `frontend/lib/features/education/screens/institutes_list_screen.dart:148`
- `return: unknown` — `frontend/lib/features/education/screens/institutes_list_screen.dart:158`
- `_allInstitutes: unknown` — `frontend/lib/features/education/screens/institutes_list_screen.dart:162`
- `_visibleInstitutes: unknown` — `frontend/lib/features/education/screens/institutes_list_screen.dart:163`
- `_isLoading: unknown` — `frontend/lib/features/education/screens/institutes_list_screen.dart:167`
- `return: unknown` — `frontend/lib/features/education/screens/institutes_list_screen.dart:171`
- `_isLoading: unknown` — `frontend/lib/features/education/screens/institutes_list_screen.dart:175`
- `_errorMessage: unknown` — `frontend/lib/features/education/screens/institutes_list_screen.dart:176`
- `_visibleInstitutes: unknown` — `frontend/lib/features/education/screens/institutes_list_screen.dart:188`
- `query: final` — `frontend/lib/features/education/screens/institutes_list_screen.dart:199`
- `name: final` — `frontend/lib/features/education/screens/institutes_list_screen.dart:223`
- `field: final` — `frontend/lib/features/education/screens/institutes_list_screen.dart:225`
- `fee: final` — `frontend/lib/features/education/screens/institutes_list_screen.dart:227`
- `name: final` — `frontend/lib/features/education/screens/institutes_list_screen.dart:249`
- `type: final` — `frontend/lib/features/education/screens/institutes_list_screen.dart:251`
- `description: final` — `frontend/lib/features/education/screens/institutes_list_screen.dart:253`
- `count: final` — `frontend/lib/features/education/screens/institutes_list_screen.dart:278`
- `singularTitle: final` — `frontend/lib/features/education/screens/institutes_list_screen.dart:280`
- `instituteIndex: final` — `frontend/lib/features/education/screens/institutes_list_screen.dart:390`
- `institute: final` — `frontend/lib/features/education/screens/institutes_list_screen.dart:393`
- `headerImageUrl: final` — `frontend/lib/features/education/screens/institutes_list_screen.dart:432`
- `value: final` — `frontend/lib/features/education/screens/institutes_list_screen.dart:440`
- `breathingScale: final` — `frontend/lib/features/education/screens/institutes_list_screen.dart:442`
- `cleanUrl: final` — `frontend/lib/features/education/screens/institutes_list_screen.dart:695`
Methods:
- `initState()` — `frontend/lib/features/education/screens/institutes_list_screen.dart:39`
- `dispose()` — `frontend/lib/features/education/screens/institutes_list_screen.dart:59`
- `_getFastPosition()` — `frontend/lib/features/education/screens/institutes_list_screen.dart:92`
- `_loadInstitutes()` — `frontend/lib/features/education/screens/institutes_list_screen.dart:107`
- `_filterInstitutes()` — `frontend/lib/features/education/screens/institutes_list_screen.dart:185`
- `setState(()` — `frontend/lib/features/education/screens/institutes_list_screen.dart:187`
- `_programsMatch(
    Institute institute,
    String query,
  )` — `frontend/lib/features/education/screens/institutes_list_screen.dart:216`
- `_scholarshipsMatch(
    Institute institute,
    String query,
  )` — `frontend/lib/features/education/screens/institutes_list_screen.dart:242`
- `_resultHeading()` — `frontend/lib/features/education/screens/institutes_list_screen.dart:273`
- `build(BuildContext context)` — `frontend/lib/features/education/screens/institutes_list_screen.dart:291`
- `_buildHeader()` — `frontend/lib/features/education/screens/institutes_list_screen.dart:430`
- `_optimizedHeaderImageUrl(
    String url,
  )` — `frontend/lib/features/education/screens/institutes_list_screen.dart:692`
- `_headerFallback()` — `frontend/lib/features/education/screens/institutes_list_screen.dart:709`
- `_buildSearchField()` — `frontend/lib/features/education/screens/institutes_list_screen.dart:730`
- `_buildListHeading()` — `frontend/lib/features/education/screens/institutes_list_screen.dart:802`
- `_buildErrorState()` — `frontend/lib/features/education/screens/institutes_list_screen.dart:979`
- `_buildEmptyState()` — `frontend/lib/features/education/screens/institutes_list_screen.dart:1042`

## _InstituteListCard — `frontend/lib/features/education/screens/institutes_list_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatelessWidget.
Attributes:
- `institute: Institute` — `frontend/lib/features/education/screens/institutes_list_screen.dart:1098`
- `position: int` — `frontend/lib/features/education/screens/institutes_list_screen.dart:1099`
- `cleanUrl: final` — `frontend/lib/features/education/screens/institutes_list_screen.dart:1107`
Methods:
- `_optimizedImageUrl(String url)` — `frontend/lib/features/education/screens/institutes_list_screen.dart:1105`
- `build(BuildContext context)` — `frontend/lib/features/education/screens/institutes_list_screen.dart:1121`
- `_buildInstituteImage()` — `frontend/lib/features/education/screens/institutes_list_screen.dart:1318`
- `_imageFallback()` — `frontend/lib/features/education/screens/institutes_list_screen.dart:1361`

## NearbyInstitutesMapScreen — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _NearbyInstitutesMapScreenState — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart`
Type: Flutter/Dart class; module: education; parent: State.
Attributes:
- `_isLoading: bool` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:19`
- `_errorMessage: String?` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:20`
- `_userPosition: Position?` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:21`
- `_institutes: List<Map<String, dynamic>>` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:23`
- `serviceEnabled: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:33`
- `permission: LocationPermission` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:41`
- `permission: unknown` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:46`
- `_isLoading: unknown` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:72`
- `_errorMessage: unknown` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:73`
- `position: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:77`
- `institutes: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:79`
- `uniqueInstitutes: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:86`
- `key: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:91`
- `return: unknown` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:101`
- `_userPosition: unknown` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:105`
- `_institutes: unknown` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:106`
- `_isLoading: unknown` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:109`
- `return: unknown` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:114`
- `_errorMessage: unknown` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:118`
- `_isLoading: unknown` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:119`
- `launched: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:124`
- `rawPhone: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:143`
- `return: unknown` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:148`
- `return: unknown` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:158`
- `phoneNumber: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:161`
- `uri: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:166`
- `latitude: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:178`
- `longitude: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:179`
- `return: unknown` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:183`
- `return: unknown` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:193`
- `destination: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:196`
- `uri: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:199`
- `website: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:215`
- `return: unknown` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:220`
- `return: unknown` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:230`
- `normalizedWebsite: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:233`
- `name: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:247`
- `category: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:250`
- `address: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:254`
- `distance: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:258`
- `distanceText: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:260`
- `phone: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:264`
- `website: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:267`
- `latitude: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:270`
- `longitude: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:272`
- `hasPhone: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:273`
- `hasWebsite: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:275`
- `hasLocation: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:276`
- `markers: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:459`
- `latitude: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:480`
- `longitude: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:482`
- `continue: unknown` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:488`
- `userLocation: final` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:580`
Methods:
- `initState()` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:25`
- `_getCurrentPosition()` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:31`
- `_loadMapData()` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:69`
- `setState(()` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:71`
- `_showInstituteInfo(
  Map<String, dynamic> institute,
)` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:244`
- `build(BuildContext context)` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:514`
- `_buildBody()` — `frontend/lib/features/education/screens/nearby_institutes_map_screen.dart:536`

## NearbyInstitutesTestScreen — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart`
Type: Flutter/Dart class; module: education; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _NearbyInstitutesTestScreenState — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart`
Type: Flutter/Dart class; module: education; parent: State.
Attributes:
- `_isLoading: bool` — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart:16`
- `_message: String` — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart:17`
- `_institutes: List<Map<String, dynamic>>` — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart:20`
- `serviceEnabled: final` — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart:24`
- `permission: LocationPermission` — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart:32`
- `permission: unknown` — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart:37`
- `_isLoading: unknown` — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart:63`
- `_institutes: unknown` — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart:64`
- `_message: unknown` — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart:65`
- `position: final` — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart:69`
- `return: unknown` — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart:73`
- `_message: unknown` — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart:77`
- `institutes: final` — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart:80`
- `return: unknown` — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart:89`
- `_institutes: unknown` — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart:93`
- `_message: unknown` — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart:94`
- `_isLoading: unknown` — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart:97`
- `return: unknown` — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart:101`
- `_message: unknown` — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart:105`
- `_isLoading: unknown` — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart:106`
- `institute: final` — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart:170`
- `name: final` — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart:172`
- `category: final` — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart:176`
- `distance: final` — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart:181`
- `distanceText: final` — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart:184`
Methods:
- `_getCurrentPosition()` — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart:22`
- `_loadNearbyInstitutes()` — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart:60`
- `setState(()` — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart:62`
- `build(BuildContext context)` — `frontend/lib/features/education/screens/nearby_institutes_test_screen.dart:110`

## BestUniversityService — `frontend/lib/features/education/services/best_university_service.dart`
Type: Flutter/Dart class; module: education; parent: none.
Attributes:
- `_baseUrl: String` — `frontend/lib/features/education/services/best_university_service.dart:7`
- `uri: final` — `frontend/lib/features/education/services/best_university_service.dart:20`
- `response: final` — `frontend/lib/features/education/services/best_university_service.dart:23`
- `decodedBody: dynamic` — `frontend/lib/features/education/services/best_university_service.dart:52`
- `decodedBody: unknown` — `frontend/lib/features/education/services/best_university_service.dart:56`
- `message: String` — `frontend/lib/features/education/services/best_university_service.dart:65`
- `message: unknown` — `frontend/lib/features/education/services/best_university_service.dart:69`
- `message: unknown` — `frontend/lib/features/education/services/best_university_service.dart:72`
Methods:
- No application-defined methods extracted.

## EducationChatService — `frontend/lib/features/education/services/education_chat_service.dart`
Type: Flutter/Dart class; module: education; parent: none.
Attributes:
- `cleanedQuestion: final` — `frontend/lib/features/education/services/education_chat_service.dart:11`
- `uri: final` — `frontend/lib/features/education/services/education_chat_service.dart:16`
- `response: final` — `frontend/lib/features/education/services/education_chat_service.dart:22`
- `data: final Map<String, dynamic>` — `frontend/lib/features/education/services/education_chat_service.dart:35`
- `answer: final` — `frontend/lib/features/education/services/education_chat_service.dart:41`
- `message: final` — `frontend/lib/features/education/services/education_chat_service.dart:51`
- `rethrow: unknown` — `frontend/lib/features/education/services/education_chat_service.dart:71`
Methods:
- `askQuestion(String question)` — `frontend/lib/features/education/services/education_chat_service.dart:10`

## Institute — `frontend/lib/features/education/services/institutes_service.dart`
Type: Flutter/Dart class; module: education; parent: none.
Attributes:
- `id: String` — `frontend/lib/features/education/services/institutes_service.dart:8`
- `name: String` — `frontend/lib/features/education/services/institutes_service.dart:9`
- `imageUrl: String` — `frontend/lib/features/education/services/institutes_service.dart:10`
- `category: String` — `frontend/lib/features/education/services/institutes_service.dart:11`
- `address: String` — `frontend/lib/features/education/services/institutes_service.dart:12`
- `city: String` — `frontend/lib/features/education/services/institutes_service.dart:13`
- `province: String` — `frontend/lib/features/education/services/institutes_service.dart:14`
- `country: String` — `frontend/lib/features/education/services/institutes_service.dart:15`
- `contact: String` — `frontend/lib/features/education/services/institutes_service.dart:16`
- `admissionsContact: String` — `frontend/lib/features/education/services/institutes_service.dart:17`
- `website: String` — `frontend/lib/features/education/services/institutes_service.dart:18`
- `email: String` — `frontend/lib/features/education/services/institutes_service.dart:19`
- `latitude: double` — `frontend/lib/features/education/services/institutes_service.dart:20`
- `longitude: double` — `frontend/lib/features/education/services/institutes_service.dart:21`
- `admissionInfo: String` — `frontend/lib/features/education/services/institutes_service.dart:22`
- `admissionStatus: String` — `frontend/lib/features/education/services/institutes_service.dart:23`
- `feeRange: String` — `frontend/lib/features/education/services/institutes_service.dart:24`
- `feeStructure: Map<String, dynamic>` — `frontend/lib/features/education/services/institutes_service.dart:25`
- `programs: List<dynamic>` — `frontend/lib/features/education/services/institutes_service.dart:26`
- `coursesOffered: List<dynamic>` — `frontend/lib/features/education/services/institutes_service.dart:27`
- `scholarships: List<dynamic>` — `frontend/lib/features/education/services/institutes_service.dart:28`
- `admissionUpdates: List<dynamic>` — `frontend/lib/features/education/services/institutes_service.dart:29`
- `distanceInMeters: double` — `frontend/lib/features/education/services/institutes_service.dart:30`
- `0: unknown` — `frontend/lib/features/education/services/institutes_service.dart:115`
- `kilometres: final` — `frontend/lib/features/education/services/institutes_service.dart:130`
- `distanceInMeters: unknown` — `frontend/lib/features/education/services/institutes_service.dart:142`
- `return: unknown` — `frontend/lib/features/education/services/institutes_service.dart:143`
- `distanceInMeters: unknown` — `frontend/lib/features/education/services/institutes_service.dart:145`
Methods:
- `_toDouble(dynamic value)` — `frontend/lib/features/education/services/institutes_service.dart:106`
- `calculateDistance({
    required double userLatitude,
    required double userLongitude,
  })` — `frontend/lib/features/education/services/institutes_service.dart:136`

## InstitutesService — `frontend/lib/features/education/services/institutes_service.dart`
Type: Flutter/Dart class; module: education; parent: none.
Attributes:
- `_baseUrl: String` — `frontend/lib/features/education/services/institutes_service.dart:157`
- `uri: final` — `frontend/lib/features/education/services/institutes_service.dart:166`
- `response: final` — `frontend/lib/features/education/services/institutes_service.dart:169`
- `decodedBody: dynamic` — `frontend/lib/features/education/services/institutes_service.dart:180`
- `decodedBody: unknown` — `frontend/lib/features/education/services/institutes_service.dart:184`
- `message: String` — `frontend/lib/features/education/services/institutes_service.dart:193`
- `message: unknown` — `frontend/lib/features/education/services/institutes_service.dart:197`
- `message: unknown` — `frontend/lib/features/education/services/institutes_service.dart:200`
- `instituteList: List<dynamic>` — `frontend/lib/features/education/services/institutes_service.dart:205`
- `instituteList: unknown` — `frontend/lib/features/education/services/institutes_service.dart:209`
- `possibleList: final` — `frontend/lib/features/education/services/institutes_service.dart:211`
- `instituteList: unknown` — `frontend/lib/features/education/services/institutes_service.dart:217`
- `instituteList: unknown` — `frontend/lib/features/education/services/institutes_service.dart:219`
- `instituteList: unknown` — `frontend/lib/features/education/services/institutes_service.dart:222`
- `institutes: final` — `frontend/lib/features/education/services/institutes_service.dart:224`
- `uri: final` — `frontend/lib/features/education/services/institutes_service.dart:254`
- `response: final` — `frontend/lib/features/education/services/institutes_service.dart:257`
- `decodedBody: dynamic` — `frontend/lib/features/education/services/institutes_service.dart:263`
- `decodedBody: unknown` — `frontend/lib/features/education/services/institutes_service.dart:267`
- `data: final` — `frontend/lib/features/education/services/institutes_service.dart:282`
- `decodedBody: unknown` — `frontend/lib/features/education/services/institutes_service.dart:285`
Methods:
- `fetchInstituteById(
    String instituteId,
  )` — `frontend/lib/features/education/services/institutes_service.dart:250`

## NearbyInstitutesService — `frontend/lib/features/education/services/nearby_institutes_service.dart`
Type: Flutter/Dart class; module: education; parent: none.
Attributes:
- `_baseUrl: String` — `frontend/lib/features/education/services/nearby_institutes_service.dart:7`
- `uri: final` — `frontend/lib/features/education/services/nearby_institutes_service.dart:15`
- `response: final` — `frontend/lib/features/education/services/nearby_institutes_service.dart:23`
- `decodedBody: final` — `frontend/lib/features/education/services/nearby_institutes_service.dart:33`
- `possibleList: final` — `frontend/lib/features/education/services/nearby_institutes_service.dart:45`
Methods:
- No application-defined methods extracted.

## GovernmentFee — `frontend/lib/features/government/models/government_models.dart`
Type: Flutter/Dart class; module: government; parent: none.
Attributes:
- `tier: String` — `frontend/lib/features/government/models/government_models.dart:2`
- `amount: num` — `frontend/lib/features/government/models/government_models.dart:3`
- `currency: String` — `frontend/lib/features/government/models/government_models.dart:4`
Methods:
- No application-defined methods extracted.

## GovernmentServiceItem — `frontend/lib/features/government/models/government_models.dart`
Type: Flutter/Dart class; module: government; parent: none.
Attributes:
- `id: String` — `frontend/lib/features/government/models/government_models.dart:20`
- `title: String` — `frontend/lib/features/government/models/government_models.dart:21`
- `department: String` — `frontend/lib/features/government/models/government_models.dart:22`
- `category: String` — `frontend/lib/features/government/models/government_models.dart:23`
- `serviceType: String` — `frontend/lib/features/government/models/government_models.dart:24`
- `shortDescription: String` — `frontend/lib/features/government/models/government_models.dart:25`
- `description: String` — `frontend/lib/features/government/models/government_models.dart:26`
- `eligibility: List<String>` — `frontend/lib/features/government/models/government_models.dart:27`
- `requiredDocuments: List<String>` — `frontend/lib/features/government/models/government_models.dart:28`
- `fees: List<GovernmentFee>` — `frontend/lib/features/government/models/government_models.dart:29`
- `processingMin: int?` — `frontend/lib/features/government/models/government_models.dart:30`
- `processingMax: int?` — `frontend/lib/features/government/models/government_models.dart:31`
- `processingUnit: String` — `frontend/lib/features/government/models/government_models.dart:32`
- `workflow: List<String>` — `frontend/lib/features/government/models/government_models.dart:33`
- `officialLink: String` — `frontend/lib/features/government/models/government_models.dart:34`
- `contactEmail: String` — `frontend/lib/features/government/models/government_models.dart:35`
- `dataSource: String` — `frontend/lib/features/government/models/government_models.dart:36`
- `isTransactional: bool get` — `frontend/lib/features/government/models/government_models.dart:57`
- `processing: final` — `frontend/lib/features/government/models/government_models.dart:61`
Methods:
- No application-defined methods extracted.

## GovernmentOfficeItem — `frontend/lib/features/government/models/government_models.dart`
Type: Flutter/Dart class; module: government; parent: none.
Attributes:
- `id: String` — `frontend/lib/features/government/models/government_models.dart:92`
- `name: String` — `frontend/lib/features/government/models/government_models.dart:93`
- `address: String` — `frontend/lib/features/government/models/government_models.dart:94`
- `city: String` — `frontend/lib/features/government/models/government_models.dart:95`
- `province: String` — `frontend/lib/features/government/models/government_models.dart:96`
- `latitude: double` — `frontend/lib/features/government/models/government_models.dart:97`
- `longitude: double` — `frontend/lib/features/government/models/government_models.dart:98`
- `phone: String` — `frontend/lib/features/government/models/government_models.dart:99`
- `distanceKm: double` — `frontend/lib/features/government/models/government_models.dart:100`
- `isOpen: bool` — `frontend/lib/features/government/models/government_models.dart:101`
- `hoursKnown: bool` — `frontend/lib/features/government/models/government_models.dart:102`
- `locationStatus: String` — `frontend/lib/features/government/models/government_models.dart:103`
- `estimatedWaitTime: int?` — `frontend/lib/features/government/models/government_models.dart:104`
- `insiderTip: String` — `frontend/lib/features/government/models/government_models.dart:105`
- `hasApproximateLocation: bool get` — `frontend/lib/features/government/models/government_models.dart:123`
- `normalized: final` — `frontend/lib/features/government/models/government_models.dart:127`
- `location: final` — `frontend/lib/features/government/models/government_models.dart:136`
- `value: final` — `frontend/lib/features/government/models/government_models.dart:160`
Methods:
- No application-defined methods extracted.

## GovernmentApplicationItem — `frontend/lib/features/government/models/government_models.dart`
Type: Flutter/Dart class; module: government; parent: none.
Attributes:
- `id: String` — `frontend/lib/features/government/models/government_models.dart:175`
- `serviceId: String` — `frontend/lib/features/government/models/government_models.dart:176`
- `trackingId: String` — `frontend/lib/features/government/models/government_models.dart:177`
- `status: String` — `frontend/lib/features/government/models/government_models.dart:178`
- `workflow: List<String>` — `frontend/lib/features/government/models/government_models.dart:179`
- `createdAt: DateTime?` — `frontend/lib/features/government/models/government_models.dart:180`
Methods:
- No application-defined methods extracted.

## GovernmentDocumentRequirement — `frontend/lib/features/government/models/government_models.dart`
Type: Flutter/Dart class; module: government; parent: none.
Attributes:
- `type: String` — `frontend/lib/features/government/models/government_models.dart:205`
- `label: String` — `frontend/lib/features/government/models/government_models.dart:206`
- `permanent: bool` — `frontend/lib/features/government/models/government_models.dart:207`
Methods:
- No application-defined methods extracted.

## GovernmentApplicationField — `frontend/lib/features/government/models/government_models.dart`
Type: Flutter/Dart class; module: government; parent: none.
Attributes:
- `key: String` — `frontend/lib/features/government/models/government_models.dart:222`
- `label: String` — `frontend/lib/features/government/models/government_models.dart:223`
- `placeholder: String` — `frontend/lib/features/government/models/government_models.dart:224`
- `options: List<String>` — `frontend/lib/features/government/models/government_models.dart:225`
Methods:
- No application-defined methods extracted.

## GovernmentApplicationRequirements — `frontend/lib/features/government/models/government_models.dart`
Type: Flutter/Dart class; module: government; parent: none.
Attributes:
- `documents: List<GovernmentDocumentRequirement>` — `frontend/lib/features/government/models/government_models.dart:244`
- `fields: List<GovernmentApplicationField>` — `frontend/lib/features/government/models/government_models.dart:245`
Methods:
- No application-defined methods extracted.

## ApplicationTrackingScreen — `frontend/lib/features/government/screens/application_tracking_screen.dart`
Type: Flutter/Dart class; module: government; parent: StatefulWidget.
Attributes:
- `initialApplication: GovernmentApplicationItem?` — `frontend/lib/features/government/screens/application_tracking_screen.dart:10`
Methods:
- No application-defined methods extracted.

## _ApplicationTrackingScreenState — `frontend/lib/features/government/screens/application_tracking_screen.dart`
Type: Flutter/Dart class; module: government; parent: State.
Attributes:
- `_applications: List<GovernmentApplicationItem>` — `frontend/lib/features/government/screens/application_tracking_screen.dart:18`
- `_selected: GovernmentApplicationItem?` — `frontend/lib/features/government/screens/application_tracking_screen.dart:19`
- `_loading: bool` — `frontend/lib/features/government/screens/application_tracking_screen.dart:20`
- `_error: String?` — `frontend/lib/features/government/screens/application_tracking_screen.dart:21`
- `_selected: unknown` — `frontend/lib/features/government/screens/application_tracking_screen.dart:26`
- `_loading: unknown` — `frontend/lib/features/government/screens/application_tracking_screen.dart:32`
- `_error: unknown` — `frontend/lib/features/government/screens/application_tracking_screen.dart:33`
- `applications: final` — `frontend/lib/features/government/screens/application_tracking_screen.dart:36`
- `_applications: unknown` — `frontend/lib/features/government/screens/application_tracking_screen.dart:39`
- `_selected: unknown` — `frontend/lib/features/government/screens/application_tracking_screen.dart:40`
- `application: final` — `frontend/lib/features/government/screens/application_tracking_screen.dart:91`
- `active: final` — `frontend/lib/features/government/screens/application_tracking_screen.dart:92`
Methods:
- `initState()` — `frontend/lib/features/government/screens/application_tracking_screen.dart:22`
- `_load()` — `frontend/lib/features/government/screens/application_tracking_screen.dart:29`
- `setState(()` — `frontend/lib/features/government/screens/application_tracking_screen.dart:31`
- `build(BuildContext context)` — `frontend/lib/features/government/screens/application_tracking_screen.dart:54`

## _ApplicationTimeline — `frontend/lib/features/government/screens/application_tracking_screen.dart`
Type: Flutter/Dart class; module: government; parent: StatelessWidget.
Attributes:
- `application: GovernmentApplicationItem` — `frontend/lib/features/government/screens/application_tracking_screen.dart:147`
- `current: final` — `frontend/lib/features/government/screens/application_tracking_screen.dart:151`
- `completed: final` — `frontend/lib/features/government/screens/application_tracking_screen.dart:199`
- `active: final` — `frontend/lib/features/government/screens/application_tracking_screen.dart:200`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/government/screens/application_tracking_screen.dart:149`

## AssistantChatScreen — `frontend/lib/features/government/screens/assistant_chat_screen.dart`
Type: Flutter/Dart class; module: government; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _AssistantChatScreenState — `frontend/lib/features/government/screens/assistant_chat_screen.dart`
Type: Flutter/Dart class; module: government; parent: State.
Attributes:
- `_controller: final` — `frontend/lib/features/government/screens/assistant_chat_screen.dart:15`
- `_messages: final` — `frontend/lib/features/government/screens/assistant_chat_screen.dart:16`
- `_sending: bool` — `frontend/lib/features/government/screens/assistant_chat_screen.dart:23`
- `message: final` — `frontend/lib/features/government/screens/assistant_chat_screen.dart:32`
- `_sending: unknown` — `frontend/lib/features/government/screens/assistant_chat_screen.dart:36`
- `result: final` — `frontend/lib/features/government/screens/assistant_chat_screen.dart:40`
Methods:
- `dispose()` — `frontend/lib/features/government/screens/assistant_chat_screen.dart:24`
- `_send()` — `frontend/lib/features/government/screens/assistant_chat_screen.dart:30`
- `setState(()` — `frontend/lib/features/government/screens/assistant_chat_screen.dart:34`
- `build(BuildContext context)` — `frontend/lib/features/government/screens/assistant_chat_screen.dart:69`

## _ChatMessage — `frontend/lib/features/government/screens/assistant_chat_screen.dart`
Type: Flutter/Dart class; module: government; parent: none.
Attributes:
- `text: String` — `frontend/lib/features/government/screens/assistant_chat_screen.dart:126`
- `isUser: bool` — `frontend/lib/features/government/screens/assistant_chat_screen.dart:127`
- `isError: bool` — `frontend/lib/features/government/screens/assistant_chat_screen.dart:128`
- `service: GovernmentServiceItem?` — `frontend/lib/features/government/screens/assistant_chat_screen.dart:129`
Methods:
- No application-defined methods extracted.

## _Bubble — `frontend/lib/features/government/screens/assistant_chat_screen.dart`
Type: Flutter/Dart class; module: government; parent: StatelessWidget.
Attributes:
- `message: _ChatMessage` — `frontend/lib/features/government/screens/assistant_chat_screen.dart:139`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/government/screens/assistant_chat_screen.dart:141`

## CategoryBrowseScreen — `frontend/lib/features/government/screens/category_browse_screen.dart`
Type: Flutter/Dart class; module: government; parent: StatefulWidget.
Attributes:
- `category: String?` — `frontend/lib/features/government/screens/category_browse_screen.dart:13`
- `title: String?` — `frontend/lib/features/government/screens/category_browse_screen.dart:14`
- `initialSearch: String` — `frontend/lib/features/government/screens/category_browse_screen.dart:15`
Methods:
- No application-defined methods extracted.

## _CategoryBrowseScreenState — `frontend/lib/features/government/screens/category_browse_screen.dart`
Type: Flutter/Dart class; module: government; parent: State.
Attributes:
- `_searchController: final` — `frontend/lib/features/government/screens/category_browse_screen.dart:29`
- `_future: Future<List<GovernmentServiceItem>>` — `frontend/lib/features/government/screens/category_browse_screen.dart:30`
- `_services: List<GovernmentServiceItem>` — `frontend/lib/features/government/screens/category_browse_screen.dart:31`
- `_title: String get` — `frontend/lib/features/government/screens/category_browse_screen.dart:32`
- `_future: unknown` — `frontend/lib/features/government/screens/category_browse_screen.dart:39`
- `services: final` — `frontend/lib/features/government/screens/category_browse_screen.dart:49`
- `_services: unknown` — `frontend/lib/features/government/screens/category_browse_screen.dart:55`
- `query: final` — `frontend/lib/features/government/screens/category_browse_screen.dart:60`
- `visible: final` — `frontend/lib/features/government/screens/category_browse_screen.dart:134`
Methods:
- `initState()` — `frontend/lib/features/government/screens/category_browse_screen.dart:34`
- `dispose()` — `frontend/lib/features/government/screens/category_browse_screen.dart:41`
- `_refresh()` — `frontend/lib/features/government/screens/category_browse_screen.dart:69`
- `setState(()` — `frontend/lib/features/government/screens/category_browse_screen.dart:71`
- `_openService(GovernmentServiceItem service)` — `frontend/lib/features/government/screens/category_browse_screen.dart:74`
- `build(BuildContext context)` — `frontend/lib/features/government/screens/category_browse_screen.dart:99`
- `_categoryHeader()` — `frontend/lib/features/government/screens/category_browse_screen.dart:189`
- `_searchField()` — `frontend/lib/features/government/screens/category_browse_screen.dart:267`

## _ServiceResultCard — `frontend/lib/features/government/screens/category_browse_screen.dart`
Type: Flutter/Dart class; module: government; parent: StatelessWidget.
Attributes:
- `service: GovernmentServiceItem` — `frontend/lib/features/government/screens/category_browse_screen.dart:303`
- `position: int` — `frontend/lib/features/government/screens/category_browse_screen.dart:304`
- `onTap: VoidCallback` — `frontend/lib/features/government/screens/category_browse_screen.dart:305`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/government/screens/category_browse_screen.dart:312`

## GovernmentApplicationScreen — `frontend/lib/features/government/screens/government_application_screen.dart`
Type: Flutter/Dart class; module: government; parent: StatefulWidget.
Attributes:
- `service: GovernmentServiceItem` — `frontend/lib/features/government/screens/government_application_screen.dart:12`
Methods:
- No application-defined methods extracted.

## _GovernmentApplicationScreenState — `frontend/lib/features/government/screens/government_application_screen.dart`
Type: Flutter/Dart class; module: government; parent: State.
Attributes:
- `_government: final` — `frontend/lib/features/government/screens/government_application_screen.dart:22`
- `_identity: final` — `frontend/lib/features/government/screens/government_application_screen.dart:23`
- `_controllers: Map<String, TextEditingController>` — `frontend/lib/features/government/screens/government_application_screen.dart:24`
- `_answers: Map<String, String>` — `frontend/lib/features/government/screens/government_application_screen.dart:25`
- `_requirements: GovernmentApplicationRequirements?` — `frontend/lib/features/government/screens/government_application_screen.dart:26`
- `_vault: List<IdentityDocumentItem>` — `frontend/lib/features/government/screens/government_application_screen.dart:27`
- `_step: int` — `frontend/lib/features/government/screens/government_application_screen.dart:28`
- `_loading: bool` — `frontend/lib/features/government/screens/government_application_screen.dart:29`
- `_submitting: bool` — `frontend/lib/features/government/screens/government_application_screen.dart:30`
- `_eligible: bool` — `frontend/lib/features/government/screens/government_application_screen.dart:31`
- `_consent: bool` — `frontend/lib/features/government/screens/government_application_screen.dart:32`
- `_declaration: bool` — `frontend/lib/features/government/screens/government_application_screen.dart:33`
- `_error: String?` — `frontend/lib/features/government/screens/government_application_screen.dart:34`
- `_loading: unknown` — `frontend/lib/features/government/screens/government_application_screen.dart:52`
- `_error: unknown` — `frontend/lib/features/government/screens/government_application_screen.dart:53`
- `values: final` — `frontend/lib/features/government/screens/government_application_screen.dart:56`
- `requirements: final` — `frontend/lib/features/government/screens/government_application_screen.dart:60`
- `_requirements: unknown` — `frontend/lib/features/government/screens/government_application_screen.dart:69`
- `_vault: unknown` — `frontend/lib/features/government/screens/government_application_screen.dart:70`
- `_documentsReady: bool get` — `frontend/lib/features/government/screens/government_application_screen.dart:86`
- `true: unknown` — `frontend/lib/features/government/screens/government_application_screen.dart:91`
- `document: final` — `frontend/lib/features/government/screens/government_application_screen.dart:94`
- `return: unknown` — `frontend/lib/features/government/screens/government_application_screen.dart:109`
- `return: unknown` — `frontend/lib/features/government/screens/government_application_screen.dart:113`
- `value: final` — `frontend/lib/features/government/screens/government_application_screen.dart:119`
- `return: unknown` — `frontend/lib/features/government/screens/government_application_screen.dart:122`
- `return: unknown` — `frontend/lib/features/government/screens/government_application_screen.dart:133`
- `documents: final` — `frontend/lib/features/government/screens/government_application_screen.dart:137`
- `consent: final` — `frontend/lib/features/government/screens/government_application_screen.dart:140`
- `application: final` — `frontend/lib/features/government/screens/government_application_screen.dart:144`
- `_step: unknown` — `frontend/lib/features/government/screens/government_application_screen.dart:197`
- `document: final` — `frontend/lib/features/government/screens/government_application_screen.dart:284`
- `document: unknown` — `frontend/lib/features/government/screens/government_application_screen.dart:288`
- `document: unknown` — `frontend/lib/features/government/screens/government_application_screen.dart:297`
Methods:
- `initState()` — `frontend/lib/features/government/screens/government_application_screen.dart:35`
- `dispose()` — `frontend/lib/features/government/screens/government_application_screen.dart:41`
- `_load()` — `frontend/lib/features/government/screens/government_application_screen.dart:49`
- `setState(()` — `frontend/lib/features/government/screens/government_application_screen.dart:51`
- `_addDocument(GovernmentDocumentRequirement required)` — `frontend/lib/features/government/screens/government_application_screen.dart:92`
- `_continue()` — `frontend/lib/features/government/screens/government_application_screen.dart:105`
- `_prepare()` — `frontend/lib/features/government/screens/government_application_screen.dart:129`
- `setState(()` — `frontend/lib/features/government/screens/government_application_screen.dart:135`
- `build(BuildContext context)` — `frontend/lib/features/government/screens/government_application_screen.dart:164`
- `_eligibilityStep()` — `frontend/lib/features/government/screens/government_application_screen.dart:240`
- `_documentsStep()` — `frontend/lib/features/government/screens/government_application_screen.dart:274`
- `_detailsStep()` — `frontend/lib/features/government/screens/government_application_screen.dart:320`
- `_reviewStep()` — `frontend/lib/features/government/screens/government_application_screen.dart:359`
- `_labelFor(String key)` — `frontend/lib/features/government/screens/government_application_screen.dart:401`
- `_snack(String message)` — `frontend/lib/features/government/screens/government_application_screen.dart:408`

## GovernmentHomeScreen — `frontend/lib/features/government/screens/government_home_screen.dart`
Type: Flutter/Dart class; module: government; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _GovernmentHomeScreenState — `frontend/lib/features/government/screens/government_home_screen.dart`
Type: Flutter/Dart class; module: government; parent: State.
Attributes:
- `_api: final` — `frontend/lib/features/government/screens/government_home_screen.dart:23`
- `_searchController: final` — `frontend/lib/features/government/screens/government_home_screen.dart:24`
- `_services: List<GovernmentServiceItem>` — `frontend/lib/features/government/screens/government_home_screen.dart:25`
- `_error: String?` — `frontend/lib/features/government/screens/government_home_screen.dart:26`
- `_loading: bool` — `frontend/lib/features/government/screens/government_home_screen.dart:27`
- `_loading: unknown` — `frontend/lib/features/government/screens/government_home_screen.dart:43`
- `_error: unknown` — `frontend/lib/features/government/screens/government_home_screen.dart:44`
- `services: final` — `frontend/lib/features/government/screens/government_home_screen.dart:47`
- `shortcut: final` — `frontend/lib/features/government/screens/government_home_screen.dart:64`
- `query: final` — `frontend/lib/features/government/screens/government_home_screen.dart:85`
- `return: unknown` — `frontend/lib/features/government/screens/government_home_screen.dart:90`
- `categories: final` — `frontend/lib/features/government/screens/government_home_screen.dart:97`
- `category: final` — `frontend/lib/features/government/screens/government_home_screen.dart:168`
- `count: final` — `frontend/lib/features/government/screens/government_home_screen.dart:169`
Methods:
- `initState()` — `frontend/lib/features/government/screens/government_home_screen.dart:28`
- `dispose()` — `frontend/lib/features/government/screens/government_home_screen.dart:34`
- `_load()` — `frontend/lib/features/government/screens/government_home_screen.dart:40`
- `setState(()` — `frontend/lib/features/government/screens/government_home_screen.dart:42`
- `_open(Widget screen)` — `frontend/lib/features/government/screens/government_home_screen.dart:59`
- `_openCategory(String category)` — `frontend/lib/features/government/screens/government_home_screen.dart:62`
- `_search()` — `frontend/lib/features/government/screens/government_home_screen.dart:83`
- `build(BuildContext context)` — `frontend/lib/features/government/screens/government_home_screen.dart:94`
- `_header()` — `frontend/lib/features/government/screens/government_home_screen.dart:188`
- `_hero()` — `frontend/lib/features/government/screens/government_home_screen.dart:208`
- `_searchField()` — `frontend/lib/features/government/screens/government_home_screen.dart:269`
- `_governmentTools()` — `frontend/lib/features/government/screens/government_home_screen.dart:307`

## _QuickAction — `frontend/lib/features/government/screens/government_home_screen.dart`
Type: Flutter/Dart class; module: government; parent: StatelessWidget.
Attributes:
- `icon: IconData` — `frontend/lib/features/government/screens/government_home_screen.dart:330`
- `label: String` — `frontend/lib/features/government/screens/government_home_screen.dart:331`
- `onTap: VoidCallback` — `frontend/lib/features/government/screens/government_home_screen.dart:332`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/government/screens/government_home_screen.dart:338`

## _CategoryCard — `frontend/lib/features/government/screens/government_home_screen.dart`
Type: Flutter/Dart class; module: government; parent: StatelessWidget.
Attributes:
- `category: String` — `frontend/lib/features/government/screens/government_home_screen.dart:380`
- `count: int` — `frontend/lib/features/government/screens/government_home_screen.dart:381`
- `onTap: VoidCallback` — `frontend/lib/features/government/screens/government_home_screen.dart:382`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/government/screens/government_home_screen.dart:388`

## _ErrorState — `frontend/lib/features/government/screens/government_home_screen.dart`
Type: Flutter/Dart class; module: government; parent: StatelessWidget.
Attributes:
- `message: String` — `frontend/lib/features/government/screens/government_home_screen.dart:451`
- `onRetry: VoidCallback` — `frontend/lib/features/government/screens/government_home_screen.dart:452`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/government/screens/government_home_screen.dart:454`

## GovernmentViewSwitch — `frontend/lib/features/government/screens/government_service_map_screen.dart`
Type: Flutter/Dart class; module: government; parent: StatelessWidget.
Attributes:
- `mapSelected: bool` — `frontend/lib/features/government/screens/government_service_map_screen.dart:12`
- `onSwitch: VoidCallback` — `frontend/lib/features/government/screens/government_service_map_screen.dart:13`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/government/screens/government_service_map_screen.dart:19`
- `_option(
    BuildContext context,
    String label,
    IconData icon,
    bool selected,
  )` — `frontend/lib/features/government/screens/government_service_map_screen.dart:31`

## _ServicePin — `frontend/lib/features/government/screens/government_service_map_screen.dart`
Type: Flutter/Dart class; module: government; parent: none.
Attributes:
- `office: GovernmentOfficeItem` — `frontend/lib/features/government/screens/government_service_map_screen.dart:86`
- `service: GovernmentServiceItem` — `frontend/lib/features/government/screens/government_service_map_screen.dart:87`
Methods:
- No application-defined methods extracted.

## GovernmentServiceMapScreen — `frontend/lib/features/government/screens/government_service_map_screen.dart`
Type: Flutter/Dart class; module: government; parent: StatefulWidget.
Attributes:
- `services: List<GovernmentServiceItem>` — `frontend/lib/features/government/screens/government_service_map_screen.dart:93`
- `api: GovernmentApiService?` — `frontend/lib/features/government/screens/government_service_map_screen.dart:94`
Methods:
- No application-defined methods extracted.

## _GovernmentServiceMapScreenState — `frontend/lib/features/government/screens/government_service_map_screen.dart`
Type: Flutter/Dart class; module: government; parent: State.
Attributes:
- `_result: Future<List<_ServicePin>>` — `frontend/lib/features/government/screens/government_service_map_screen.dart:110`
- `_services: List<GovernmentServiceItem>` — `frontend/lib/features/government/screens/government_service_map_screen.dart:111`
- `_category: String?` — `frontend/lib/features/government/screens/government_service_map_screen.dart:112`
- `_service: GovernmentServiceItem?` — `frontend/lib/features/government/screens/government_service_map_screen.dart:113`
- `_query: String` — `frontend/lib/features/government/screens/government_service_map_screen.dart:115`
- `_result: unknown` — `frontend/lib/features/government/screens/government_service_map_screen.dart:120`
- `api: final` — `frontend/lib/features/government/screens/government_service_map_screen.dart:130`
- `services: final` — `frontend/lib/features/government/screens/government_service_map_screen.dart:131`
- `_services: unknown` — `frontend/lib/features/government/screens/government_service_map_screen.dart:134`
- `groups: final` — `frontend/lib/features/government/screens/government_service_map_screen.dart:135`
- `offices: final` — `frontend/lib/features/government/screens/government_service_map_screen.dart:137`
- `result: final` — `frontend/lib/features/government/screens/government_service_map_screen.dart:193`
- `permission: unknown` — `frontend/lib/features/government/screens/government_service_map_screen.dart:229`
- `position: final` — `frontend/lib/features/government/screens/government_service_map_screen.dart:235`
- `_center: unknown` — `frontend/lib/features/government/screens/government_service_map_screen.dart:237`
- `_result: unknown` — `frontend/lib/features/government/screens/government_service_map_screen.dart:240`
- `office: final` — `frontend/lib/features/government/screens/government_service_map_screen.dart:261`
- `details: final` — `frontend/lib/features/government/screens/government_service_map_screen.dart:262`
- `categories: final` — `frontend/lib/features/government/screens/government_service_map_screen.dart:303`
- `_category: unknown` — `frontend/lib/features/government/screens/government_service_map_screen.dart:330`
- `_service: unknown` — `frontend/lib/features/government/screens/government_service_map_screen.dart:331`
- `locations: final` — `frontend/lib/features/government/screens/government_service_map_screen.dart:387`
- `markers: final` — `frontend/lib/features/government/screens/government_service_map_screen.dart:391`
- `pin: final` — `frontend/lib/features/government/screens/government_service_map_screen.dart:394`
- `visible: final` — `frontend/lib/features/government/screens/government_service_map_screen.dart:460`
- `_result: unknown` — `frontend/lib/features/government/screens/government_service_map_screen.dart:544`
Methods:
- `initState()` — `frontend/lib/features/government/screens/government_service_map_screen.dart:116`
- `dispose()` — `frontend/lib/features/government/screens/government_service_map_screen.dart:122`
- `_showLegend()` — `frontend/lib/features/government/screens/government_service_map_screen.dart:160`
- `_search()` — `frontend/lib/features/government/screens/government_service_map_screen.dart:190`
- `_recenter()` — `frontend/lib/features/government/screens/government_service_map_screen.dart:221`
- `_openDetails(GovernmentServiceItem service)` — `frontend/lib/features/government/screens/government_service_map_screen.dart:252`
- `_select(_ServicePin pin)` — `frontend/lib/features/government/screens/government_service_map_screen.dart:259`
- `_filters()` — `frontend/lib/features/government/screens/government_service_map_screen.dart:301`
- `_officeSheet(List<_ServicePin> pins)` — `frontend/lib/features/government/screens/government_service_map_screen.dart:413`
- `_directory(List<_ServicePin> pins)` — `frontend/lib/features/government/screens/government_service_map_screen.dart:458`
- `build(BuildContext context)` — `frontend/lib/features/government/screens/government_service_map_screen.dart:505`

## NearbyOfficesScreen — `frontend/lib/features/government/screens/nearby_offices_screen.dart`
Type: Flutter/Dart class; module: government; parent: StatefulWidget.
Attributes:
- `service: GovernmentServiceItem` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:15`
Methods:
- No application-defined methods extracted.

## _NearbyOfficesScreenState — `frontend/lib/features/government/screens/nearby_offices_screen.dart`
Type: Flutter/Dart class; module: government; parent: State.
Attributes:
- `_mapController: GovernmentMapController` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:22`
- `_offices: List<GovernmentOfficeItem>` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:23`
- `_center: LatLng` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:24`
- `_map: bool` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:25`
- `_loading: bool` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:26`
- `_error: String?` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:27`
- `_loading: unknown` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:43`
- `_error: unknown` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:44`
- `permission: unknown` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:50`
- `permission: unknown` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:53`
- `position: final` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:54`
- `_center: unknown` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:55`
- `offices: final` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:58`
- `uri: final` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:76`
- `launched: final` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:81`
- `permission: unknown` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:105`
- `position: final` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:111`
- `office: final` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:242`
- `initialCenter: final` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:354`
Methods:
- `initState()` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:28`
- `dispose()` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:34`
- `_load()` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:40`
- `setState(()` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:42`
- `_openDirections(GovernmentOfficeItem office)` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:74`
- `_feedback(GovernmentOfficeItem office)` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:88`
- `_recenter()` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:97`
- `_showOfficeInfo(GovernmentOfficeItem office)` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:129`
- `build(BuildContext context)` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:203`
- `_listView()` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:235`
- `_mapView()` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:352`

## _OfficeFact — `frontend/lib/features/government/screens/nearby_offices_screen.dart`
Type: Flutter/Dart class; module: government; parent: StatelessWidget.
Attributes:
- `icon: IconData` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:400`
- `text: String` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:401`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/government/screens/nearby_offices_screen.dart:403`

## OfficeFeedbackFormScreen — `frontend/lib/features/government/screens/office_feedback_form_screen.dart`
Type: Flutter/Dart class; module: government; parent: StatefulWidget.
Attributes:
- `office: GovernmentOfficeItem` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:7`
- `service: GovernmentServiceItem` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:8`
Methods:
- No application-defined methods extracted.

## _OfficeFeedbackFormScreenState — `frontend/lib/features/government/screens/office_feedback_form_screen.dart`
Type: Flutter/Dart class; module: government; parent: State.
Attributes:
- `_formKey: final` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:31`
- `_name: final` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:33`
- `_address: final` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:34`
- `_phone: final` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:35`
- `_website: final` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:36`
- `_services: final` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:37`
- `_location: final` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:38`
- `_accessibility: final` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:39`
- `_other: final` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:40`
- `_hours: Map<String, _DayHours>` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:41`
- `_visited: bool` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:44`
- `_saving: bool` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:46`
- `_available: String` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:47`
- `_locationCorrect: String` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:48`
- `_error: String?` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:49`
- `_summary: Map<String, dynamic>?` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:50`
- `_controllers: Iterable<TextEditingController> get` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:51`
- `summary: final` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:71`
- `row: final` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:93`
- `selected: final` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:94`
- `value: final` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:112`
- `opening: final` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:117`
- `closing: final` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:118`
- `openingHours: final` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:128`
- `hoursError: final` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:154`
- `return: unknown` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:157`
- `corrections: final` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:159`
- `return: unknown` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:165`
- `_saving: unknown` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:169`
- `_error: unknown` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:170`
- `summary: final` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:173`
- `maxLines: int` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:208`
- `value: final` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:260`
- `phone: final` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:396`
- `digits: final` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:398`
- `website: final` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:410`
- `uri: final` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:412`
Methods:
- `initState()` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:62`
- `_loadSummary()` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:68`
- `dispose()` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:80`
- `_time(TimeOfDay value)` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:88`
- `_pickTime(String day, {required bool opening})` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:91`
- `setState(()` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:101`
- `value(TextEditingController controller)` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:127`
- `_save()` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:151`
- `setState(()` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:168`
- `_answer(String label, String value, ValueChanged<String> change)` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:223`
- `_hoursEditor()` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:245`
- `_dayEditor(String day)` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:258`
- `build(BuildContext context)` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:316`

## _DayHours — `frontend/lib/features/government/screens/office_feedback_form_screen.dart`
Type: Flutter/Dart class; module: government; parent: none.
Attributes:
- `enabled: bool` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:471`
- `closed: bool` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:472`
- `open: TimeOfDay?` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:473`
- `close: TimeOfDay?` — `frontend/lib/features/government/screens/office_feedback_form_screen.dart:474`
Methods:
- No application-defined methods extracted.

## OfficeFeedbackScreen — `frontend/lib/features/government/screens/office_feedback_screen.dart`
Type: Flutter/Dart class; module: government; parent: StatefulWidget.
Attributes:
- `office: GovernmentOfficeItem` — `frontend/lib/features/government/screens/office_feedback_screen.dart:6`
- `service: GovernmentServiceItem` — `frontend/lib/features/government/screens/office_feedback_screen.dart:7`
Methods:
- No application-defined methods extracted.

## _OfficeFeedbackScreenState — `frontend/lib/features/government/screens/office_feedback_screen.dart`
Type: Flutter/Dart class; module: government; parent: State.
Attributes:
- `_comment: final` — `frontend/lib/features/government/screens/office_feedback_screen.dart:18`
- `_visited: bool` — `frontend/lib/features/government/screens/office_feedback_screen.dart:19`
- `_available: String` — `frontend/lib/features/government/screens/office_feedback_screen.dart:20`
- `_error: String?` — `frontend/lib/features/government/screens/office_feedback_screen.dart:21`
- `_summary: Map<String, dynamic>?` — `frontend/lib/features/government/screens/office_feedback_screen.dart:22`
- `summary: final` — `frontend/lib/features/government/screens/office_feedback_screen.dart:31`
- `_saving: unknown` — `frontend/lib/features/government/screens/office_feedback_screen.dart:53`
- `_error: unknown` — `frontend/lib/features/government/screens/office_feedback_screen.dart:54`
- `summary: final` — `frontend/lib/features/government/screens/office_feedback_screen.dart:57`
Methods:
- `initState()` — `frontend/lib/features/government/screens/office_feedback_screen.dart:23`
- `_load()` — `frontend/lib/features/government/screens/office_feedback_screen.dart:28`
- `dispose()` — `frontend/lib/features/government/screens/office_feedback_screen.dart:44`
- `_save()` — `frontend/lib/features/government/screens/office_feedback_screen.dart:50`
- `setState(()` — `frontend/lib/features/government/screens/office_feedback_screen.dart:52`
- `_answer(String label, String value, ValueChanged<String> change)` — `frontend/lib/features/government/screens/office_feedback_screen.dart:85`
- `build(BuildContext context)` — `frontend/lib/features/government/screens/office_feedback_screen.dart:104`

## ServiceDetailScreen — `frontend/lib/features/government/screens/service_detail_screen.dart`
Type: Flutter/Dart class; module: government; parent: StatefulWidget.
Attributes:
- `service: GovernmentServiceItem` — `frontend/lib/features/government/screens/service_detail_screen.dart:17`
Methods:
- No application-defined methods extracted.

## _ServiceDetailScreenState — `frontend/lib/features/government/screens/service_detail_screen.dart`
Type: Flutter/Dart class; module: government; parent: State.
Attributes:
- `_mapController: GovernmentMapController` — `frontend/lib/features/government/screens/service_detail_screen.dart:25`
- `_officesLoading: bool` — `frontend/lib/features/government/screens/service_detail_screen.dart:26`
- `_nearbyOffices: List<GovernmentOfficeItem>` — `frontend/lib/features/government/screens/service_detail_screen.dart:27`
- `_mapCenter: LatLng` — `frontend/lib/features/government/screens/service_detail_screen.dart:28`
- `_officesLoading: unknown` — `frontend/lib/features/government/screens/service_detail_screen.dart:51`
- `permission: unknown` — `frontend/lib/features/government/screens/service_detail_screen.dart:65`
- `position: final` — `frontend/lib/features/government/screens/service_detail_screen.dart:81`
- `_mapCenter: unknown` — `frontend/lib/features/government/screens/service_detail_screen.dart:83`
- `offices: final` — `frontend/lib/features/government/screens/service_detail_screen.dart:85`
- `uri: final` — `frontend/lib/features/government/screens/service_detail_screen.dart:128`
- `service: final` — `frontend/lib/features/government/screens/service_detail_screen.dart:141`
- `first: final` — `frontend/lib/features/government/screens/service_detail_screen.dart:454`
- `firstPoint: final` — `frontend/lib/features/government/screens/service_detail_screen.dart:456`
Methods:
- `initState()` — `frontend/lib/features/government/screens/service_detail_screen.dart:29`
- `dispose()` — `frontend/lib/features/government/screens/service_detail_screen.dart:54`
- `_currentPosition()` — `frontend/lib/features/government/screens/service_detail_screen.dart:60`
- `_loadNearbyOffices({bool recenterOnUser = false})` — `frontend/lib/features/government/screens/service_detail_screen.dart:77`
- `_openNearbyOffices()` — `frontend/lib/features/government/screens/service_detail_screen.dart:110`
- `_startApplication()` — `frontend/lib/features/government/screens/service_detail_screen.dart:119`
- `MaterialPageRoute(
      builder: (_)` — `frontend/lib/features/government/screens/service_detail_screen.dart:122`
- `_openOfficialLink()` — `frontend/lib/features/government/screens/service_detail_screen.dart:126`
- `build(BuildContext context)` — `frontend/lib/features/government/screens/service_detail_screen.dart:138`
- `_heroImage()` — `frontend/lib/features/government/screens/service_detail_screen.dart:289`
- `_actionButtons()` — `frontend/lib/features/government/screens/service_detail_screen.dart:325`
- `_overviewCard()` — `frontend/lib/features/government/screens/service_detail_screen.dart:349`
- `_feesAndProcessing()` — `frontend/lib/features/government/screens/service_detail_screen.dart:377`
- `_nearbyMap()` — `frontend/lib/features/government/screens/service_detail_screen.dart:414`

## _ServiceActionButton — `frontend/lib/features/government/screens/service_detail_screen.dart`
Type: Flutter/Dart class; module: government; parent: StatelessWidget.
Attributes:
- `icon: IconData` — `frontend/lib/features/government/screens/service_detail_screen.dart:534`
- `label: String` — `frontend/lib/features/government/screens/service_detail_screen.dart:535`
- `onTap: VoidCallback?` — `frontend/lib/features/government/screens/service_detail_screen.dart:536`
- `isPrimary: bool` — `frontend/lib/features/government/screens/service_detail_screen.dart:537`
- `isLoading: bool` — `frontend/lib/features/government/screens/service_detail_screen.dart:538`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/government/screens/service_detail_screen.dart:547`

## _DetailSection — `frontend/lib/features/government/screens/service_detail_screen.dart`
Type: Flutter/Dart class; module: government; parent: StatelessWidget.
Attributes:
- `title: String` — `frontend/lib/features/government/screens/service_detail_screen.dart:616`
- `icon: IconData` — `frontend/lib/features/government/screens/service_detail_screen.dart:617`
- `child: Widget` — `frontend/lib/features/government/screens/service_detail_screen.dart:618`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/government/screens/service_detail_screen.dart:624`

## _InformationRow — `frontend/lib/features/government/screens/service_detail_screen.dart`
Type: Flutter/Dart class; module: government; parent: StatelessWidget.
Attributes:
- `icon: IconData` — `frontend/lib/features/government/screens/service_detail_screen.dart:660`
- `label: String` — `frontend/lib/features/government/screens/service_detail_screen.dart:661`
- `value: String` — `frontend/lib/features/government/screens/service_detail_screen.dart:662`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/government/screens/service_detail_screen.dart:668`

## _WorkflowPreview — `frontend/lib/features/government/screens/service_detail_screen.dart`
Type: Flutter/Dart class; module: government; parent: StatelessWidget.
Attributes:
- `steps: List<String>` — `frontend/lib/features/government/screens/service_detail_screen.dart:703`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/government/screens/service_detail_screen.dart:705`

## GovernmentApiService — `frontend/lib/features/government/services/government_api_service.dart`
Type: Flutter/Dart class; module: government; parent: none.
Attributes:
- `response: final` — `frontend/lib/features/government/services/government_api_service.dart:13`
- `response: final` — `frontend/lib/features/government/services/government_api_service.dart:26`
- `headers: final` — `frontend/lib/features/government/services/government_api_service.dart:41`
- `token: final` — `frontend/lib/features/government/services/government_api_service.dart:43`
- `decoded: final` — `frontend/lib/features/government/services/government_api_service.dart:53`
- `query: final` — `frontend/lib/features/government/services/government_api_service.dart:66`
- `response: final` — `frontend/lib/features/government/services/government_api_service.dart:70`
- `data: final` — `frontend/lib/features/government/services/government_api_service.dart:76`
- `response: final` — `frontend/lib/features/government/services/government_api_service.dart:84`
- `response: final` — `frontend/lib/features/government/services/government_api_service.dart:97`
- `data: final` — `frontend/lib/features/government/services/government_api_service.dart:107`
- `response: final` — `frontend/lib/features/government/services/government_api_service.dart:117`
- `data: final` — `frontend/lib/features/government/services/government_api_service.dart:124`
- `response: final` — `frontend/lib/features/government/services/government_api_service.dart:137`
- `response: final` — `frontend/lib/features/government/services/government_api_service.dart:155`
- `response: final` — `frontend/lib/features/government/services/government_api_service.dart:173`
- `response: final` — `frontend/lib/features/government/services/government_api_service.dart:193`
- `data: final` — `frontend/lib/features/government/services/government_api_service.dart:199`
Methods:
- `_data(http.Response response)` — `frontend/lib/features/government/services/government_api_service.dart:51`
- `getService(String serviceId)` — `frontend/lib/features/government/services/government_api_service.dart:82`
- `askAssistant(
    String message,
  )` — `frontend/lib/features/government/services/government_api_service.dart:113`
- `submitApplication(String serviceId)` — `frontend/lib/features/government/services/government_api_service.dart:135`
- `getApplicationRequirements(
    String serviceId,
  )` — `frontend/lib/features/government/services/government_api_service.dart:151`
- `prepareApplication({
    required String serviceId,
    required List<String> documentIds,
    required String identityConsentId,
    required Map<String, dynamic> answers,
    String? officeId,
  })` — `frontend/lib/features/government/services/government_api_service.dart:165`

## GovernmentMapController — `frontend/lib/features/government/widgets/government_office_map.dart`
Type: Flutter/Dart class; module: government; parent: none.
Attributes:
- `center: LatLng` — `frontend/lib/features/government/widgets/government_office_map.dart:9`
- `zoom: double` — `frontend/lib/features/government/widgets/government_office_map.dart:10`
- `_state: _GovernmentOfficeMapState?` — `frontend/lib/features/government/widgets/government_office_map.dart:11`
- `center: unknown` — `frontend/lib/features/government/widgets/government_office_map.dart:14`
- `zoom: unknown` — `frontend/lib/features/government/widgets/government_office_map.dart:15`
Methods:
- `move(LatLng nextCenter, double nextZoom)` — `frontend/lib/features/government/widgets/government_office_map.dart:12`
- `dispose()` — `frontend/lib/features/government/widgets/government_office_map.dart:18`

## GovernmentOfficeMap — `frontend/lib/features/government/widgets/government_office_map.dart`
Type: Flutter/Dart class; module: government; parent: StatefulWidget.
Attributes:
- `controller: GovernmentMapController` — `frontend/lib/features/government/widgets/government_office_map.dart:23`
- `initialCenter: LatLng` — `frontend/lib/features/government/widgets/government_office_map.dart:24`
- `initialZoom: double` — `frontend/lib/features/government/widgets/government_office_map.dart:25`
- `userLocation: LatLng` — `frontend/lib/features/government/widgets/government_office_map.dart:26`
- `offices: List<GovernmentOfficeItem>` — `frontend/lib/features/government/widgets/government_office_map.dart:27`
- `onOfficeTap: ValueChanged<GovernmentOfficeItem>` — `frontend/lib/features/government/widgets/government_office_map.dart:28`
Methods:
- No application-defined methods extracted.

## _GovernmentOfficeMapState — `frontend/lib/features/government/widgets/government_office_map.dart`
Type: Flutter/Dart class; module: government; parent: State.
Attributes:
- `_mapController: MapController` — `frontend/lib/features/government/widgets/government_office_map.dart:45`
- `_ready: bool` — `frontend/lib/features/government/widgets/government_office_map.dart:46`
- `_ready: unknown` — `frontend/lib/features/government/widgets/government_office_map.dart:78`
Methods:
- `initState()` — `frontend/lib/features/government/widgets/government_office_map.dart:47`
- `dispose()` — `frontend/lib/features/government/widgets/government_office_map.dart:56`
- `_move(LatLng center, double zoom)` — `frontend/lib/features/government/widgets/government_office_map.dart:63`
- `build(BuildContext context)` — `frontend/lib/features/government/widgets/government_office_map.dart:68`

## GovernmentSectionCard — `frontend/lib/features/government/widgets/government_widgets.dart`
Type: Flutter/Dart class; module: government; parent: StatelessWidget.
Attributes:
- `child: Widget` — `frontend/lib/features/government/widgets/government_widgets.dart:46`
- `padding: EdgeInsetsGeometry` — `frontend/lib/features/government/widgets/government_widgets.dart:47`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/government/widgets/government_widgets.dart:54`

## GovernmentServiceCard — `frontend/lib/features/government/widgets/government_widgets.dart`
Type: Flutter/Dart class; module: government; parent: StatelessWidget.
Attributes:
- `service: GovernmentServiceItem` — `frontend/lib/features/government/widgets/government_widgets.dart:78`
- `onTap: VoidCallback` — `frontend/lib/features/government/widgets/government_widgets.dart:79`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/government/widgets/government_widgets.dart:86`

## GovernmentBulletList — `frontend/lib/features/government/widgets/government_widgets.dart`
Type: Flutter/Dart class; module: government; parent: StatelessWidget.
Attributes:
- `values: List<String>` — `frontend/lib/features/government/widgets/government_widgets.dart:163`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/government/widgets/government_widgets.dart:166`

## HealthAssistantScreen — `frontend/lib/features/health/screens/health_assistant_screen.dart`
Type: Flutter/Dart class; module: health; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _HealthAssistantScreenState — `frontend/lib/features/health/screens/health_assistant_screen.dart`
Type: Flutter/Dart class; module: health; parent: State.
Attributes:
- `_question: final` — `frontend/lib/features/health/screens/health_assistant_screen.dart:13`
- `_busy: bool` — `frontend/lib/features/health/screens/health_assistant_screen.dart:14`
- `_error: String?` — `frontend/lib/features/health/screens/health_assistant_screen.dart:15`
- `_response: Map<String, dynamic>?` — `frontend/lib/features/health/screens/health_assistant_screen.dart:16`
- `_busy: unknown` — `frontend/lib/features/health/screens/health_assistant_screen.dart:27`
- `_error: unknown` — `frontend/lib/features/health/screens/health_assistant_screen.dart:28`
- `_response: unknown` — `frontend/lib/features/health/screens/health_assistant_screen.dart:29`
- `result: final` — `frontend/lib/features/health/screens/health_assistant_screen.dart:32`
- `sources: final` — `frontend/lib/features/health/screens/health_assistant_screen.dart:47`
Methods:
- `dispose()` — `frontend/lib/features/health/screens/health_assistant_screen.dart:17`
- `_ask()` — `frontend/lib/features/health/screens/health_assistant_screen.dart:22`
- `setState(()` — `frontend/lib/features/health/screens/health_assistant_screen.dart:26`
- `build(BuildContext context)` — `frontend/lib/features/health/screens/health_assistant_screen.dart:44`

## HealthFacilityDetailScreen — `frontend/lib/features/health/screens/health_facility_detail_screen.dart`
Type: Flutter/Dart class; module: health; parent: StatefulWidget.
Attributes:
- `facility: HealthFacility` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:16`
- `userPosition: Position?` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:17`
Methods:
- No application-defined methods extracted.

## _HealthFacilityDetailScreenState — `frontend/lib/features/health/screens/health_facility_detail_screen.dart`
Type: Flutter/Dart class; module: health; parent: State.
Attributes:
- `_map: final` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:36`
- `_positionStream: StreamSubscription<Position>?` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:37`
- `_facility: HealthFacility` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:38`
- `_user: Position?` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:40`
- `_refreshing: bool` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:41`
- `_mapReady: bool` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:43`
- `_locationNote: String?` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:44`
- `_facility: unknown` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:49`
- `_user: unknown` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:50`
- `position: final` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:65`
- `_user: unknown` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:70`
- `_locationNote: unknown` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:71`
- `_user: unknown` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:84`
- `_locationNote: unknown` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:85`
- `_locationNote: unknown` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:102`
- `fresh: final` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:113`
- `opened: final` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:146`
- `return: unknown` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:152`
- `valid: final` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:160`
- `scheme: unknown` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:165`
- `return: unknown` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:169`
- `selected: String?` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:171`
- `selected: unknown` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:174`
- `selected: unknown` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:176`
- `scheme: unknown` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:180`
- `uri: final` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:197`
- `scheme: unknown` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:207`
- `website: final` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:231`
- `uri: final` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:233`
- `facilityPoint: final` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:249`
- `return: unknown` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:254`
- `points: final` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:256`
- `query: final` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:269`
- `destination: final` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:281`
- `facility: final` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:297`
- `title: final` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:298`
- `theme: final` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:299`
- `website: final` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:300`
- `canCall: final` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:301`
- `canEmail: final` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:304`
- `_mapReady: unknown` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:582`
Methods:
- `initState()` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:45`
- `dispose()` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:55`
- `_locate()` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:62`
- `_refresh({bool silent = false})` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:108`
- `setState(()` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:110`
- `_message(String text)` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:133`
- `_launch(Uri uri)` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:139`
- `_open(Uri uri)` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:143`
- `_contact(List<String> values, String scheme)` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:158`
- `_recenter()` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:246`
- `_googleMap()` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:267`
- `_directions()` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:279`
- `build(BuildContext context)` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:294`
- `_buildMap()` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:570`
- `_row(String label, String value, IconData icon)` — `frontend/lib/features/health/screens/health_facility_detail_screen.dart:641`

## HealthHomeScreen — `frontend/lib/features/health/screens/health_home_screen.dart`
Type: Flutter/Dart class; module: health; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _HealthHomeScreenState — `frontend/lib/features/health/screens/health_home_screen.dart`
Type: Flutter/Dart class; module: health; parent: State.
Attributes:
- `_search: final` — `frontend/lib/features/health/screens/health_home_screen.dart:18`
- `isClinic: final` — `frontend/lib/features/health/screens/health_home_screen.dart:26`
- `isAll: final` — `frontend/lib/features/health/screens/health_home_screen.dart:27`
- `query: final` — `frontend/lib/features/health/screens/health_home_screen.dart:94`
- `return: unknown` — `frontend/lib/features/health/screens/health_home_screen.dart:99`
- `dark: final` — `frontend/lib/features/health/screens/health_home_screen.dart:107`
- `foreground: final` — `frontend/lib/features/health/screens/health_home_screen.dart:108`
Methods:
- `dispose()` — `frontend/lib/features/health/screens/health_home_screen.dart:19`
- `_open(String category, {String search = ''})` — `frontend/lib/features/health/screens/health_home_screen.dart:24`
- `_medicines()` — `frontend/lib/features/health/screens/health_home_screen.dart:56`
- `_assistant()` — `frontend/lib/features/health/screens/health_home_screen.dart:74`
- `_runSearch()` — `frontend/lib/features/health/screens/health_home_screen.dart:92`
- `build(BuildContext context)` — `frontend/lib/features/health/screens/health_home_screen.dart:104`

## _CareCard — `frontend/lib/features/health/screens/health_home_screen.dart`
Type: Flutter/Dart class; module: health; parent: StatelessWidget.
Attributes:
- `subtitle: String title,` — `frontend/lib/features/health/screens/health_home_screen.dart:380`
- `icon: IconData` — `frontend/lib/features/health/screens/health_home_screen.dart:381`
- `onTap: VoidCallback` — `frontend/lib/features/health/screens/health_home_screen.dart:382`
- `dark: final` — `frontend/lib/features/health/screens/health_home_screen.dart:391`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/health/screens/health_home_screen.dart:389`

## _MedicineFinder — `frontend/lib/features/health/screens/health_home_screen.dart`
Type: Flutter/Dart class; module: health; parent: StatelessWidget.
Attributes:
- `onTap: VoidCallback` — `frontend/lib/features/health/screens/health_home_screen.dart:460`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/health/screens/health_home_screen.dart:462`

## HealthScreen — `frontend/lib/features/health/screens/health_screen.dart`
Type: Flutter/Dart class; module: health; parent: StatefulWidget.
Attributes:
- `category: String` — `frontend/lib/features/health/screens/health_screen.dart:11`
- `initialSearch: String` — `frontend/lib/features/health/screens/health_screen.dart:12`
Methods:
- No application-defined methods extracted.

## _HealthScreenState — `frontend/lib/features/health/screens/health_screen.dart`
Type: Flutter/Dart class; module: health; parent: State.
Attributes:
- `_search: TextEditingController` — `frontend/lib/features/health/screens/health_screen.dart:25`
- `_facilities: List<HealthFacility>` — `frontend/lib/features/health/screens/health_screen.dart:26`
- `_position: Position?` — `frontend/lib/features/health/screens/health_screen.dart:28`
- `_error: String?` — `frontend/lib/features/health/screens/health_screen.dart:29`
- `_city: String?` — `frontend/lib/features/health/screens/health_screen.dart:30`
- `_locationNote: String?` — `frontend/lib/features/health/screens/health_screen.dart:31`
- `_loading: bool` — `frontend/lib/features/health/screens/health_screen.dart:32`
- `_locating: bool` — `frontend/lib/features/health/screens/health_screen.dart:34`
- `_sortDistance: bool` — `frontend/lib/features/health/screens/health_screen.dart:35`
- `_search: unknown` — `frontend/lib/features/health/screens/health_screen.dart:45`
- `_loading: unknown` — `frontend/lib/features/health/screens/health_screen.dart:58`
- `_error: unknown` — `frontend/lib/features/health/screens/health_screen.dart:59`
- `categories: final` — `frontend/lib/features/health/screens/health_screen.dart:63`
- `lists: final` — `frontend/lib/features/health/screens/health_screen.dart:66`
- `_facilities: unknown` — `frontend/lib/features/health/screens/health_screen.dart:77`
- `_loading: unknown` — `frontend/lib/features/health/screens/health_screen.dart:78`
- `_city: unknown` — `frontend/lib/features/health/screens/health_screen.dart:82`
- `_loading: unknown` — `frontend/lib/features/health/screens/health_screen.dart:89`
- `_error: unknown` — `frontend/lib/features/health/screens/health_screen.dart:90`
- `_locating: unknown` — `frontend/lib/features/health/screens/health_screen.dart:97`
- `_locationNote: unknown` — `frontend/lib/features/health/screens/health_screen.dart:98`
- `position: final` — `frontend/lib/features/health/screens/health_screen.dart:102`
- `_position: unknown` — `frontend/lib/features/health/screens/health_screen.dart:106`
- `_sortDistance: unknown` — `frontend/lib/features/health/screens/health_screen.dart:107`
- `_locationNote: unknown` — `frontend/lib/features/health/screens/health_screen.dart:113`
- `1000: unknown` — `frontend/lib/features/health/screens/health_screen.dart:132`
- `query: final` — `frontend/lib/features/health/screens/health_screen.dart:137`
- `visible: final` — `frontend/lib/features/health/screens/health_screen.dart:138`
- `matchesCity: final` — `frontend/lib/features/health/screens/health_screen.dart:140`
- `text: final` — `frontend/lib/features/health/screens/health_screen.dart:141`
- `aDistance: final` — `frontend/lib/features/health/screens/health_screen.dart:155`
- `bDistance: final` — `frontend/lib/features/health/screens/health_screen.dart:156`
- `cities: final` — `frontend/lib/features/health/screens/health_screen.dart:167`
- `distanceAvailable: final` — `frontend/lib/features/health/screens/health_screen.dart:175`
- `_city: unknown` — `frontend/lib/features/health/screens/health_screen.dart:250`
- `_sortDistance: unknown` — `frontend/lib/features/health/screens/health_screen.dart:289`
- `distance: final` — `frontend/lib/features/health/screens/health_screen.dart:339`
Methods:
- `initState()` — `frontend/lib/features/health/screens/health_screen.dart:41`
- `dispose()` — `frontend/lib/features/health/screens/health_screen.dart:49`
- `_load()` — `frontend/lib/features/health/screens/health_screen.dart:55`
- `setState(()` — `frontend/lib/features/health/screens/health_screen.dart:57`
- `_locate()` — `frontend/lib/features/health/screens/health_screen.dart:94`
- `setState(()` — `frontend/lib/features/health/screens/health_screen.dart:96`
- `build(BuildContext context)` — `frontend/lib/features/health/screens/health_screen.dart:134`
- `_card(HealthFacility facility, int rank)` — `frontend/lib/features/health/screens/health_screen.dart:337`

## MedicineBarcodeScannerScreen — `frontend/lib/features/health/screens/medicine_barcode_scanner_screen.dart`
Type: Flutter/Dart class; module: health; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _MedicineBarcodeScannerScreenState — `frontend/lib/features/health/screens/medicine_barcode_scanner_screen.dart`
Type: Flutter/Dart class; module: health; parent: State.
Attributes:
- `_controller: MobileScannerController` — `frontend/lib/features/health/screens/medicine_barcode_scanner_screen.dart:14`
- `_barcodeDetected: bool` — `frontend/lib/features/health/screens/medicine_barcode_scanner_screen.dart:16`
- `barcodes: final List<Barcode>` — `frontend/lib/features/health/screens/medicine_barcode_scanner_screen.dart:21`
- `value: final String?` — `frontend/lib/features/health/screens/medicine_barcode_scanner_screen.dart:25`
- `_barcodeDetected: unknown` — `frontend/lib/features/health/screens/medicine_barcode_scanner_screen.dart:29`
Methods:
- `_handleBarcode(BarcodeCapture capture)` — `frontend/lib/features/health/screens/medicine_barcode_scanner_screen.dart:18`
- `dispose()` — `frontend/lib/features/health/screens/medicine_barcode_scanner_screen.dart:35`
- `build(BuildContext context)` — `frontend/lib/features/health/screens/medicine_barcode_scanner_screen.dart:41`

## MedicineScreen — `frontend/lib/features/health/screens/medicine_screen.dart`
Type: Flutter/Dart class; module: health; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _MedicineScreenState — `frontend/lib/features/health/screens/medicine_screen.dart`
Type: Flutter/Dart class; module: health; parent: State.
Attributes:
- `_searchController: TextEditingController` — `frontend/lib/features/health/screens/medicine_screen.dart:21`
- `_medicines: List<Medicine>` — `frontend/lib/features/health/screens/medicine_screen.dart:22`
- `_loading: bool` — `frontend/lib/features/health/screens/medicine_screen.dart:24`
- `_searched: bool` — `frontend/lib/features/health/screens/medicine_screen.dart:26`
- `_error: String` — `frontend/lib/features/health/screens/medicine_screen.dart:27`
- `_lastSearch: String` — `frontend/lib/features/health/screens/medicine_screen.dart:28`
- `query: final` — `frontend/lib/features/health/screens/medicine_screen.dart:41`
- `return: unknown` — `frontend/lib/features/health/screens/medicine_screen.dart:47`
- `_loading: unknown` — `frontend/lib/features/health/screens/medicine_screen.dart:53`
- `_searched: unknown` — `frontend/lib/features/health/screens/medicine_screen.dart:54`
- `_error: unknown` — `frontend/lib/features/health/screens/medicine_screen.dart:55`
- `_lastSearch: unknown` — `frontend/lib/features/health/screens/medicine_screen.dart:56`
- `_medicines: unknown` — `frontend/lib/features/health/screens/medicine_screen.dart:57`
- `medicines: final` — `frontend/lib/features/health/screens/medicine_screen.dart:61`
- `_medicines: unknown` — `frontend/lib/features/health/screens/medicine_screen.dart:66`
- `_error: unknown` — `frontend/lib/features/health/screens/medicine_screen.dart:72`
- `_loading: unknown` — `frontend/lib/features/health/screens/medicine_screen.dart:77`
- `barcode: final` — `frontend/lib/features/health/screens/medicine_screen.dart:88`
- `return: unknown` — `frontend/lib/features/health/screens/medicine_screen.dart:93`
- `scannedBarcode: final` — `frontend/lib/features/health/screens/medicine_screen.dart:95`
- `_loading: unknown` — `frontend/lib/features/health/screens/medicine_screen.dart:99`
- `_searched: unknown` — `frontend/lib/features/health/screens/medicine_screen.dart:100`
- `_error: unknown` — `frontend/lib/features/health/screens/medicine_screen.dart:101`
- `_medicines: unknown` — `frontend/lib/features/health/screens/medicine_screen.dart:102`
- `_lastSearch: unknown` — `frontend/lib/features/health/screens/medicine_screen.dart:103`
- `medicine: final` — `frontend/lib/features/health/screens/medicine_screen.dart:107`
- `_loading: unknown` — `frontend/lib/features/health/screens/medicine_screen.dart:114`
- `message: final` — `frontend/lib/features/health/screens/medicine_screen.dart:124`
- `_loading: unknown` — `frontend/lib/features/health/screens/medicine_screen.dart:128`
- `_error: unknown` — `frontend/lib/features/health/screens/medicine_screen.dart:129`
- `summary: final` — `frontend/lib/features/health/screens/medicine_screen.dart:269`
- `maxHeight: final` — `frontend/lib/features/health/screens/medicine_screen.dart:278`
- `review: final` — `frontend/lib/features/health/screens/medicine_screen.dart:355`
- `authProvider: final` — `frontend/lib/features/health/screens/medicine_screen.dart:429`
- `user: final` — `frontend/lib/features/health/screens/medicine_screen.dart:430`
- `return: unknown` — `frontend/lib/features/health/screens/medicine_screen.dart:436`
- `feedbackController: final` — `frontend/lib/features/health/screens/medicine_screen.dart:438`
- `selectedRating: int` — `frontend/lib/features/health/screens/medicine_screen.dart:440`
- `submitting: bool` — `frontend/lib/features/health/screens/medicine_screen.dart:442`
- `selectedRating: unknown` — `frontend/lib/features/health/screens/medicine_screen.dart:496`
- `feedback: final` — `frontend/lib/features/health/screens/medicine_screen.dart:537`
- `return: unknown` — `frontend/lib/features/health/screens/medicine_screen.dart:548`
- `submitting: unknown` — `frontend/lib/features/health/screens/medicine_screen.dart:552`
- `return: unknown` — `frontend/lib/features/health/screens/medicine_screen.dart:564`
- `return: unknown` — `frontend/lib/features/health/screens/medicine_screen.dart:570`
- `return: unknown` — `frontend/lib/features/health/screens/medicine_screen.dart:593`
- `submitting: unknown` — `frontend/lib/features/health/screens/medicine_screen.dart:597`
- `medicines: final` — `frontend/lib/features/health/screens/medicine_screen.dart:649`
- `item: final` — `frontend/lib/features/health/screens/medicine_screen.dart:697`
- `displayValue: final` — `frontend/lib/features/health/screens/medicine_screen.dart:775`
- `theme: final` — `frontend/lib/features/health/screens/medicine_screen.dart:803`
- `isDark: final` — `frontend/lib/features/health/screens/medicine_screen.dart:804`
Methods:
- `dispose()` — `frontend/lib/features/health/screens/medicine_screen.dart:29`
- `_searchMedicines()` — `frontend/lib/features/health/screens/medicine_screen.dart:39`
- `setState(()` — `frontend/lib/features/health/screens/medicine_screen.dart:52`
- `_scanBarcode()` — `frontend/lib/features/health/screens/medicine_screen.dart:86`
- `setState(()` — `frontend/lib/features/health/screens/medicine_screen.dart:98`
- `_showMedicineDetails(Medicine medicine)` — `frontend/lib/features/health/screens/medicine_screen.dart:146`
- `showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext)` — `frontend/lib/features/health/screens/medicine_screen.dart:148`
- `_showMedicineReviews(Medicine medicine)` — `frontend/lib/features/health/screens/medicine_screen.dart:266`
- `_writeMedicineFeedback(Medicine medicine)` — `frontend/lib/features/health/screens/medicine_screen.dart:427`
- `_showBestRatedMedicines()` — `frontend/lib/features/health/screens/medicine_screen.dart:646`
- `_detailRow(String label, String value)` — `frontend/lib/features/health/screens/medicine_screen.dart:773`
- `build(BuildContext context)` — `frontend/lib/features/health/screens/medicine_screen.dart:800`
- `_buildHeader(ThemeData theme, bool isDark)` — `frontend/lib/features/health/screens/medicine_screen.dart:920`
- `_buildSearchBox(ThemeData theme, bool isDark)` — `frontend/lib/features/health/screens/medicine_screen.dart:987`
- `_buildOrDivider(bool isDark)` — `frontend/lib/features/health/screens/medicine_screen.dart:1013`
- `_buildBarcodeButton()` — `frontend/lib/features/health/screens/medicine_screen.dart:1041`
- `_buildResults(ThemeData theme, bool isDark)` — `frontend/lib/features/health/screens/medicine_screen.dart:1066`
- `_medicineCard(Medicine medicine, ThemeData theme, bool isDark)` — `frontend/lib/features/health/screens/medicine_screen.dart:1090`
- `_chip(IconData icon, String text)` — `frontend/lib/features/health/screens/medicine_screen.dart:1203`
- `_buildMessage({
    required IconData icon,
    required String title,
    required String message,
    required bool isDark,
  })` — `frontend/lib/features/health/screens/medicine_screen.dart:1224`

## HealthFacility — `frontend/lib/features/health/services/health_service.dart`
Type: Flutter/Dart class; module: health; parent: none.
Attributes:
- `id: String` — `frontend/lib/features/health/services/health_service.dart:11`
- `imageUrl: String` — `frontend/lib/features/health/services/health_service.dart:12`
- `imageSourceUrl: String` — `frontend/lib/features/health/services/health_service.dart:13`
- `facilityId: String` — `frontend/lib/features/health/services/health_service.dart:14`
- `category: String` — `frontend/lib/features/health/services/health_service.dart:15`
- `name: String` — `frontend/lib/features/health/services/health_service.dart:16`
- `city: String` — `frontend/lib/features/health/services/health_service.dart:17`
- `address: String` — `frontend/lib/features/health/services/health_service.dart:18`
- `website: String` — `frontend/lib/features/health/services/health_service.dart:19`
- `description: String` — `frontend/lib/features/health/services/health_service.dart:20`
- `openingHours: String` — `frontend/lib/features/health/services/health_service.dart:21`
- `phones: List<String>` — `frontend/lib/features/health/services/health_service.dart:22`
- `emails: List<String>` — `frontend/lib/features/health/services/health_service.dart:23`
- `departments: List<String>` — `frontend/lib/features/health/services/health_service.dart:24`
- `services: List<String>` — `frontend/lib/features/health/services/health_service.dart:25`
- `sourceUrls: List<String>` — `frontend/lib/features/health/services/health_service.dart:26`
- `latitude: double?` — `frontend/lib/features/health/services/health_service.dart:27`
- `longitude: double?` — `frontend/lib/features/health/services/health_service.dart:28`
- `locationSourceUrl: String` — `frontend/lib/features/health/services/health_service.dart:29`
- `lastCrawledAt: DateTime?` — `frontend/lib/features/health/services/health_service.dart:30`
- `hasLocation: bool get` — `frontend/lib/features/health/services/health_service.dart:89`
- `hasPhone: bool get` — `frontend/lib/features/health/services/health_service.dart:99`
- `hasEmail: bool get` — `frontend/lib/features/health/services/health_service.dart:101`
- `hasDepartments: bool get` — `frontend/lib/features/health/services/health_service.dart:102`
- `hasServices: bool get` — `frontend/lib/features/health/services/health_service.dart:103`
Methods:
- No application-defined methods extracted.

## Medicine — `frontend/lib/features/health/services/health_service.dart`
Type: Flutter/Dart class; module: health; parent: none.
Attributes:
- `id: String` — `frontend/lib/features/health/services/health_service.dart:111`
- `imageUrl: String` — `frontend/lib/features/health/services/health_service.dart:112`
- `imageSourceUrl: String` — `frontend/lib/features/health/services/health_service.dart:113`
- `formula: String` — `frontend/lib/features/health/services/health_service.dart:114`
- `productName: String` — `frontend/lib/features/health/services/health_service.dart:115`
- `registrationNumber: String` — `frontend/lib/features/health/services/health_service.dart:116`
- `manufacturer: String` — `frontend/lib/features/health/services/health_service.dart:117`
- `category: String` — `frontend/lib/features/health/services/health_service.dart:118`
- `packSize: String` — `frontend/lib/features/health/services/health_service.dart:119`
- `price: double?` — `frontend/lib/features/health/services/health_service.dart:120`
- `priceText: String` — `frontend/lib/features/health/services/health_service.dart:121`
- `effectiveFrom: String` — `frontend/lib/features/health/services/health_service.dart:122`
- `source: String` — `frontend/lib/features/health/services/health_service.dart:123`
- `sourceUrl: String` — `frontend/lib/features/health/services/health_service.dart:124`
- `barcode: String?` — `frontend/lib/features/health/services/health_service.dart:125`
- `crawledAt: DateTime?` — `frontend/lib/features/health/services/health_service.dart:126`
- `parsedPrice: double?` — `frontend/lib/features/health/services/health_service.dart:148`
- `rawPrice: final` — `frontend/lib/features/health/services/health_service.dart:149`
- `parsedPrice: unknown` — `frontend/lib/features/health/services/health_service.dart:153`
- `parsedPrice: unknown` — `frontend/lib/features/health/services/health_service.dart:155`
- `hasBarcode: bool get` — `frontend/lib/features/health/services/health_service.dart:181`
Methods:
- No application-defined methods extracted.

## MedicineReview — `frontend/lib/features/health/services/health_service.dart`
Type: Flutter/Dart class; module: health; parent: none.
Attributes:
- `id: String` — `frontend/lib/features/health/services/health_service.dart:191`
- `imageUrl: String` — `frontend/lib/features/health/services/health_service.dart:192`
- `imageSourceUrl: String` — `frontend/lib/features/health/services/health_service.dart:193`
- `userId: String` — `frontend/lib/features/health/services/health_service.dart:194`
- `rating: int` — `frontend/lib/features/health/services/health_service.dart:195`
- `feedback: String` — `frontend/lib/features/health/services/health_service.dart:196`
- `createdAt: DateTime?` — `frontend/lib/features/health/services/health_service.dart:197`
- `updatedAt: DateTime?` — `frontend/lib/features/health/services/health_service.dart:198`
- `rawRating: final` — `frontend/lib/features/health/services/health_service.dart:212`
- `parsedRating: int` — `frontend/lib/features/health/services/health_service.dart:213`
- `parsedRating: unknown` — `frontend/lib/features/health/services/health_service.dart:217`
- `parsedRating: unknown` — `frontend/lib/features/health/services/health_service.dart:219`
Methods:
- No application-defined methods extracted.

## MedicineFeedbackSummary — `frontend/lib/features/health/services/health_service.dart`
Type: Flutter/Dart class; module: health; parent: none.
Attributes:
- `medicine: Medicine` — `frontend/lib/features/health/services/health_service.dart:244`
- `averageRating: double` — `frontend/lib/features/health/services/health_service.dart:245`
- `reviewCount: int` — `frontend/lib/features/health/services/health_service.dart:246`
- `reviews: List<MedicineReview>` — `frontend/lib/features/health/services/health_service.dart:247`
- `medicineJson: final` — `frontend/lib/features/health/services/health_service.dart:257`
- `rawAverageRating: final` — `frontend/lib/features/health/services/health_service.dart:258`
- `rawReviewCount: final` — `frontend/lib/features/health/services/health_service.dart:260`
- `averageRating: double` — `frontend/lib/features/health/services/health_service.dart:261`
- `averageRating: unknown` — `frontend/lib/features/health/services/health_service.dart:265`
- `averageRating: unknown` — `frontend/lib/features/health/services/health_service.dart:267`
- `reviewCount: int` — `frontend/lib/features/health/services/health_service.dart:269`
- `reviewCount: unknown` — `frontend/lib/features/health/services/health_service.dart:273`
- `reviewCount: unknown` — `frontend/lib/features/health/services/health_service.dart:275`
- `rawReviews: final` — `frontend/lib/features/health/services/health_service.dart:277`
Methods:
- No application-defined methods extracted.

## BestRatedMedicine — `frontend/lib/features/health/services/health_service.dart`
Type: Flutter/Dart class; module: health; parent: none.
Attributes:
- `medicine: Medicine` — `frontend/lib/features/health/services/health_service.dart:306`
- `averageRating: double` — `frontend/lib/features/health/services/health_service.dart:307`
- `reviewCount: int` — `frontend/lib/features/health/services/health_service.dart:308`
- `rawRating: final` — `frontend/lib/features/health/services/health_service.dart:317`
- `rawCount: final` — `frontend/lib/features/health/services/health_service.dart:318`
- `averageRating: double` — `frontend/lib/features/health/services/health_service.dart:319`
- `averageRating: unknown` — `frontend/lib/features/health/services/health_service.dart:323`
- `averageRating: unknown` — `frontend/lib/features/health/services/health_service.dart:325`
- `reviewCount: int` — `frontend/lib/features/health/services/health_service.dart:327`
- `reviewCount: unknown` — `frontend/lib/features/health/services/health_service.dart:331`
- `reviewCount: unknown` — `frontend/lib/features/health/services/health_service.dart:333`
Methods:
- No application-defined methods extracted.

## HealthService — `frontend/lib/features/health/services/health_service.dart`
Type: Flutter/Dart class; module: health; parent: none.
Attributes:
- `response: final` — `frontend/lib/features/health/services/health_service.dart:354`
- `body: dynamic` — `frontend/lib/features/health/services/health_service.dart:357`
- `body: unknown` — `frontend/lib/features/health/services/health_service.dart:361`
- `message: final` — `frontend/lib/features/health/services/health_service.dart:367`
- `response: final` — `frontend/lib/features/health/services/health_service.dart:380`
- `body: dynamic` — `frontend/lib/features/health/services/health_service.dart:387`
- `body: unknown` — `frontend/lib/features/health/services/health_service.dart:391`
- `message: final` — `frontend/lib/features/health/services/health_service.dart:397`
- `uri: final` — `frontend/lib/features/health/services/health_service.dart:412`
- `body: final` — `frontend/lib/features/health/services/health_service.dart:415`
- `data: final` — `frontend/lib/features/health/services/health_service.dart:417`
- `uri: final` — `frontend/lib/features/health/services/health_service.dart:439`
- `body: final` — `frontend/lib/features/health/services/health_service.dart:443`
- `data: final` — `frontend/lib/features/health/services/health_service.dart:445`
- `body: final` — `frontend/lib/features/health/services/health_service.dart:460`
- `search: final` — `frontend/lib/features/health/services/health_service.dart:471`
- `uri: final` — `frontend/lib/features/health/services/health_service.dart:476`
- `body: final` — `frontend/lib/features/health/services/health_service.dart:480`
- `data: final` — `frontend/lib/features/health/services/health_service.dart:482`
- `value: final` — `frontend/lib/features/health/services/health_service.dart:500`
- `uri: final` — `frontend/lib/features/health/services/health_service.dart:505`
- `body: final` — `frontend/lib/features/health/services/health_service.dart:510`
- `data: final` — `frontend/lib/features/health/services/health_service.dart:512`
- `id: final` — `frontend/lib/features/health/services/health_service.dart:529`
- `uri: final` — `frontend/lib/features/health/services/health_service.dart:534`
- `body: final` — `frontend/lib/features/health/services/health_service.dart:539`
- `id: final` — `frontend/lib/features/health/services/health_service.dart:559`
- `user: final` — `frontend/lib/features/health/services/health_service.dart:560`
- `review: final` — `frontend/lib/features/health/services/health_service.dart:561`
- `uri: final` — `frontend/lib/features/health/services/health_service.dart:578`
- `uri: final` — `frontend/lib/features/health/services/health_service.dart:594`
- `body: final` — `frontend/lib/features/health/services/health_service.dart:595`
- `data: final` — `frontend/lib/features/health/services/health_service.dart:597`
Methods:
- `_get(Uri uri)` — `frontend/lib/features/health/services/health_service.dart:352`
- `_post(Uri uri, Map<String, dynamic> data)` — `frontend/lib/features/health/services/health_service.dart:378`
- `fetchFacilityById(String facilityId)` — `frontend/lib/features/health/services/health_service.dart:437`
- `fetchMedicineByBarcode(String barcode)` — `frontend/lib/features/health/services/health_service.dart:498`
- `fetchMedicineFeedback(
    String medicineId,
  )` — `frontend/lib/features/health/services/health_service.dart:525`
- `submitMedicineFeedback({
    required String medicineId,
    required String userId,
    required int rating,
    required String feedback,
  })` — `frontend/lib/features/health/services/health_service.dart:552`

## HealthImage — `frontend/lib/features/health/widgets/health_image.dart`
Type: Flutter/Dart class; module: health; parent: StatelessWidget.
Attributes:
- `url: String` — `frontend/lib/features/health/widgets/health_image.dart:27`
- `illustrationAsset: String?` — `frontend/lib/features/health/widgets/health_image.dart:28`
- `fit: BoxFit` — `frontend/lib/features/health/widgets/health_image.dart:29`
- `label: String` — `frontend/lib/features/health/widgets/health_image.dart:30`
- `fallback: IconData` — `frontend/lib/features/health/widgets/health_image.dart:31`
- `iconPlaceholder: final` — `frontend/lib/features/health/widgets/health_image.dart:42`
- `placeholder: final` — `frontend/lib/features/health/widgets/health_image.dart:48`
- `uri: final` — `frontend/lib/features/health/widgets/health_image.dart:71`
- `progress: unknown` — `frontend/lib/features/health/widgets/health_image.dart:85`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/health/widgets/health_image.dart:40`

## HealthBanner — `frontend/lib/features/health/widgets/health_ui.dart`
Type: Flutter/Dart class; module: health; parent: StatelessWidget.
Attributes:
- `label: String` — `frontend/lib/features/health/widgets/health_ui.dart:31`
- `title: String` — `frontend/lib/features/health/widgets/health_ui.dart:32`
- `subtitle: String` — `frontend/lib/features/health/widgets/health_ui.dart:33`
- `text: final` — `frontend/lib/features/health/widgets/health_ui.dart:44`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/health/widgets/health_ui.dart:41`

## HealthPanel — `frontend/lib/features/health/widgets/health_ui.dart`
Type: Flutter/Dart class; module: health; parent: StatelessWidget.
Attributes:
- `title: String` — `frontend/lib/features/health/widgets/health_ui.dart:104`
- `icon: IconData` — `frontend/lib/features/health/widgets/health_ui.dart:105`
- `children: List<Widget>` — `frontend/lib/features/health/widgets/health_ui.dart:106`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/health/widgets/health_ui.dart:114`

## AzanTimesScreen — `frontend/lib/features/islamic/screens/azan_times_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _AzanTimesScreenState — `frontend/lib/features/islamic/screens/azan_times_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: State.
Attributes:
- `primaryGreen: Color` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:15`
- `darkGreen: Color` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:16`
- `lightGreen: Color` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:17`
- `borderGreen: Color` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:18`
- `textDark: Color` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:19`
- `textGrey: Color` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:20`
- `apiGatewayUrl: String` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:25`
- `_isLoading: bool` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:29`
- `_errorMessage: String?` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:31`
- `_prayerTimes: Map<String, String>` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:32`
- `_timer: Timer?` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:34`
- `_now: DateTime` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:36`
- `_nextPrayerName: String` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:37`
- `_nextPrayerTime: DateTime?` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:39`
- `_timer: unknown` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:46`
- `_now: unknown` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:51`
- `_isLoading: unknown` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:66`
- `_errorMessage: unknown` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:67`
- `now: final` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:69`
- `uri: final` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:71`
- `response: final` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:75`
- `decoded: final` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:81`
- `data: Map<String, dynamic>` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:83`
- `data: unknown` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:88`
- `data: unknown` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:90`
- `loadedTimes: final` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:94`
- `_prayerTimes: unknown` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:107`
- `_isLoading: unknown` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:108`
- `_now: unknown` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:109`
- `_isLoading: unknown` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:116`
- `_errorMessage: unknown` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:117`
- `value: final` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:124`
- `match: final` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:136`
- `hour: final` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:140`
- `minute: final` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:142`
- `date: final` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:145`
- `_nextPrayerName: unknown` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:153`
- `_nextPrayerTime: unknown` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:154`
- `return: unknown` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:155`
- `prayers: final` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:157`
- `prayerDateTime: final` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:167`
- `_nextPrayerName: unknown` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:170`
- `_nextPrayerTime: unknown` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:171`
- `return: unknown` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:172`
- `tomorrow: final` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:178`
- `tomorrowFajr: final` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:179`
- `_nextPrayerName: unknown` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:184`
- `_nextPrayerTime: unknown` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:186`
- `difference: Duration` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:193`
- `difference: unknown` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:197`
- `hours: final` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:199`
- `minutes: final` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:201`
- `seconds: final` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:202`
- `match: final` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:213`
- `hour: final` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:217`
- `minute: final` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:219`
- `suffix: final` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:222`
- `displayHour: unknown` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:228`
- `isNext: bool` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:768`
Methods:
- `initState()` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:40`
- `dispose()` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:56`
- `_loadPrayerTimes()` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:62`
- `_readValue(Map<String, dynamic> data, List<String> possibleKeys)` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:121`
- `_calculateNextPrayer()` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:150`
- `_formatTime(String? value)` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:208`
- `_formattedDate(DateTime date)` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:233`
- `build(BuildContext context)` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:264`
- `_buildHeader()` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:312`
- `_buildAzanHeroBanner()` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:357`
- `_buildLoading()` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:503`
- `_buildError()` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:509`
- `_buildDateLocation()` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:558`
- `_buildSunCards()` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:601`
- `_sunCard({
    required IconData icon,
    required String title,
    required String time,
  })` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:623`
- `_buildNextPrayerCard()` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:684`
- `_buildPrayerSection()` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:691`
- `_divider()` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:758`
- `_prayerRow({
    required String name,
    required String? time,
    required IconData icon,
  })` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:762`

## _NextPrayerCard — `frontend/lib/features/islamic/screens/azan_times_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: StatefulWidget.
Attributes:
- `prayerName: String` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:827`
- `countdown: String` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:829`
Methods:
- No application-defined methods extracted.

## _NextPrayerCardState — `frontend/lib/features/islamic/screens/azan_times_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: State.
Attributes:
- `_shimmer: AnimationController` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:837`
- `_shimmer: unknown` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:842`
- `label: final` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:936`
- `timer: final` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:960`
Methods:
- `initState()` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:838`
- `didChangeDependencies()` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:847`
- `dispose()` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:858`
- `build(BuildContext context)` — `frontend/lib/features/islamic/screens/azan_times_screen.dart:864`

## AzkarScreen — `frontend/lib/features/islamic/screens/azkar_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _AzkarScreenState — `frontend/lib/features/islamic/screens/azkar_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: State.
Attributes:
- `_search: final` — `frontend/lib/features/islamic/screens/azkar_screen.dart:19`
- `_duas: List<Map<String, dynamic>>` — `frontend/lib/features/islamic/screens/azkar_screen.dart:20`
- `_category: String` — `frontend/lib/features/islamic/screens/azkar_screen.dart:21`
- `_loading: bool` — `frontend/lib/features/islamic/screens/azkar_screen.dart:22`
- `_error: String?` — `frontend/lib/features/islamic/screens/azkar_screen.dart:23`
- `_client: unknown` — `frontend/lib/features/islamic/screens/azkar_screen.dart:27`
- `_loading: unknown` — `frontend/lib/features/islamic/screens/azkar_screen.dart:40`
- `_error: unknown` — `frontend/lib/features/islamic/screens/azkar_screen.dart:41`
- `response: final` — `frontend/lib/features/islamic/screens/azkar_screen.dart:44`
- `body: final` — `frontend/lib/features/islamic/screens/azkar_screen.dart:47`
- `duas: final` — `frontend/lib/features/islamic/screens/azkar_screen.dart:54`
- `_duas: unknown` — `frontend/lib/features/islamic/screens/azkar_screen.dart:59`
- `_category: unknown` — `frontend/lib/features/islamic/screens/azkar_screen.dart:62`
- `_error: unknown` — `frontend/lib/features/islamic/screens/azkar_screen.dart:69`
- `_loading: unknown` — `frontend/lib/features/islamic/screens/azkar_screen.dart:75`
- `categories: final` — `frontend/lib/features/islamic/screens/azkar_screen.dart:87`
- `query: final` — `frontend/lib/features/islamic/screens/azkar_screen.dart:89`
- `filtered: final` — `frontend/lib/features/islamic/screens/azkar_screen.dart:90`
- `category: unknown` — `frontend/lib/features/islamic/screens/azkar_screen.dart:191`
- `_category: unknown` — `frontend/lib/features/islamic/screens/azkar_screen.dart:197`
Methods:
- `initState()` — `frontend/lib/features/islamic/screens/azkar_screen.dart:24`
- `dispose()` — `frontend/lib/features/islamic/screens/azkar_screen.dart:30`
- `_load()` — `frontend/lib/features/islamic/screens/azkar_screen.dart:37`
- `setState(()` — `frontend/lib/features/islamic/screens/azkar_screen.dart:39`
- `_label(String value)` — `frontend/lib/features/islamic/screens/azkar_screen.dart:80`
- `build(BuildContext context)` — `frontend/lib/features/islamic/screens/azkar_screen.dart:85`
- `_card(Map<String, dynamic> d)` — `frontend/lib/features/islamic/screens/azkar_screen.dart:253`

## IslamicHomeScreen — `frontend/lib/features/islamic/screens/islamic_home_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: StatelessWidget.
Attributes:
- `_green: Color` — `frontend/lib/features/islamic/screens/islamic_home_screen.dart:10`
- `_heroImage: String` — `frontend/lib/features/islamic/screens/islamic_home_screen.dart:12`
- `_jamaatImage: String` — `frontend/lib/features/islamic/screens/islamic_home_screen.dart:16`
- `isDark: final` — `frontend/lib/features/islamic/screens/islamic_home_screen.dart:23`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/islamic/screens/islamic_home_screen.dart:20`

## _IslamicHeroCard — `frontend/lib/features/islamic/screens/islamic_home_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: StatelessWidget.
Attributes:
- `imageUrl: String` — `frontend/lib/features/islamic/screens/islamic_home_screen.dart:132`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/islamic/screens/islamic_home_screen.dart:135`

## _IslamicServicesGrid — `frontend/lib/features/islamic/screens/islamic_home_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: StatelessWidget.
Attributes:
- None extracted.
Methods:
- `build(BuildContext context)` — `frontend/lib/features/islamic/screens/islamic_home_screen.dart:223`

## _IslamicServiceCard — `frontend/lib/features/islamic/screens/islamic_home_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: StatelessWidget.
Attributes:
- `title: String` — `frontend/lib/features/islamic/screens/islamic_home_screen.dart:338`
- `subtitle: String` — `frontend/lib/features/islamic/screens/islamic_home_screen.dart:339`
- `icon: IconData` — `frontend/lib/features/islamic/screens/islamic_home_screen.dart:340`
- `onTap: VoidCallback?` — `frontend/lib/features/islamic/screens/islamic_home_screen.dart:341`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/islamic/screens/islamic_home_screen.dart:349`

## _JamaatTimingCard — `frontend/lib/features/islamic/screens/islamic_home_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: StatefulWidget.
Attributes:
- `imageUrl: String` — `frontend/lib/features/islamic/screens/islamic_home_screen.dart:433`
Methods:
- No application-defined methods extracted.

## _JamaatTimingCardState — `frontend/lib/features/islamic/screens/islamic_home_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: State.
Attributes:
- `_animationController: AnimationController` — `frontend/lib/features/islamic/screens/islamic_home_screen.dart:443`
- `_animationController: unknown` — `frontend/lib/features/islamic/screens/islamic_home_screen.dart:448`
- `value: final` — `frontend/lib/features/islamic/screens/islamic_home_screen.dart:478`
- `arrowOffset: final` — `frontend/lib/features/islamic/screens/islamic_home_screen.dart:479`
Methods:
- `initState()` — `frontend/lib/features/islamic/screens/islamic_home_screen.dart:444`
- `dispose()` — `frontend/lib/features/islamic/screens/islamic_home_screen.dart:454`
- `_openJamaatTimings()` — `frontend/lib/features/islamic/screens/islamic_home_screen.dart:460`
- `build(BuildContext context)` — `frontend/lib/features/islamic/screens/islamic_home_screen.dart:472`

## IslamicNamesScreen — `frontend/lib/features/islamic/screens/islamic_names_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: StatefulWidget.
Attributes:
- `prophet: bool` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:6`
Methods:
- No application-defined methods extracted.

## _IslamicNamesScreenState — `frontend/lib/features/islamic/screens/islamic_names_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: State.
Attributes:
- `_search: final` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:22`
- `_names: List<Map<String, dynamic>>` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:23`
- `_loading: bool` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:24`
- `_error: String?` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:25`
- `_request: int` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:26`
- `_title: String get` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:27`
- `_client: unknown` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:31`
- `request: final` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:44`
- `_loading: unknown` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:46`
- `_error: unknown` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:47`
- `endpoint: final` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:50`
- `response: final` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:51`
- `body: final` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:55`
- `names: final` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:59`
- `key: final` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:62`
- `_names: unknown` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:68`
- `_error: unknown` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:74`
- `_loading: unknown` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:81`
- `query: final` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:88`
- `names: final` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:111`
- `number: final` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:345`
- `name: final` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:346`
- `meaning: final` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:348`
- `urdu: final` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:350`
- `reference: final` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:351`
Methods:
- `initState()` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:28`
- `dispose()` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:34`
- `_load()` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:42`
- `setState(()` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:45`
- `build(BuildContext context)` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:108`
- `_hero()` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:213`
- `_message(String text, {bool retry = false})` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:315`
- `_card(Map<String, dynamic> row)` — `frontend/lib/features/islamic/screens/islamic_names_screen.dart:344`

## JamaatHistoryScreen — `frontend/lib/features/islamic/screens/jamaat_history_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: StatefulWidget.
Attributes:
- `mosqueName: String` — `frontend/lib/features/islamic/screens/jamaat_history_screen.dart:13`
- `endpoint: Uri` — `frontend/lib/features/islamic/screens/jamaat_history_screen.dart:15`
Methods:
- No application-defined methods extracted.

## _JamaatHistoryScreenState — `frontend/lib/features/islamic/screens/jamaat_history_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: State.
Attributes:
- `_client: final` — `frontend/lib/features/islamic/screens/jamaat_history_screen.dart:23`
- `_rows: final` — `frontend/lib/features/islamic/screens/jamaat_history_screen.dart:24`
- `_error: String? _nextBefore,` — `frontend/lib/features/islamic/screens/jamaat_history_screen.dart:25`
- `_loading: bool` — `frontend/lib/features/islamic/screens/jamaat_history_screen.dart:26`
- `_loading: unknown` — `frontend/lib/features/islamic/screens/jamaat_history_screen.dart:43`
- `_error: unknown` — `frontend/lib/features/islamic/screens/jamaat_history_screen.dart:44`
- `response: final` — `frontend/lib/features/islamic/screens/jamaat_history_screen.dart:47`
- `body: final` — `frontend/lib/features/islamic/screens/jamaat_history_screen.dart:56`
- `rows: final` — `frontend/lib/features/islamic/screens/jamaat_history_screen.dart:60`
- `_nextBefore: unknown` — `frontend/lib/features/islamic/screens/jamaat_history_screen.dart:65`
- `minutes: final` — `frontend/lib/features/islamic/screens/jamaat_history_screen.dart:81`
- `date: final` — `frontend/lib/features/islamic/screens/jamaat_history_screen.dart:91`
- `parsed: final` — `frontend/lib/features/islamic/screens/jamaat_history_screen.dart:92`
- `timings: final` — `frontend/lib/features/islamic/screens/jamaat_history_screen.dart:93`
- `localizations: final` — `frontend/lib/features/islamic/screens/jamaat_history_screen.dart:94`
- `parsed: unknown` — `frontend/lib/features/islamic/screens/jamaat_history_screen.dart:108`
Methods:
- `initState()` — `frontend/lib/features/islamic/screens/jamaat_history_screen.dart:27`
- `dispose()` — `frontend/lib/features/islamic/screens/jamaat_history_screen.dart:33`
- `_load({bool more = false})` — `frontend/lib/features/islamic/screens/jamaat_history_screen.dart:39`
- `setState(()` — `frontend/lib/features/islamic/screens/jamaat_history_screen.dart:42`
- `_time(Object? value)` — `frontend/lib/features/islamic/screens/jamaat_history_screen.dart:79`
- `_day(Map<String, dynamic> row)` — `frontend/lib/features/islamic/screens/jamaat_history_screen.dart:89`
- `build(BuildContext context)` — `frontend/lib/features/islamic/screens/jamaat_history_screen.dart:133`

## JamaatMapScreen — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _JamaatMapScreenState — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: State.
Attributes:
- `primaryGreen: Color` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:27`
- `darkGreen: Color` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:29`
- `lightGreen: Color` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:30`
- `pageBackground: Color` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:31`
- `textDark: Color` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:32`
- `textMuted: Color` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:33`
- `_apiGatewayUrl: String` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:49`
- `_mapController: MosqueMapController` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:54`
- `_currentPosition: Position?` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:56`
- `_mapReady: bool` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:58`
- `_selectionRequest: int` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:59`
- `_locationRequestRunning: bool` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:60`
- `_cardTimings: Map<String, NextJamaat?>` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:61`
- `_cardTimingDate: String?` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:62`
- `_cachedSchedules: Map<String, Map<String, dynamic>>` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:63`
- `_nextJamaatTimer: Timer?` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:64`
- `date: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:68`
- `_selectedNextJamaat: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:73`
- `selected: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:75`
- `return: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:79`
- `_selectedNextJamaat: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:86`
- `_isLoadingLocation: bool` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:97`
- `_isLoadingMosques: bool` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:99`
- `_searchRadiusKm: int` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:100`
- `_isLoadingTiming: bool` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:101`
- `_errorMessage: String?` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:102`
- `_mosques: List<MosqueMapItem>` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:104`
- `_selectedMosque: MosqueMapItem?` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:106`
- `_selectedNextJamaat: NextJamaat?` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:108`
- `_nextJamaatTimer: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:114`
- `_locationRequestRunning: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:126`
- `_isLoadingLocation: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:128`
- `_errorMessage: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:129`
- `position: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:133`
- `_currentPosition: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:138`
- `_isLoadingLocation: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:139`
- `_isLoadingLocation: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:150`
- `_errorMessage: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:151`
- `_locationRequestRunning: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:154`
- `_isLoadingMosques: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:175`
- `_errorMessage: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:176`
- `uri: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:180`
- `response: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:188`
- `decoded: final dynamic` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:190`
- `message: String` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:194`
- `message: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:197`
- `rawData: final dynamic` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:206`
- `mosques: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:212`
- `mosque: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:219`
- `_mosques: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:232`
- `_cardTimingDate: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:235`
- `_isLoadingMosques: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:236`
- `_isLoadingMosques: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:243`
- `_errorMessage: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:244`
- `recenter: bool` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:255`
- `request: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:258`
- `todayDate: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:259`
- `_cardTimingDate: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:263`
- `_selectedMosque: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:266`
- `_selectedNextJamaat: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:269`
- `_isLoadingTiming: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:270`
- `mapHeight: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:275`
- `today: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:287`
- `uri: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:288`
- `response: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:293`
- `_selectedNextJamaat: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:301`
- `_isLoadingTiming: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:303`
- `return: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:305`
- `decoded: final dynamic` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:308`
- `_selectedNextJamaat: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:313`
- `_isLoadingTiming: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:315`
- `return: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:317`
- `_selectedNextJamaat: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:323`
- `_isLoadingTiming: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:325`
- `return: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:327`
- `rawTimingData: final dynamic` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:330`
- `_selectedNextJamaat: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:335`
- `_isLoadingTiming: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:337`
- `return: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:339`
- `timingData: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:342`
- `nextJamaat: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:344`
- `_selectedNextJamaat: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:348`
- `_isLoadingTiming: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:351`
- `_selectedNextJamaat: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:357`
- `_isLoadingTiming: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:358`
- `now: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:369`
- `now: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:383`
- `prayer: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:384`
- `raw: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:387`
- `at: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:388`
- `normalized: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:397`
- `twentyFourHour: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:400`
- `hour: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:405`
- `minute: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:406`
- `twelveHour: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:422`
- `hour: int?` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:427`
- `minute: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:428`
- `period: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:429`
- `minute: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:432`
- `hour: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:444`
- `uri: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:464`
- `opened: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:469`
- `_selectedNextJamaat: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:502`
- `position: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:512`
- `result: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:513`
- `mosque: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:524`
- `position: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:550`
- `points: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:551`
- `return: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:561`
- `_selectedMosque: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:574`
- `_selectedNextJamaat: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:575`
- `_isLoadingTiming: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:576`
- `position: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:581`
- `meters: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:582`
- `position: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:594`
- `position: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:602`
- `return: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:606`
- `year: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:620`
- `month: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:621`
- `day: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:622`
- `hour: int` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:628`
- `minute: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:629`
- `period: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:631`
- `hour: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:632`
- `hour: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:636`
- `position: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:738`
- `userLocation: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:739`
- `_mapReady: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:754`
- `mosque: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:921`
- `next: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:1071`
- `_searchRadiusKm: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:1196`
- `selected: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:1302`
- `next: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:1303`
- `_cardTimingDate: unknown` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:1352`
Methods:
- `_advanceNextJamaat()` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:65`
- `setState(()` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:81`
- `dispose()` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:90`
- `initState()` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:109`
- `_prepareMap()` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:123`
- `setState(()` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:127`
- `_determinePosition()` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:161`
- `_loadNearbyMosques({
    required double latitude,
    required double longitude,
  })` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:167`
- `setState(()` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:174`
- `_selectMosque(
    MosqueMapItem mosque, {
    bool recenter = true,
  })` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:252`
- `setState(()` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:265`
- `_openDirections(MosqueMapItem mosque)` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:462`
- `_openMosqueDetails(MosqueMapItem mosque)` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:482`
- `setState(()` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:500`
- `_openRegisterMosque()` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:510`
- `setState(()` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:532`
- `_scheduleMapFit()` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:546`
- `_clearSelection()` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:570`
- `setState(()` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:573`
- `_distanceFromUser(MosqueMapItem mosque)` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:579`
- `_moveToMyLocation()` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:592`
- `_refreshMosques()` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:600`
- `_formatApiDate(DateTime date)` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:618`
- `_formatDisplayTime(DateTime dateTime)` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:626`
- `build(BuildContext context)` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:645`
- `_buildHeader()` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:664`
- `_buildBody()` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:702`
- `_buildMap()` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:736`
- `_buildMosqueMarker({required bool selected})` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:877`
- `_mapActionButton({
    required IconData icon,
    required VoidCallback onTap,
  })` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:895`
- `_buildSelectedMosqueCard()` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:919`
- `_buildNextJamaatContent()` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:1043`
- `_smallActionButton({
    required IconData icon,
    required String label,
    required bool filled,
    required VoidCallback onTap,
  })` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:1127`
- `_buildBottomSection()` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:1173`
- `_buildNearbyMosqueCard(MosqueMapItem mosque)` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:1300`
- `_buildLoadingState(String message)` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:1384`
- `_buildLocationError()` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:1415`

## MosqueMapItem — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: none.
Attributes:
- `id: String` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:1518`
- `name: String` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:1519`
- `address: String` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:1520`
- `latitude: double` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:1521`
- `longitude: double` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:1522`
- `rawLocation: dynamic` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:1533`
- `location: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:1538`
- `rawCoordinates: final dynamic` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:1540`
- `longitude: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:1549`
- `latitude: final` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:1550`
Methods:
- No application-defined methods extracted.

## NextJamaat — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: none.
Attributes:
- `prayerName: String` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:1570`
- `rawTime: String` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:1571`
- `formattedTime: String` — `frontend/lib/features/islamic/screens/jamaat_map_screen.dart:1572`
Methods:
- No application-defined methods extracted.

## ManageJamaatTimingsScreen — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: StatefulWidget.
Attributes:
- `mosqueId: String` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:17`
- `managerId: String` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:19`
- `mosqueName: String` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:20`
- `apiGatewayUrl: String` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:21`
Methods:
- No application-defined methods extracted.

## _ManageJamaatTimingsScreenState — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: State.
Attributes:
- `_times: Map<String, TimeOfDay>` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:41`
- `_existingTimes: Map<String, TimeOfDay>` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:42`
- `_loadingTimes: bool` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:43`
- `_loadRequest: int` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:44`
- `_date: DateTime` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:47`
- `_saving: bool` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:48`
- `_error: String?` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:49`
- `_success: String?` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:50`
- `request: final` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:61`
- `date: final` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:62`
- `_loadingTimes: unknown` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:64`
- `_error: unknown` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:66`
- `base: final` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:69`
- `response: final` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:70`
- `decoded: final` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:85`
- `data: final` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:91`
- `value: final` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:93`
- `match: final` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:95`
- `_apiDate: String get` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:125`
- `selected: final` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:139`
- `_date: unknown` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:148`
- `_error: unknown` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:150`
- `_success: unknown` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:151`
- `selected: final` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:158`
- `_error: unknown` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:180`
- `_success: unknown` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:181`
- `message: final` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:186`
- `now: final` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:192`
- `today: final` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:193`
- `return: unknown` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:196`
- `isToday: final` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:198`
- `missing: final` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:199`
- `_error: unknown` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:202`
- `_success: unknown` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:204`
- `return: unknown` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:206`
- `_error: unknown` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:210`
- `_success: unknown` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:212`
- `return: unknown` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:214`
- `_saving: unknown` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:218`
- `_error: unknown` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:219`
- `_success: unknown` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:220`
- `token: final` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:223`
- `saveNow: final` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:228`
- `editableTimes: final` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:234`
- `minutes: final` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:236`
- `base: final` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:249`
- `uri: final` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:250`
- `response: final` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:254`
- `body: Map<String, dynamic>?` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:270`
- `decoded: final` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:274`
- `_success: unknown` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:297`
- `_error: unknown` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:304`
- `_error: unknown` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:309`
- `_error: unknown` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:315`
Methods:
- `initState()` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:51`
- `_loadExistingTimes()` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:60`
- `setState(()` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:63`
- `dispose()` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:117`
- `_two(int value)` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:123`
- `_apiTime(TimeOfDay value)` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:128`
- `_pickerTheme(BuildContext context, Widget? child)` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:130`
- `_chooseDate()` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:137`
- `setState(()` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:147`
- `_chooseTime(String prayer)` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:155`
- `setState(()` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:178`
- `_save()` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:189`
- `setState(()` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:217`
- `_notice(String message, {required bool error})` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:321`
- `build(BuildContext context)` — `frontend/lib/features/islamic/screens/manage_jamaat_timings_screen.dart:348`

## MosqueDetailsScreen — `frontend/lib/features/islamic/screens/mosque_details_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: StatefulWidget.
Attributes:
- `apiGatewayUrl: String mosqueId, name, address,` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:22`
- `longitude: double latitude,` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:24`
- `distance: String?` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:25`
Methods:
- No application-defined methods extracted.

## _MosqueDetailsScreenState — `frontend/lib/features/islamic/screens/mosque_details_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: State.
Attributes:
- `_client: final` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:35`
- `_timings: Map<String, dynamic>` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:36`
- `_source: Map<String, dynamic>?` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:37`
- `_managerResult: String? _timingError, _subscriptionError,` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:38`
- `_loading: bool` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:39`
- `_enabled: bool` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:40`
- `_managerRegistered: bool` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:41`
- `_remindersReady: bool` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:42`
- `_automatic: bool` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:43`
- `_date: String` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:44`
- `_timingRequest: int` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:45`
- `token: final` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:67`
- `body: dynamic` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:78`
- `body: unknown` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:80`
- `request: final` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:104`
- `_loading: unknown` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:106`
- `_timingError: unknown` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:107`
- `_timings: unknown` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:108`
- `_source: unknown` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:109`
- `now: final` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:112`
- `_date: unknown` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:113`
- `response: final` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:116`
- `body: final` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:130`
- `_timings: unknown` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:135`
- `_source: unknown` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:136`
- `data: final` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:153`
- `_enabled: unknown` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:157`
- `_subscriptionLoading: unknown` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:162`
- `_subscriptionError: unknown` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:163`
- `headers: final` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:166`
- `response: final` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:167`
- `_remindersReady: unknown` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:173`
- `_automatic: unknown` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:174`
- `_remindersReady: unknown` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:177`
- `return: unknown` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:190`
- `turnOff: final` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:212`
- `headers: final` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:214`
- `uri: final` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:215`
- `response: final` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:220`
- `proceed: final` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:230`
- `response: final` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:253`
- `_remindersReady: unknown` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:272`
- `_subscriptionError: unknown` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:275`
- `token: final` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:292`
- `response: final` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:294`
- `body: final` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:298`
- `registered: final` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:300`
- `_managerRegistered: unknown` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:302`
- `_managerResult: unknown` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:303`
- `registered: final` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:313`
- `_managerRegistered: unknown` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:334`
- `_managerResult: unknown` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:335`
- `opened: final` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:342`
- `match: final` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:362`
- `hour: final` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:366`
Methods:
- `initState()` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:46`
- `dispose()` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:54`
- `_message(Object error)` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:98`
- `_loadTimings()` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:101`
- `setState(()` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:105`
- `_readSubscription(Map<String, dynamic> body)` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:151`
- `_loadSubscription()` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:159`
- `setState(()` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:161`
- `_chooseSilentMode(bool automatic)` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:185`
- `setState(()` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:192`
- `_toggleSubscription({bool disable = false})` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:208`
- `setState(()` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:211`
- `_loadManagerRegistration()` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:289`
- `_openManagerRegistration()` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:311`
- `_directions()` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:339`
- `_showMessage(String message)` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:355`
- `_time(dynamic value)` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:359`
- `_text(String text, {bool title = false})` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:369`
- `_card(List<Widget> children, {bool tinted = false})` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:379`
- `build(BuildContext context)` — `frontend/lib/features/islamic/screens/mosque_details_screen.dart:394`

## MosqueManagerRegistrationScreen — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: StatefulWidget.
Attributes:
- `mosqueId: String` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:17`
- `mosqueName: String` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:19`
- `apiGatewayUrl: String` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:20`
Methods:
- No application-defined methods extracted.

## _MosqueManagerRegistrationScreenState — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: State.
Attributes:
- `green: Color` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:29`
- `dark: Color` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:30`
- `pale: Color` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:31`
- `_checkingRegistration: bool` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:34`
- `_registrationCheckFailed: bool` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:36`
- `_registering: bool` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:37`
- `_registered: bool` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:38`
- `_errorMessage: String?` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:39`
- `_managerId: String?` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:40`
- `_registered: unknown` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:50`
- `_managerId: unknown` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:51`
- `return: unknown` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:52`
- `_registered: unknown` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:61`
- `_managerId: unknown` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:62`
- `_checkingRegistration: unknown` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:69`
- `_registrationCheckFailed: unknown` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:70`
- `_errorMessage: unknown` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:71`
- `headers: final` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:74`
- `response: final` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:76`
- `body: final` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:80`
- `_registrationCheckFailed: unknown` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:93`
- `_errorMessage: unknown` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:94`
- `_managerUri: Uri get` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:106`
- `token: final` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:113`
- `body: dynamic` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:130`
- `body: unknown` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:133`
- `return: unknown` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:162`
- `_registering: unknown` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:166`
- `_errorMessage: unknown` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:167`
- `headers: final` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:171`
- `response: final` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:173`
- `body: final` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:179`
- `return: unknown` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:183`
- `_errorMessage: unknown` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:201`
- `_registering: unknown` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:208`
Methods:
- `initState()` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:41`
- `_readRegistration(dynamic data)` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:47`
- `_loadRegistration()` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:66`
- `setState(()` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:68`
- `dispose()` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:100`
- `_message(Object error)` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:124`
- `_registerManager()` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:156`
- `setState(()` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:165`
- `_informationRow({
    required IconData icon,
    required String title,
    required String description,
  })` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:213`
- `build(BuildContext context)` — `frontend/lib/features/islamic/screens/mosque_manager_registration_screen.dart:273`

## QiblaScreen — `frontend/lib/features/islamic/screens/qibla_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _QiblaScreenState — `frontend/lib/features/islamic/screens/qibla_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: State.
Attributes:
- `_subscription: StreamSubscription<dynamic>?` — `frontend/lib/features/islamic/screens/qibla_screen.dart:27`
- `_heading: double? _bearing,` — `frontend/lib/features/islamic/screens/qibla_screen.dart:28`
- `_angle: double` — `frontend/lib/features/islamic/screens/qibla_screen.dart:29`
- `_accuracy: int` — `frontend/lib/features/islamic/screens/qibla_screen.dart:30`
- `_loading: bool` — `frontend/lib/features/islamic/screens/qibla_screen.dart:31`
- `_sensorError: String? _error,` — `frontend/lib/features/islamic/screens/qibla_screen.dart:32`
- `_lastHeading: DateTime?` — `frontend/lib/features/islamic/screens/qibla_screen.dart:33`
- `_watchdog: Timer?` — `frontend/lib/features/islamic/screens/qibla_screen.dart:34`
- `_request: int` — `frontend/lib/features/islamic/screens/qibla_screen.dart:35`
- `_subscription: unknown` — `frontend/lib/features/islamic/screens/qibla_screen.dart:58`
- `_heading: unknown` — `frontend/lib/features/islamic/screens/qibla_screen.dart:60`
- `request: final` — `frontend/lib/features/islamic/screens/qibla_screen.dart:65`
- `_subscription: unknown` — `frontend/lib/features/islamic/screens/qibla_screen.dart:67`
- `_loading: unknown` — `frontend/lib/features/islamic/screens/qibla_screen.dart:70`
- `_error: unknown` — `frontend/lib/features/islamic/screens/qibla_screen.dart:71`
- `_sensorError: unknown` — `frontend/lib/features/islamic/screens/qibla_screen.dart:72`
- `_heading: unknown` — `frontend/lib/features/islamic/screens/qibla_screen.dart:73`
- `position: final` — `frontend/lib/features/islamic/screens/qibla_screen.dart:76`
- `response: final` — `frontend/lib/features/islamic/screens/qibla_screen.dart:77`
- `body: final` — `frontend/lib/features/islamic/screens/qibla_screen.dart:84`
- `bearing: final` — `frontend/lib/features/islamic/screens/qibla_screen.dart:92`
- `_bearing: unknown` — `frontend/lib/features/islamic/screens/qibla_screen.dart:105`
- `_error: unknown` — `frontend/lib/features/islamic/screens/qibla_screen.dart:111`
- `_loading: unknown` — `frontend/lib/features/islamic/screens/qibla_screen.dart:117`
- `_lastHeading: unknown` — `frontend/lib/features/islamic/screens/qibla_screen.dart:126`
- `_sensorError: unknown` — `frontend/lib/features/islamic/screens/qibla_screen.dart:129`
- `return: unknown` — `frontend/lib/features/islamic/screens/qibla_screen.dart:132`
- `_subscription: unknown` — `frontend/lib/features/islamic/screens/qibla_screen.dart:134`
- `heading: final` — `frontend/lib/features/islamic/screens/qibla_screen.dart:137`
- `_lastHeading: unknown` — `frontend/lib/features/islamic/screens/qibla_screen.dart:139`
- `desired: final` — `frontend/lib/features/islamic/screens/qibla_screen.dart:140`
- `delta: final` — `frontend/lib/features/islamic/screens/qibla_screen.dart:142`
- `_heading: unknown` — `frontend/lib/features/islamic/screens/qibla_screen.dart:144`
- `_accuracy: unknown` — `frontend/lib/features/islamic/screens/qibla_screen.dart:146`
- `_sensorError: unknown` — `frontend/lib/features/islamic/screens/qibla_screen.dart:147`
- `_heading: unknown` — `frontend/lib/features/islamic/screens/qibla_screen.dart:153`
- `_sensorError: unknown` — `frontend/lib/features/islamic/screens/qibla_screen.dart:154`
- `_watchdog: unknown` — `frontend/lib/features/islamic/screens/qibla_screen.dart:160`
- `_heading: unknown` — `frontend/lib/features/islamic/screens/qibla_screen.dart:166`
- `_sensorError: unknown` — `frontend/lib/features/islamic/screens/qibla_screen.dart:167`
- `aligned: final` — `frontend/lib/features/islamic/screens/qibla_screen.dart:176`
Methods:
- `initState()` — `frontend/lib/features/islamic/screens/qibla_screen.dart:36`
- `dispose()` — `frontend/lib/features/islamic/screens/qibla_screen.dart:42`
- `didChangeAppLifecycleState(AppLifecycleState state)` — `frontend/lib/features/islamic/screens/qibla_screen.dart:51`
- `_load()` — `frontend/lib/features/islamic/screens/qibla_screen.dart:63`
- `setState(()` — `frontend/lib/features/islamic/screens/qibla_screen.dart:69`
- `_listen()` — `frontend/lib/features/islamic/screens/qibla_screen.dart:122`
- `build(BuildContext context)` — `frontend/lib/features/islamic/screens/qibla_screen.dart:173`

## _CompassFace — `frontend/lib/features/islamic/screens/qibla_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: CustomPainter.
Attributes:
- `aligned: bool` — `frontend/lib/features/islamic/screens/qibla_screen.dart:385`
- `c: final` — `frontend/lib/features/islamic/screens/qibla_screen.dart:389`
- `radius: unknown` — `frontend/lib/features/islamic/screens/qibla_screen.dart:390`
- `a: final` — `frontend/lib/features/islamic/screens/qibla_screen.dart:401`
- `axis: final` — `frontend/lib/features/islamic/screens/qibla_screen.dart:402`
Methods:
- `paint(Canvas canvas, Size size)` — `frontend/lib/features/islamic/screens/qibla_screen.dart:387`
- `shouldRepaint(_CompassFace old)` — `frontend/lib/features/islamic/screens/qibla_screen.dart:414`

## _KaabaPainter — `frontend/lib/features/islamic/screens/qibla_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: CustomPainter.
Attributes:
- `w: final` — `frontend/lib/features/islamic/screens/qibla_screen.dart:423`
Methods:
- `paint(Canvas canvas, Size s)` — `frontend/lib/features/islamic/screens/qibla_screen.dart:421`
- `shouldRepaint(_KaabaPainter old)` — `frontend/lib/features/islamic/screens/qibla_screen.dart:447`

## RegisterMosqueScreen — `frontend/lib/features/islamic/screens/register_mosque_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: StatefulWidget.
Attributes:
- `apiGatewayUrl: String` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:11`
- `currentLocation: LatLng?` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:12`
Methods:
- No application-defined methods extracted.

## _RegisterMosqueScreenState — `frontend/lib/features/islamic/screens/register_mosque_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: State.
Attributes:
- `_form: final` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:23`
- `_name: final` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:24`
- `_address: final` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:25`
- `_times: final` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:26`
- `_pin: LatLng?` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:29`
- `_date: DateTime` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:30`
- `_saving: bool` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:31`
- `_checking: bool` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:32`
- `_isManager: bool?` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:33`
- `_error: String?` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:34`
- `p: final` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:36`
- `_dateString: String get` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:39`
- `_date: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:45`
- `token: final` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:57`
- `_checking: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:69`
- `_error: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:70`
- `response: final` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:73`
- `body: final` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:79`
- `_isManager: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:87`
- `_error: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:93`
- `_checking: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:99`
- `chosen: final` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:106`
- `_pin: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:116`
- `_error: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:125`
- `return: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:127`
- `return: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:139`
- `return: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:144`
- `answer: final` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:148`
- `enroll: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:168`
- `_saving: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:171`
- `_error: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:172`
- `response: final` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:175`
- `body: final` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:195`
- `_error: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:205`
- `_saving: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:211`
- `_pin: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:241`
- `d: final` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:281`
- `_date: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:289`
- `t: final` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:304`
Methods:
- `initState()` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:42`
- `dispose()` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:48`
- `_checkManager()` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:66`
- `setState(()` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:68`
- `_chooseLocation()` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:104`
- `_save()` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:120`
- `setState(()` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:170`
- `build(BuildContext context)` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:216`

## MosquePinScreen — `frontend/lib/features/islamic/screens/register_mosque_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: StatefulWidget.
Attributes:
- `initial: LatLng?` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:360`
- `userLocation: LatLng?` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:361`
Methods:
- No application-defined methods extracted.

## _MosquePinScreenState — `frontend/lib/features/islamic/screens/register_mosque_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: State.
Attributes:
- `_map: final` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:368`
- `_center: LatLng` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:369`
- `_user: LatLng?` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:370`
- `_zoom: double` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:371`
- `_chosen: bool` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:372`
- `_locating: bool` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:373`
- `_error: String?` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:374`
- `_center: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:378`
- `_user: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:379`
- `_zoom: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:380`
- `_chosen: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:381`
- `_locating: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:392`
- `_error: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:393`
- `p: final` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:396`
- `_user: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:399`
- `_chosen: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:400`
- `_error: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:406`
- `_locating: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:413`
- `_chosen: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:445`
- `_center: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:446`
- `_center: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:450`
- `_chosen: unknown` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:453`
Methods:
- `initState()` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:375`
- `dispose()` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:383`
- `_locate()` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:389`
- `setState(()` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:391`
- `build(BuildContext context)` — `frontend/lib/features/islamic/screens/register_mosque_screen.dart:418`

## TasbeehScreen — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _TasbeehScreenState — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: State.
Attributes:
- `_state: TasbeehState` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:19`
- `_pulse: AnimationController` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:20`
- `_key: String` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:21`
- `_loading: bool` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:22`
- `_loadFailed: bool` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:23`
- `_error: String?` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:24`
- `_writes: Future<void>` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:25`
- `_pulse: unknown` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:29`
- `token: final` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:44`
- `payload: final` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:46`
- `id: final` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:51`
- `_key: unknown` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:53`
- `saved: final` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:55`
- `_loadFailed: unknown` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:56`
- `_state: unknown` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:58`
- `_loadFailed: unknown` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:63`
- `_error: unknown` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:64`
- `_loading: unknown` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:68`
- `value: final` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:74`
- `_writes: unknown` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:75`
- `_error: unknown` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:80`
- `_error: unknown` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:86`
- `name: final` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:107`
- `target: final` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:108`
- `form: final` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:109`
- `p: final` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:110`
- `v: unknown` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:123`
- `n: final` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:130`
- `resetsCounter: final` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:177`
- `confirmed: final` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:178`
- `id: unknown` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:182`
- `records: final` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:213`
- `totals: final` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:214`
- `name: final` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:216`
- `today: final` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:220`
- `start: final` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:221`
- `p: final` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:311`
- `_loading: unknown` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:341`
- `_error: unknown` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:342`
- `_loading: unknown` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:569`
- `_error: unknown` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:570`
- `date: final` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:674`
Methods:
- `initState()` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:26`
- `dispose()` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:35`
- `_load()` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:41`
- `_save()` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:72`
- `_count()` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:92`
- `_add()` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:105`
- `_deleteRecords({String? id})` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:175`
- `setState(()` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:202`
- `_showWeeklyAzkar()` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:211`
- `build(BuildContext context)` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:308`
- `_recordDate(Map<String, dynamic> record)` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:672`

## _BeadPainter — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart`
Type: Flutter/Dart class; module: islamic; parent: CustomPainter.
Attributes:
- `progress: double` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:682`
- `center: final` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:686`
- `angle: final` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:688`
- `active: final` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:689`
Methods:
- `paint(Canvas canvas, Size size)` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:684`
- `shouldRepaint(_BeadPainter old)` — `frontend/lib/features/islamic/screens/tasbeeh_screen.dart:699`

## JamaatLocationService — `frontend/lib/features/islamic/services/jamaat_location_service.dart`
Type: Flutter/Dart class; module: islamic; parent: none.
Attributes:
- `age: final` — `frontend/lib/features/islamic/services/jamaat_location_service.dart:19`
- `permission: unknown` — `frontend/lib/features/islamic/services/jamaat_location_service.dart:36`
- `permission: unknown` — `frontend/lib/features/islamic/services/jamaat_location_service.dart:39`
- `cached: final` — `frontend/lib/features/islamic/services/jamaat_location_service.dart:46`
- `current: final` — `frontend/lib/features/islamic/services/jamaat_location_service.dart:54`
- `raw: final` — `frontend/lib/features/islamic/services/jamaat_location_service.dart:74`
- `position: final` — `frontend/lib/features/islamic/services/jamaat_location_service.dart:78`
Methods:
- `usable(Position? position, {DateTime? now})` — `frontend/lib/features/islamic/services/jamaat_location_service.dart:8`
- `current()` — `frontend/lib/features/islamic/services/jamaat_location_service.dart:23`

## JamaatReminderService — `frontend/lib/features/islamic/services/jamaat_reminder_service.dart`
Type: Flutter/Dart class; module: islamic; parent: none.
Attributes:
- `supported: bool get` — `frontend/lib/features/islamic/services/jamaat_reminder_service.dart:8`
- `status: final` — `frontend/lib/features/islamic/services/jamaat_reminder_service.dart:22`
- `status: final` — `frontend/lib/features/islamic/services/jamaat_reminder_service.dart:30`
- `automatic: bool` — `frontend/lib/features/islamic/services/jamaat_reminder_service.dart:52`
- `0: unknown` — `frontend/lib/features/islamic/services/jamaat_reminder_service.dart:60`
Methods:
- `permissions()` — `frontend/lib/features/islamic/services/jamaat_reminder_service.dart:10`
- `ready(String mosqueId)` — `frontend/lib/features/islamic/services/jamaat_reminder_service.dart:19`
- `automatic(String mosqueId)` — `frontend/lib/features/islamic/services/jamaat_reminder_service.dart:27`
- `setAutomatic(String mosqueId, bool automatic)` — `frontend/lib/features/islamic/services/jamaat_reminder_service.dart:35`
- `enable(
    String mosqueId,
    String name,
    String base, {
    bool automatic = false,
  })` — `frontend/lib/features/islamic/services/jamaat_reminder_service.dart:47`
- `disable(String mosqueId)` — `frontend/lib/features/islamic/services/jamaat_reminder_service.dart:62`
- `refresh()` — `frontend/lib/features/islamic/services/jamaat_reminder_service.dart:68`
- `clear()` — `frontend/lib/features/islamic/services/jamaat_reminder_service.dart:72`

## JamaatTimeRules — `frontend/lib/features/islamic/services/jamaat_time_rules.dart`
Type: Flutter/Dart class; module: islamic; parent: none.
Attributes:
- `match: final` — `frontend/lib/features/islamic/services/jamaat_time_rules.dart:20`
- `minute: final` — `frontend/lib/features/islamic/services/jamaat_time_rules.dart:26`
- `period: final` — `frontend/lib/features/islamic/services/jamaat_time_rules.dart:28`
- `hour: unknown` — `frontend/lib/features/islamic/services/jamaat_time_rules.dart:31`
- `next: String?` — `frontend/lib/features/islamic/services/jamaat_time_rules.dart:39`
- `minutes: final` — `frontend/lib/features/islamic/services/jamaat_time_rules.dart:42`
- `at: final` — `frontend/lib/features/islamic/services/jamaat_time_rules.dart:44`
- `next: unknown` — `frontend/lib/features/islamic/services/jamaat_time_rules.dart:52`
- `earliest: unknown` — `frontend/lib/features/islamic/services/jamaat_time_rules.dart:53`
Methods:
- `validPeriod(String prayer, int minutes)` — `frontend/lib/features/islamic/services/jamaat_time_rules.dart:9`
- `correctingInvalidPeriod(String prayer, int? existing)` — `frontend/lib/features/islamic/services/jamaat_time_rules.dart:15`

## TasbeehPreset — `frontend/lib/features/islamic/services/tasbeeh_state.dart`
Type: Flutter/Dart class; module: islamic; parent: none.
Attributes:
- `arabic: String id, name,` — `frontend/lib/features/islamic/services/tasbeeh_state.dart:2`
- `target: int?` — `frontend/lib/features/islamic/services/tasbeeh_state.dart:3`
Methods:
- No application-defined methods extracted.

## TasbeehState — `frontend/lib/features/islamic/services/tasbeeh_state.dart`
Type: Flutter/Dart class; module: islamic; parent: none.
Attributes:
- `custom: List<TasbeehPreset>` — `frontend/lib/features/islamic/services/tasbeeh_state.dart:27`
- `selected: String` — `frontend/lib/features/islamic/services/tasbeeh_state.dart:28`
- `count: int` — `frontend/lib/features/islamic/services/tasbeeh_state.dart:29`
- `sessionId: String` — `frontend/lib/features/islamic/services/tasbeeh_state.dart:30`
- `records: List<Map<String, dynamic>>` — `frontend/lib/features/islamic/services/tasbeeh_state.dart:31`
- `preset: TasbeehPreset get` — `frontend/lib/features/islamic/services/tasbeeh_state.dart:32`
- `complete: bool get` — `frontend/lib/features/islamic/services/tasbeeh_state.dart:36`
- `record: final` — `frontend/lib/features/islamic/services/tasbeeh_state.dart:52`
- `today: final` — `frontend/lib/features/islamic/services/tasbeeh_state.dart:65`
- `end: final` — `frontend/lib/features/islamic/services/tasbeeh_state.dart:66`
- `start: final` — `frontend/lib/features/islamic/services/tasbeeh_state.dart:67`
- `date: final` — `frontend/lib/features/islamic/services/tasbeeh_state.dart:69`
- `count: unknown` — `frontend/lib/features/islamic/services/tasbeeh_state.dart:87`
- `previous: final` — `frontend/lib/features/islamic/services/tasbeeh_state.dart:88`
- `timestamp: final` — `frontend/lib/features/islamic/services/tasbeeh_state.dart:89`
- `sessionId: unknown` — `frontend/lib/features/islamic/services/tasbeeh_state.dart:90`
- `selected: unknown` — `frontend/lib/features/islamic/services/tasbeeh_state.dart:96`
- `s: final` — `frontend/lib/features/islamic/services/tasbeeh_state.dart:107`
Methods:
- `increment()` — `frontend/lib/features/islamic/services/tasbeeh_state.dart:37`
- `decrement()` — `frontend/lib/features/islamic/services/tasbeeh_state.dart:43`
- `_record()` — `frontend/lib/features/islamic/services/tasbeeh_state.dart:50`
- `deleteRecord(String id)` — `frontend/lib/features/islamic/services/tasbeeh_state.dart:75`
- `clearRecords()` — `frontend/lib/features/islamic/services/tasbeeh_state.dart:80`
- `reset()` — `frontend/lib/features/islamic/services/tasbeeh_state.dart:85`
- `select(String id)` — `frontend/lib/features/islamic/services/tasbeeh_state.dart:92`

## MosqueMapPin — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart`
Type: Flutter/Dart class; module: islamic; parent: none.
Attributes:
- `name: String id,` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:14`
- `point: LatLng` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:15`
- `child: Widget` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:16`
- `onTap: VoidCallback?` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:17`
Methods:
- No application-defined methods extracted.

## MosqueMapController — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart`
Type: Flutter/Dart class; module: islamic; parent: none.
Attributes:
- `center: LatLng` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:28`
- `zoom: double` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:29`
- `size: Size` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:30`
- `_state: _SwitchableMosqueMapState?` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:31`
- `center: unknown` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:33`
- `zoom: unknown` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:34`
- `_state: unknown` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:43`
Methods:
- `move(LatLng point, double nextZoom)` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:32`
- `fitBounds(LatLngBounds bounds, EdgeInsets padding, double maxZoom)` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:37`
- `dispose()` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:41`

## SwitchableMosqueMap — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart`
Type: Flutter/Dart class; module: islamic; parent: StatefulWidget.
Attributes:
- `controller: MosqueMapController` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:48`
- `initialCenter: LatLng` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:49`
- `initialZoom: double` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:50`
- `pins: List<MosqueMapPin>` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:51`
- `userLocation: LatLng?` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:52`
- `onReady: VoidCallback?` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:53`
- `onTap: ValueChanged<LatLng>?` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:54`
- `reservedBottom: double` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:56`
Methods:
- No application-defined methods extracted.

## _SwitchableMosqueMapState — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart`
Type: Flutter/Dart class; module: islamic; parent: State.
Attributes:
- `_osm: final` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:75`
- `_useGoogle: bool` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:77`
- `_googleSlow: bool` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:78`
- `_programmaticMove: bool` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:79`
- `_loadTimer: Timer?` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:80`
- `_pendingBounds: LatLngBounds?` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:82`
- `_pendingPadding: EdgeInsets` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:83`
- `_pendingMaxZoom: double` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:84`
- `_googleSupported: bool get` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:85`
- `maps: final` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:92`
- `recorder: final` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:103`
- `canvas: final` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:104`
- `painter: final` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:107`
- `picture: final` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:123`
- `image: final` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:124`
- `bytes: final` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:125`
- `_mosqueIcon: unknown` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:130`
- `_google: unknown` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:149`
- `_useGoogle: unknown` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:151`
- `_ready: unknown` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:152`
- `_googleSlow: unknown` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:153`
- `_loadTimer: unknown` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:156`
- `_googleSlow: unknown` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:159`
- `_ready: unknown` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:167`
- `bounds: final` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:169`
- `_pendingBounds: unknown` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:171`
- `_programmaticMove: unknown` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:182`
- `_pendingBounds: unknown` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:196`
- `_pendingPadding: unknown` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:197`
- `_pendingMaxZoom: unknown` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:198`
- `return: unknown` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:199`
- `camera: final` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:201`
- `initial: final` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:210`
- `inset: final` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:216`
- `sized: final` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:217`
- `effectivePadding: final` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:220`
- `fitted: final` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:226`
- `_google: unknown` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:309`
- `_programmaticMove: unknown` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:313`
- `_satellite: unknown` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:418`
- `_googleSlow: unknown` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:449`
Methods:
- `initState()` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:87`
- `_createMosqueIcon()` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:101`
- `setState(()` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:129`
- `dispose()` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:137`
- `_switch(bool googleMap)` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:145`
- `setState(()` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:150`
- `_becameReady()` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:165`
- `_move(LatLng center, double zoom)` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:178`
- `_fit(LatLngBounds bounds, EdgeInsets padding, double maxZoom)` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:193`
- `_position(LatLng point, double zoom, bool gesture)` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:233`
- `build(BuildContext context)` — `frontend/lib/features/islamic/widgets/switchable_mosque_map.dart:239`

## BillsScreen — `frontend/lib/features/placeholder_modules/screens/bills_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- `lookup(String providerName)` — `frontend/lib/features/placeholder_modules/screens/bills_screen.dart:15`

## _BillsScreenState — `frontend/lib/features/placeholder_modules/screens/bills_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: State.
Attributes:
- `_controller: AnimationController` — `frontend/lib/features/placeholder_modules/screens/bills_screen.dart:26`
- `_controller: unknown` — `frontend/lib/features/placeholder_modules/screens/bills_screen.dart:75`
- `visibleProviders: final` — `frontend/lib/features/placeholder_modules/screens/bills_screen.dart:89`
- `animation: final` — `frontend/lib/features/placeholder_modules/screens/bills_screen.dart:175`
Methods:
- `initState()` — `frontend/lib/features/placeholder_modules/screens/bills_screen.dart:71`
- `dispose()` — `frontend/lib/features/placeholder_modules/screens/bills_screen.dart:80`
- `build(BuildContext context)` — `frontend/lib/features/placeholder_modules/screens/bills_screen.dart:86`
- `_header()` — `frontend/lib/features/placeholder_modules/screens/bills_screen.dart:204`
- `_portalHero()` — `frontend/lib/features/placeholder_modules/screens/bills_screen.dart:232`

## _ProviderCard — `frontend/lib/features/placeholder_modules/screens/bills_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: StatelessWidget.
Attributes:
- `provider: _BillProvider` — `frontend/lib/features/placeholder_modules/screens/bills_screen.dart:319`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/placeholder_modules/screens/bills_screen.dart:321`

## _BillProvider — `frontend/lib/features/placeholder_modules/screens/bills_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: none.
Attributes:
- `subtitle: String title,` — `frontend/lib/features/placeholder_modules/screens/bills_screen.dart:391`
- `icon: IconData` — `frontend/lib/features/placeholder_modules/screens/bills_screen.dart:392`
- `color: Color tint,` — `frontend/lib/features/placeholder_modules/screens/bills_screen.dart:393`
Methods:
- No application-defined methods extracted.

## DailyLifeScreen — `frontend/lib/features/placeholder_modules/screens/daily_life_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: StatelessWidget.
Attributes:
- None extracted.
Methods:
- `build(BuildContext context)` — `frontend/lib/features/placeholder_modules/screens/daily_life_screen.dart:5`

## EducationScreen — `frontend/lib/features/placeholder_modules/screens/education_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: StatelessWidget.
Attributes:
- None extracted.
Methods:
- `build(BuildContext context)` — `frontend/lib/features/placeholder_modules/screens/education_screen.dart:5`

## HealthScreen — `frontend/lib/features/placeholder_modules/screens/health_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: StatelessWidget.
Attributes:
- None extracted.
Methods:
- `build(BuildContext context)` — `frontend/lib/features/placeholder_modules/screens/health_screen.dart:5`

## IslamicServicesScreen — `frontend/lib/features/placeholder_modules/screens/islamic_services_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: StatelessWidget.
Attributes:
- None extracted.
Methods:
- `build(BuildContext context)` — `frontend/lib/features/placeholder_modules/screens/islamic_services_screen.dart:5`

## ModuleServiceNav — `frontend/lib/features/placeholder_modules/screens/module_service_nav.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: StatelessWidget.
Attributes:
- `selected: String` — `frontend/lib/features/placeholder_modules/screens/module_service_nav.dart:6`
- `accent: Color` — `frontend/lib/features/placeholder_modules/screens/module_service_nav.dart:7`
- `items: final` — `frontend/lib/features/placeholder_modules/screens/module_service_nav.dart:31`
- `item: final` — `frontend/lib/features/placeholder_modules/screens/module_service_nav.dart:43`
- `active: final` — `frontend/lib/features/placeholder_modules/screens/module_service_nav.dart:44`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/placeholder_modules/screens/module_service_nav.dart:28`

## ProfileScreen — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _ProfileScreenState — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: State.
Attributes:
- `_email: String? _displayName,` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:18`
- `_phone: String` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:19`
- `_city: String` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:20`
- `_avatarStyle: int` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:21`
- `user: final` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:25`
- `name: final` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:26`
- `email: final` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:31`
- `scheme: final` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:36`
- `_: unknown` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:245`
- `result: final` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:337`
- `_displayName: unknown` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:347`
- `_email: unknown` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:348`
- `_phone: unknown` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:349`
- `_city: unknown` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:350`
- `settings: final` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:358`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:22`
- `_themeLabel(ThemeMode mode)` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:241`
- `_changePhoto()` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:247`
- `_chooseAvatarStyle()` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:304`
- `_editProfile(String name, String email)` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:335`
- `setState(()` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:346`
- `_showAppearance()` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:353`
- `_showLanguage()` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:406`
- `_openInfo(String title, String body)` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:437`
- `MaterialPageRoute(
      builder: (_)` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:440`
- `_confirmLogout()` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:444`

## _ProfileHeader — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: StatelessWidget.
Attributes:
- `email: String name,` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:480`
- `avatarStyle: int` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:481`
- `onEdit: VoidCallback onBack, onPhoto,` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:482`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:491`

## _Avatar — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: StatelessWidget.
Attributes:
- `style: int` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:612`
- `radius: double` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:613`
- `style: unknown` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:630`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:622`

## _CompletionCard — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: StatelessWidget.
Attributes:
- `city: String name, phone,` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:646`
- `onComplete: VoidCallback` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:647`
- `complete: final` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:656`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:654`

## _SectionTitle — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: StatelessWidget.
Attributes:
- `title: String` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:723`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:725`

## _SettingsGroup — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: StatelessWidget.
Attributes:
- `children: List<Widget>` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:740`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:742`

## _MenuTile — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: StatelessWidget.
Attributes:
- `icon: IconData` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:767`
- `subtitle: String title,` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:768`
- `onTap: VoidCallback` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:769`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:776`

## _ProfileData — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: none.
Attributes:
- `city: String name, email, phone,` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:802`
Methods:
- No application-defined methods extracted.

## _EditProfileScreen — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: StatefulWidget.
Attributes:
- `initial: _ProfileData` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:807`
Methods:
- No application-defined methods extracted.

## _EditProfileScreenState — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: State.
Attributes:
- `_formKey: final` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:814`
- `_city: TextEditingController _name, _email, _phone,` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:815`
- `_name: unknown` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:819`
- `_email: unknown` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:820`
- `_phone: unknown` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:821`
- `_city: unknown` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:822`
- `email: bool` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:898`
Methods:
- `initState()` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:816`
- `dispose()` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:824`
- `build(BuildContext context)` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:833`
- `_field(
    TextEditingController controller,
    String label,
    IconData icon, {
    bool email = false,
  })` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:894`

## _NotificationSettingsScreen — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: StatelessWidget.
Attributes:
- `s: final` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:923`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:921`

## _SecurityScreen — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: StatelessWidget.
Attributes:
- `s: final` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:954`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:952`

## _PrivacyScreen — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: StatelessWidget.
Attributes:
- `s: final` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:995`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:993`

## _ActivityScreen — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: StatelessWidget.
Attributes:
- None extracted.
Methods:
- `build(BuildContext context)` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:1023`

## _AboutScreen — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: StatelessWidget.
Attributes:
- None extracted.
Methods:
- `build(BuildContext context)` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:1048`

## _SimpleInfoScreen — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: StatelessWidget.
Attributes:
- `body: String title,` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:1096`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:1098`

## _SettingsScaffold — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: StatelessWidget.
Attributes:
- `title: String` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:1125`
- `children: List<Widget>` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:1126`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:1128`

## _ActionListTile — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: StatelessWidget.
Attributes:
- `icon: IconData` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:1139`
- `subtitle: String title,` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:1140`
- `destructive: bool` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:1141`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:1148`

## _ActivityTile — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: StatelessWidget.
Attributes:
- `icon: IconData` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:1167`
- `text: String title,` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:1168`
Methods:
- `build(BuildContext context)` — `frontend/lib/features/placeholder_modules/screens/profile_screen.dart:1174`

## SettingsScreen — `frontend/lib/features/placeholder_modules/screens/settings_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: StatelessWidget.
Attributes:
- None extracted.
Methods:
- `build(BuildContext context)` — `frontend/lib/features/placeholder_modules/screens/settings_screen.dart:6`

## TourismScreen — `frontend/lib/features/placeholder_modules/screens/tourism_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: StatelessWidget.
Attributes:
- None extracted.
Methods:
- `build(BuildContext context)` — `frontend/lib/features/placeholder_modules/screens/tourism_screen.dart:5`

## TransportScreen — `frontend/lib/features/placeholder_modules/screens/transport_screen.dart`
Type: Flutter/Dart class; module: placeholder_modules; parent: StatelessWidget.
Attributes:
- None extracted.
Methods:
- `build(BuildContext context)` — `frontend/lib/features/placeholder_modules/screens/transport_screen.dart:5`

## SplashScreen — `frontend/lib/features/splash/screens/splash_screen.dart`
Type: Flutter/Dart class; module: splash; parent: StatefulWidget.
Attributes:
- None extracted.
Methods:
- No application-defined methods extracted.

## _SplashScreenState — `frontend/lib/features/splash/screens/splash_screen.dart`
Type: Flutter/Dart class; module: splash; parent: State.
Attributes:
- `_controller: AnimationController` — `frontend/lib/features/splash/screens/splash_screen.dart:15`
- `_fadeAnimation: Animation<double>` — `frontend/lib/features/splash/screens/splash_screen.dart:16`
- `_scaleAnimation: Animation<double>` — `frontend/lib/features/splash/screens/splash_screen.dart:17`
- `_controller: unknown` — `frontend/lib/features/splash/screens/splash_screen.dart:22`
- `_fadeAnimation: unknown` — `frontend/lib/features/splash/screens/splash_screen.dart:27`
- `_scaleAnimation: unknown` — `frontend/lib/features/splash/screens/splash_screen.dart:31`
- `authProvider: final` — `frontend/lib/features/splash/screens/splash_screen.dart:51`
Methods:
- `initState()` — `frontend/lib/features/splash/screens/splash_screen.dart:18`
- `dispose()` — `frontend/lib/features/splash/screens/splash_screen.dart:39`
- `_initializeApp()` — `frontend/lib/features/splash/screens/splash_screen.dart:45`
- `build(BuildContext context)` — `frontend/lib/features/splash/screens/splash_screen.dart:63`

## PakistanOneApp — `frontend/lib/main.dart`
Type: Flutter/Dart class; module: core; parent: StatelessWidget.
Attributes:
- None extracted.
Methods:
- `build(BuildContext context)` — `frontend/lib/main.dart:15`

## UserModel — `frontend/lib/shared/models/user_model.dart`
Type: Flutter/Dart class; module: core; parent: none.
Attributes:
- `id: String` — `frontend/lib/shared/models/user_model.dart:2`
- `fullName: String` — `frontend/lib/shared/models/user_model.dart:3`
- `email: String` — `frontend/lib/shared/models/user_model.dart:4`
- `role: String?` — `frontend/lib/shared/models/user_model.dart:5`
Methods:
- No application-defined methods extracted.

## AppSnackbar — `frontend/lib/shared/widgets/app_snackbar.dart`
Type: Flutter/Dart class; module: core; parent: none.
Attributes:
- None extracted.
Methods:
- `showSuccess(BuildContext context, String message)` — `frontend/lib/shared/widgets/app_snackbar.dart:6`
- `showError(BuildContext context, String message)` — `frontend/lib/shared/widgets/app_snackbar.dart:9`
- `showInfo(BuildContext context, String message)` — `frontend/lib/shared/widgets/app_snackbar.dart:13`
- `_showSnackbar(BuildContext context, String message, Color backgroundColor, IconData icon)` — `frontend/lib/shared/widgets/app_snackbar.dart:17`

## AuthDivider — `frontend/lib/shared/widgets/auth_divider.dart`
Type: Flutter/Dart class; module: core; parent: StatelessWidget.
Attributes:
- `text: String` — `frontend/lib/shared/widgets/auth_divider.dart:4`
Methods:
- `build(BuildContext context)` — `frontend/lib/shared/widgets/auth_divider.dart:6`

## AuthHeader — `frontend/lib/shared/widgets/auth_header.dart`
Type: Flutter/Dart class; module: core; parent: StatelessWidget.
Attributes:
- `title: String` — `frontend/lib/shared/widgets/auth_header.dart:6`
- `subtitle: String` — `frontend/lib/shared/widgets/auth_header.dart:7`
- `showBackButton: bool` — `frontend/lib/shared/widgets/auth_header.dart:8`
- `dark: final` — `frontend/lib/shared/widgets/auth_header.dart:19`
Methods:
- `build(BuildContext context)` — `frontend/lib/shared/widgets/auth_header.dart:16`

## CustomTextField — `frontend/lib/shared/widgets/custom_text_field.dart`
Type: Flutter/Dart class; module: core; parent: StatelessWidget.
Attributes:
- `label: String` — `frontend/lib/shared/widgets/custom_text_field.dart:6`
- `hintText: String` — `frontend/lib/shared/widgets/custom_text_field.dart:8`
- `controller: TextEditingController` — `frontend/lib/shared/widgets/custom_text_field.dart:9`
- `prefixIcon: IconData?` — `frontend/lib/shared/widgets/custom_text_field.dart:10`
- `keyboardType: TextInputType` — `frontend/lib/shared/widgets/custom_text_field.dart:11`
- `readOnly: bool` — `frontend/lib/shared/widgets/custom_text_field.dart:13`
Methods:
- `build(BuildContext context)` — `frontend/lib/shared/widgets/custom_text_field.dart:25`

## EmptyState — `frontend/lib/shared/widgets/empty_state.dart`
Type: Flutter/Dart class; module: core; parent: StatelessWidget.
Attributes:
- `icon: IconData` — `frontend/lib/shared/widgets/empty_state.dart:6`
- `title: String` — `frontend/lib/shared/widgets/empty_state.dart:7`
- `subtitle: String` — `frontend/lib/shared/widgets/empty_state.dart:8`
Methods:
- `build(BuildContext context)` — `frontend/lib/shared/widgets/empty_state.dart:16`

## GoogleButton — `frontend/lib/shared/widgets/google_button.dart`
Type: Flutter/Dart class; module: core; parent: StatefulWidget.
Attributes:
- `text: String` — `frontend/lib/shared/widgets/google_button.dart:9`
Methods:
- No application-defined methods extracted.

## _GoogleButtonState — `frontend/lib/shared/widgets/google_button.dart`
Type: Flutter/Dart class; module: core; parent: State.
Attributes:
- `_busy: bool` — `frontend/lib/shared/widgets/google_button.dart:18`
- `result: final` — `frontend/lib/shared/widgets/google_button.dart:30`
- `success: final` — `frontend/lib/shared/widgets/google_button.dart:54`
Methods:
- `build(BuildContext context)` — `frontend/lib/shared/widgets/google_button.dart:19`

## LoadingIndicator — `frontend/lib/shared/widgets/loading_indicator.dart`
Type: Flutter/Dart class; module: core; parent: StatelessWidget.
Attributes:
- `color: Color?` — `frontend/lib/shared/widgets/loading_indicator.dart:6`
- `size: double` — `frontend/lib/shared/widgets/loading_indicator.dart:7`
Methods:
- `build(BuildContext context)` — `frontend/lib/shared/widgets/loading_indicator.dart:14`

## PakistanOneLogo — `frontend/lib/shared/widgets/pakistan_one_logo.dart`
Type: Flutter/Dart class; module: core; parent: StatelessWidget.
Attributes:
- `size: double` — `frontend/lib/shared/widgets/pakistan_one_logo.dart:5`
- `showText: bool` — `frontend/lib/shared/widgets/pakistan_one_logo.dart:6`
Methods:
- `build(BuildContext context)` — `frontend/lib/shared/widgets/pakistan_one_logo.dart:9`

## PasswordTextField — `frontend/lib/shared/widgets/password_text_field.dart`
Type: Flutter/Dart class; module: core; parent: StatefulWidget.
Attributes:
- `label: String` — `frontend/lib/shared/widgets/password_text_field.dart:6`
- `hintText: String` — `frontend/lib/shared/widgets/password_text_field.dart:7`
- `controller: TextEditingController` — `frontend/lib/shared/widgets/password_text_field.dart:8`
Methods:
- No application-defined methods extracted.

## _PasswordTextFieldState — `frontend/lib/shared/widgets/password_text_field.dart`
Type: Flutter/Dart class; module: core; parent: State.
Attributes:
- `_obscureText: bool` — `frontend/lib/shared/widgets/password_text_field.dart:24`
- `_obscureText: unknown` — `frontend/lib/shared/widgets/password_text_field.dart:28`
Methods:
- `_toggleVisibility()` — `frontend/lib/shared/widgets/password_text_field.dart:25`
- `setState(()` — `frontend/lib/shared/widgets/password_text_field.dart:27`
- `build(BuildContext context)` — `frontend/lib/shared/widgets/password_text_field.dart:31`

## PrimaryButton — `frontend/lib/shared/widgets/primary_button.dart`
Type: Flutter/Dart class; module: core; parent: StatelessWidget.
Attributes:
- `text: String` — `frontend/lib/shared/widgets/primary_button.dart:6`
- `onPressed: VoidCallback?` — `frontend/lib/shared/widgets/primary_button.dart:7`
- `isLoading: bool` — `frontend/lib/shared/widgets/primary_button.dart:8`
- `isDisabled: bool` — `frontend/lib/shared/widgets/primary_button.dart:9`
- `actuallyDisabled: bool` — `frontend/lib/shared/widgets/primary_button.dart:21`
Methods:
- `build(BuildContext context)` — `frontend/lib/shared/widgets/primary_button.dart:18`

## SecureInfoBox — `frontend/lib/shared/widgets/secure_info_box.dart`
Type: Flutter/Dart class; module: core; parent: StatelessWidget.
Attributes:
- `primaryColor: final` — `frontend/lib/shared/widgets/secure_info_box.dart:8`
Methods:
- `build(BuildContext context)` — `frontend/lib/shared/widgets/secure_info_box.dart:5`
