# PakistanOne backend class diagram (code snapshot, 12 December 2026)

This is one integrated view of the currently implemented authentication, dashboard/news, government, finance/bills, and e-identity/document persistence models. The names in boxes are Mongoose model names, except Shortcut, Bill, Entry, Budget, Goal, DocumentReference, and DocumentFile, which name embedded schemas or nested objects for readable UML. No `Payment` or `NewsArticle` persistence class exists in these backend modules. News is fetched and normalized by `backend/api-gateway/nearbyNews.js`; marking a bill paid updates a bill and adds an expense entry, and does not execute a payment.

```mermaid
classDiagram
direction LR
namespace SharedAuthDashboard {
  class User {
    +ObjectId _id
    +String fullName
    +String email
    +String password
    +String googleId
    +String role
    +Boolean isVerified
    +Number failedLoginAttempts
    +Date lockUntil
    +Date lastLogin
    +Date createdAt
    +Date updatedAt
  }
  class UserPersonalization {
    +ObjectId userId
    +Shortcut[] recentServices
    +Shortcut[] savedServices
  }
  class Shortcut {
    +String key
    +String module
    +String title
    +String subtitle
    +String kind
    +String targetId
    +String iconKey
    +Date lastOpenedAt
    +Date savedAt
  }
  class ServiceRequest {
    +ObjectId userId
    +String title
    +String category
    +String description
    +String audience
    +String[] features
    +String priority
    +String location
    +String notes
    +Boolean mayContact
    +String status
  }
  class Otp {
    +ObjectId userId
    +String otpCode
    +Date expiresAt
  }
}
namespace FinanceBills {
  class FinanceBook {
    +ObjectId userId
    +Bill[] bills
    +Entry[] entries
    +Budget[] budgets
    +Goal[] goals
  }
  class Bill {
    +String category
    +String provider
    +String reference
    +Number amount
    +Date dueDate
    +Boolean repeatMonthly
    +Boolean reminder
    +Date paidAt
    +Number lastPaidAmount
  }
  class Entry {
    +String kind
    +String category
    +Number amount
    +String note
    +Date happenedAt
    +String billId
  }
  class Budget {
    +String category
    +Number limit
  }
  class Goal {
    +String name
    +Number target
    +Number saved
  }
  class PaymentPlaceCache {
    +String area
    +Mixed[] places
    +Date fetchedAt
  }
}
namespace Government {
  class GovernmentService {
    +String serviceId
    +String title
    +String department
    +String category
    +String serviceType
    +String[] requiredDocuments
    +String[] workflow
    +String officialLink
  }
  class GovernmentOffice {
    +String name
    +String department
    +String address
    +String city
    +String[] servicesSupported
    +String locationStatus
  }
  class GovernmentApplication {
    +String userId
    +String serviceId
    +String officeId
    +String trackingId
    +String status
    +Mixed submittedData
    +String identityConsentId
    +DocumentReference[] documentReferences
  }
  class DocumentReference {
    +String documentId
    +String type
    +String displayName
  }
  class OfficeFeedback {
    +String userId
    +ObjectId officeId
    +String serviceId
    +Boolean visited
    +String serviceAvailable
    +String locationCorrect
    +String reviewStatus
  }
  class GovernmentServiceSnapshot {
    +String serviceId
    +String sourceKey
    +String sourceName
    +Mixed payload
    +Mixed fieldMeta
    +Date lastSuccessAt
  }
  class CrawlerRun {
    +String sourceKey
    +String sourceName
    +String status
    +Date startedAt
    +Date completedAt
  }
}
namespace IdentityDocuments {
  class EIdentityProfile {
    +String userId
    +Number schemaVersion
    +Object personalInfo
    +Object nationalIdentity
    +Object contactInfo
  }
  class IdentityDocument {
    +String userId
    +String type
    +String displayName
    +String dedupeKey
    +DocumentFile[] files
    +Mixed extractedData
    +String verificationStatus
    +Object cnicReview
    +Date retentionExpiresAt
  }
  class DocumentFile {
    +String publicId
    +String resourceType
    +String format
    +String originalName
    +Number bytes
  }
  class DocumentConsent {
    +String userId
    +String serviceId
    +ObjectId[] documentIds
    +String purpose
    +Date expiresAt
    +Date usedAt
  }
  class IdentityNotification {
    +String userId
    +String type
    +String title
    +String message
    +ObjectId documentId
    +String dedupeKey
    +Date readAt
  }
}
User "1" --> "0..1" UserPersonalization : userId
UserPersonalization "1" *-- "0..*" Shortcut : recentServices / savedServices
User "1" --> "0..*" ServiceRequest : userId
User "1" --> "0..*" Otp : userId (ObjectId ref)
User "1" --> "0..1" FinanceBook : userId
FinanceBook "1" *-- "0..*" Bill : bills
FinanceBook "1" *-- "0..*" Entry : entries
FinanceBook "1" *-- "0..*" Budget : budgets
FinanceBook "1" *-- "0..*" Goal : goals
Entry "0..*" --> "0..1" Bill : billId (string, optional)
User "1" --> "0..1" EIdentityProfile : userId (string)
User "1" --> "0..*" IdentityDocument : userId (string)
User "1" --> "0..*" DocumentConsent : userId (string)
User "1" --> "0..*" IdentityNotification : userId (string)
IdentityDocument "1" *-- "0..*" DocumentFile : files
DocumentConsent "0..*" --> "1..*" IdentityDocument : documentIds (ObjectId refs)
IdentityNotification "0..*" --> "0..1" IdentityDocument : documentId (ObjectId ref)
User "1" --> "0..*" GovernmentApplication : userId (string)
User "1" --> "0..*" OfficeFeedback : userId (string)
GovernmentApplication "0..*" --> "1" GovernmentService : serviceId (string)
GovernmentApplication "0..*" --> "0..1" GovernmentOffice : officeId (string)
GovernmentApplication "1" *-- "0..*" DocumentReference : documentReferences
GovernmentApplication "0..*" --> "0..1" DocumentConsent : identityConsentId (string)
OfficeFeedback "0..*" --> "1" GovernmentOffice : officeId (ObjectId, no ref)
OfficeFeedback "0..*" --> "1" GovernmentService : serviceId (string)
GovernmentServiceSnapshot "0..*" --> "1" GovernmentService : serviceId (string)
GovernmentOffice "0..*" -- "0..*" GovernmentService : servicesSupported (strings)
```

## Code trace

| UML boxes | Backend files |
|---|---|
| User, UserPersonalization, Shortcut, ServiceRequest, Otp | `backend/services/auth-service/src/models/{User,UserPersonalization,ServiceRequest,Otp}.js` |
| FinanceBook, Bill, Entry, Budget, Goal, PaymentPlaceCache | `backend/services/auth-service/src/models/{FinanceBook,PaymentPlaceCache}.js` |
| GovernmentService, GovernmentOffice, GovernmentApplication, DocumentReference, OfficeFeedback, GovernmentServiceSnapshot, CrawlerRun | `backend/services/government-service/models/` files with corresponding model names; DocumentReference is nested in `GovernmentApplication.js` |
| EIdentityProfile, IdentityDocument, DocumentFile, DocumentConsent, IdentityNotification | `backend/services/identity-service/models/` files with corresponding model names; DocumentFile is nested in `IdentityDocument.js` |

The diagram shows selected fields to remain legible. Open the linked model file for the full schema, constraints, defaults, indexes and `timestamps` fields. The embedded finance schemas have actual `_id` and timestamp fields supplied by Mongoose. Shortcut has `{ _id: false }`. The untracked finance files were present in the local working tree on this date.

## Reading and extending the diagram

- Three compartments normally contain class name, attributes, and operations. Here operations are omitted because these models declare no instance methods; route handlers and service functions are separate JavaScript modules, not model operations. `+` indicates the exposed schema property in this view, not a claim that JavaScript enforces public visibility.
- A solid line is an association. Multiplicity beside an end describes how many instances can participate. A filled diamond means embedded ownership: deleting the containing document removes its embedded records. Do not use inheritance or aggregation without corresponding code semantics.
- Cross-service `userId`, `serviceId`, `officeId`, and `identityConsentId` strings are logical links, not MongoDB `ref` declarations or enforced foreign keys. The diagram labels these explicitly. Only `DocumentConsent.documentIds` and `IdentityNotification.documentId` have identity-document `ref` declarations in these modules. Finance uses an ObjectId `ref: 'User'` within the auth service.
- The single shared User box is the authentication model. Other services store its identifier as a string, not a second User model. Add friends' health, alerts, education, and Islamic boxes as namespaces connected to this same User where the code actually stores its ID. Avoid duplicating User in each namespace.
- News has no persistent backend class in the current implementation. `nearbyNews.js` normalizes fetched article objects at the API gateway; `UserPersonalization` stores dashboard shortcuts. PaymentPlaceCache stores lookup results and is independent of FinanceBook.
- Some links are IDs rather than typed `ref` relationships. Their target and cardinality reflect intended usage; MongoDB does not enforce referential integrity. In particular, the cross-service links and `Entry.billId` need application-level validation. `GovernmentApplication.officeId` is a string while `OfficeFeedback.officeId` is an ObjectId.

## Method and communication view

The following is a second view of the **same backend**. `ApplicationService`, `IGovernmentProvider`, and `MockNadraProvider` are real JavaScript classes. The other boxes are existing modules exporting functions, marked `<<module>>`; they are not fabricated classes or instance methods. Dashed arrows mean a source module calls or imports the target. This view deliberately keeps API and persistence responsibilities distinct.

```mermaid
classDiagram
direction LR
class applicationController {
  <<module>>
  +prepareApplication(req,res)
  +submitApplication(req,res)
  +getApplicationByTrackingId(req,res)
  +getApplicationsByUser(req,res)
}
class ApplicationService {
  +IGovernmentProvider provider
  +prepareApplication(userId,payload,authorization)
  +submitApplication(userId,serviceId,officeId,submittedData)
  +getApplicationByTrackingId(trackingId,requestingUserId)
  +getApplicationsByUser(userId)
}
class identityClient {
  <<module>>
  +validateDocumentConsent(request)
}
class documentVaultController {
  <<module>>
  +createConsent(req,res)
  +validateConsent(req,res)
  +createDocument(req,res)
}
class documentVaultService {
  <<module>>
  +createConsent(userId,selection)
  +validateConsent(userId,selection)
  +createDocument(userId,body,files)
}
class documentRepository {
  <<module>>
  +createConsent(data)
  +findConsent(id,userId)
  +findOwnedIds(ids,userId)
  +markConsentUsed(id)
}
class serviceRepository {
  <<module>>
  +findByServiceId(serviceId)
}
class applicationRepository {
  <<module>>
  +create(data)
  +findByTrackingId(trackingId)
  +findByUserId(userId)
}
class IGovernmentProvider {
  +submitApplication(serviceId,submittedData)
  +getStatus(providerReference)
}
class MockNadraProvider {
  +submitApplication(serviceId,submittedData)
  +getStatus(providerReference)
}
applicationController ..> ApplicationService : calls
ApplicationService ..> serviceRepository : reads service
ApplicationService ..> applicationRepository : stores application
ApplicationService ..> identityClient : validates consent over HTTP
identityClient ..> documentVaultController : POST internal validate endpoint
documentVaultController ..> documentVaultService : calls
documentVaultService ..> documentRepository : reads and updates documents
ApplicationService --> IGovernmentProvider : provider
IGovernmentProvider <|-- MockNadraProvider
```

The arrows across `identityClient` and `documentVaultController` describe an **HTTP request**, not a direct JavaScript call; the identity route and controller receive it. The provider in this checkout is `MockNadraProvider`, so `submitApplication` does not prove integration with a real government authority. `prepareApplication` validates selected documents and saves a locally prepared application. The model does not itself call a different model's method.

Other existing behavior should be explained from these files rather than invented as model methods:

| Workflow | Actual call and data path | Code to open |
|---|---|---|
| Dashboard shortcuts | Personalization controller takes authenticated `req.user._id`, gets/creates `UserPersonalization`, modifies embedded `Shortcut` arrays, then saves. | `backend/services/auth-service/src/controllers/personalizationController.js`; `src/models/UserPersonalization.js` |
| Finance and bills | Finance route reads or updates the authenticated user's `FinanceBook`. The mark-paid route updates embedded `Bill` and pushes an `Entry`; it never calls a payment provider. | `backend/services/auth-service/src/routes/financeRoutes.js`; `src/models/FinanceBook.js` |
| Nearby payment places | Route calls `searchPaymentPlaces`, keeps an in-memory query cache, and writes `PaymentPlaceCache` for fallback. | `backend/services/auth-service/src/routes/paymentPlacesRoutes.js`; `src/services/paymentPlacesService.js` |
| News | Gateway's `createNewsRouter` fetches feeds, normalizes article objects, filters by area and serves a preview. Cached articles are in process memory, with no article Mongoose model. | `backend/api-gateway/nearbyNews.js`; `backend/api-gateway/server.js` |
| Government application | Controller calls `ApplicationService`; service reads `GovernmentService`, optionally calls identity's consent validation via HTTP, and saves `GovernmentApplication` through repositories. | `backend/services/government-service/controllers/applicationController.js`; `services/applicationService.js`; `integrations/identityClient.js` |
| Document vault | Document controller calls vault service; service uploads files, saves `IdentityDocument`, creates/validates `DocumentConsent`, and updates `EIdentityProfile` for CNIC extracted data. | `backend/services/identity-service/controllers/documentVaultController.js`; `services/documentVaultService.js`; `repositories/documentRepository.js` |

### Corrections and limits to explain honestly

- `+` in the persistence view is a display convention, not enforced JavaScript visibility. `Shortcut`, `Bill`, `Entry`, `Budget`, `Goal`, `DocumentReference`, and `DocumentFile` are embedded structures, not independently exported model classes.
- The cross-service arrows are **logical identifier associations**. A `String userId` in government or identity is not a Mongoose `ref: 'User'`, and those services do not call the User model. Likewise, `OfficeFeedback.officeId` is an ObjectId without a `ref` declaration. Cardinalities describe intended records, not database-enforced constraints.
- Do not add `Payment`, `NewsArticle`, `Dashboard`, or a shared `BaseUser` model merely for the diagram. They have no matching backend persistence class. If the supervisor asks for one class box with methods, open `ApplicationService` or `MockNadraProvider`; if they ask for a data class, open a model file.
- The following complete-system extension adds health, alerts, education, and Islamic models. Multiple related views share one `User` identity; they are not disconnected copies of the application.

For a supervisor presentation, follow one concrete path: User → FinanceBook → Bill and Entry (recording a paid bill), or User → GovernmentApplication → GovernmentService, with DocumentConsent → IdentityDocument for permitted documents. Open the corresponding source files from the trace above. A sequence diagram is still the precise UML view for the order of runtime messages; a class diagram shows static structure and dependencies.

UML notation is grounded in the [OMG UML 2.5.1 specification](https://www.omg.org/spec/UML/2.5.1/About-UML), especially the class, property, association, multiplicity, and generalization sections. UML itself does not prescribe a fixed page layout or a mandatory number of attributes per box; selective display and consistent labeling improve readability.

## Complete-system extension: shared identity and service boundaries

This small overview connects the domain views below to the original diagram. Each `ownerId` or `userId` in a separate service is an identifier from auth, not a duplicate User object. The gateway forwards HTTP; it does not invoke Mongoose methods in another process. `readSession` in `backend/shared/authSession.js` calls the auth service's `/api/auth/internal/session` endpoint to resolve an account.

```mermaid
flowchart TB
  Client["Flutter client"] --> Gateway["API gateway"]
  Gateway --> Auth["Auth: User, personalization, finance"]
  Gateway --> Government["Government: services, offices, applications"]
  Gateway --> Identity["Identity: profile, documents, consent"]
  Gateway --> Health["Health: facilities, medicines, feedback"]
  Gateway --> Education["Education: Institute"]
  Gateway --> Alerts["Alerts: announcements, SOS, networks"]
  Gateway --> Islamic["Islamic: mosque, timings, subscriptions, content"]
  Government -->|"consent validation HTTP"| Identity
  Government -->|"session HTTP"| Auth
  Identity -->|"session HTTP"| Auth
  Alerts -->|"session HTTP"| Auth
  Gateway -->|"news feeds and preview"| News["External news sources"]
```

The diagram represents important application paths, not a claim that every service uses the same auth middleware. Inspect each route for its actual authentication behavior. In particular, education and many public catalog queries need no User association.

## Health domain

```mermaid
classDiagram
direction LR
class User {
  +ObjectId _id
}
class HealthFacility {
  +String facilityId
  +String category
  +String name
  +String city
  +String address
  +Number latitude
  +Number longitude
  +String[] sourceUrls
  +Date lastCrawledAt
}
class Hospital {
  +String hospitalId
  +String name
  +String city
  +String website
  +String[] services
  +Number latitude
  +Number longitude
}
class Medicine {
  +String formula
  +String productName
  +String registrationNumber
  +String manufacturer
  +String packSize
  +Number price
  +String barcode
}
class MedicineFeedback {
  +ObjectId medicine
  +String userId
  +Number rating
  +String feedback
}
Medicine "1" <-- "0..*" MedicineFeedback : medicine (Mongoose ref)
User "1" <-- "0..*" MedicineFeedback : userId (string, unverified)
```

`HealthFacility` and `Hospital` are **separate collections with overlapping fields**, not a UML parent/subclass pair. Do not draw inheritance. `HealthFacility` covers categories including hospital, clinic, pharmacy, laboratory, and emergency. `MedicineFeedback` is the only health model here with a user ID. The feedback controller currently accepts `userId` from the request body; the model's association does **not** establish authenticated ownership. A planned blood-donation request is not represented by a backend model in this checkout and must not be added as implemented.

**Code:** `backend/services/health-service/models/{HealthFacility,Hospital,Medicine,MedicineFeedback}.js`; `controllers/{healthFacilityController,hospitalController,medicineController,medicineFeedbackController,healthAssistantController}.js`; `services/{healthFacilityService,hospitalService,healthAssistantService}.js`. `healthAssistantService.answerQuestion(question, dependencies)` retrieves health data for an answer; its module is not a Mongoose class.

## Alerts and safety domain

```mermaid
classDiagram
direction LR
class User {
  +ObjectId _id
}
class Announcement {
  +String ownerId
  +String submissionKey
  +String kind
  +String category
  +String title
  +String audience
  +String status
  +Point location
  +Attachment[] attachments
  +Map verificationVotes
}
class AlertInteraction {
  +ObjectId announcementId
  +String actorId
  +String kind
  +String text
  +Number rating
  +String status
}
class SafetyNetwork {
  +String ownerId
  +Number revision
  +Contact[] contacts
}
class SosSession {
  +String ownerId
  +String key
  +Boolean shareLocation
  +String status
  +Date expiresAt
  +Recipient[] recipients
  +Location location
}
class VerificationNetwork {
  +String _id
  +Member[] members
}
class AlertDevice {
  +String _id
  +String ownerId
  +Point nearbyLocation
  +Date nearbyExpiresAt
}
class AlertPreferences {
  +String _id
  +Boolean pushEnabled
  +Boolean locationEnabled
  +Date historyHiddenBefore
  +Place[] places
}
User "1" --> "0..*" Announcement : ownerId string
User "1" --> "0..*" AlertInteraction : actorId string
User "1" --> "0..1" SafetyNetwork : ownerId string
User "1" --> "0..*" SosSession : ownerId string
User "1" --> "0..*" AlertDevice : ownerId string
User "1" --> "0..1" AlertPreferences : _id string
User "1" --> "0..1" VerificationNetwork : _id string
Announcement "1" <-- "0..*" AlertInteraction : announcementId ref
SafetyNetwork "1" *-- "2..5" Contact : contacts (service validation)
SosSession "1" *-- "0..*" Recipient : recipients snapshot
```

`Contact`, `Recipient`, `Location`, `Point`, `Attachment`, `Place`, and `Member` denote nested schemas/objects in the corresponding model files; these are not top-level Mongoose models. `AlertPreferences._id` and `VerificationNetwork._id` are string keys used for the account. `SafetyNetwork` stores accepted contact links; a new `SosSession` snapshots recipients from it. Announcement interactions belong to an announcement via an actual Mongoose `ref`. The `2..5` contact constraint is applied by `sosService.start` and network validation, not by a Mongoose relationship.

**Code:** `backend/services/alerts-service/src/models/*.js`; `services/{announcementService,alertInteractions,announcementDiscovery,announcementPush,safetyNetwork,sosService,verificationNetwork}.js`. Relevant exported operations include `announcementService.submit/transition/review`, `sosService.start/updateLocation/end/inbox`, `safetyNetwork.replace/changeLink`, and `verificationNetwork.vote`. Announcements can trigger push delivery to eligible devices; SOS records in-app eligible recipients and exposes manual call/SMS channels. Do not describe an SMS as sent by `sosService.start`.

## Education domain

```mermaid
classDiagram
direction LR
class Institute {
  +String name
  +String category
  +String address
  +String city
  +Number latitude
  +Number longitude
  +Program[] programs
  +Scholarship[] scholarships
  +AdmissionUpdate[] admissionUpdates
  +FeeStructure feeStructure
  +ScrapingMetadata scrapingMetadata
  +DataSource source
}
class Program {
  +String name
  +String field
  +MeritFormula meritFormula
  +FeeDetails feeDetails
  +DataSource source
}
class Scholarship {
  +String name
  +String type
  +String awardType
  +Date deadline
  +DataSource source
}
class AdmissionUpdate {
  +String updateType
  +String title
  +Date eventDate
  +String sourceUrl
}
class DataSource {
  +String sourceType
  +String sourceTitle
  +String sourceUrl
  +Date lastVerifiedAt
}
Institute "1" *-- "0..*" Program : programs
Institute "1" *-- "0..*" Scholarship : scholarships
Institute "1" *-- "0..*" AdmissionUpdate : admissionUpdates
Institute "1" *-- "0..1" DataSource : source
Program "1" *-- "0..1" DataSource : source
Scholarship "1" *-- "0..1" DataSource : source
```

`Institute` is the **only exported education Mongoose model**. The other boxes are embedded schemas declared in `backend/services/education-service/src/models/Institute.js`; `DataSource` is reused as a nested schema, not a separately queried collection. The same file also defines `MeritFormula`, `FeeDetails`, `FeeStructure`, `Timings`, `ClosingMerit`, and `ScrapingMetadata`; show their attributes from the source when the supervisor asks for detail. The controller's `getNearbyInstitutes` computes distance from stored coordinates. `refreshComsatsAdmissionData` calls the COMSATS updater; `educationAIController.askAI` is an endpoint, not an `Institute` instance method. There is no stored student/profile association in this model.

## Islamic domain

```mermaid
classDiagram
direction LR
class User {
  +ObjectId _id
}
class Mosque {
  +String name
  +String address
  +Point location
  +ObjectId registeredBy
  +Boolean isActive
}
class MosqueManager {
  +ObjectId mosque
  +ObjectId user
  +String status
  +Number averageRating
  +Number ratingCount
  +Boolean isActive
}
class JamaatTiming {
  +ObjectId mosque
  +ObjectId manager
  +Date date
  +String fajr
  +String dhuhr
  +String asr
  +String maghrib
  +String isha
  +Boolean isActive
}
class ManagerRating {
  +ObjectId manager
  +ObjectId mosque
  +ObjectId userId
  +Number rating
}
class SilentModeSubscription {
  +ObjectId userId
  +ObjectId mosque
  +Boolean isEnabled
  +Number notifyBeforeMinutes
  +Number restoreAfterMinutes
}
class PrayerTiming {
  +Number month
  +Number day
  +String subhSadiq
  +String sunrise
  +String maghrib
  +String isha
}
class Azkar {
  +String category
  +Number order
  +String title
  +String arabic
  +Number repeatCount
}
class AsmaUlHusna {
  +Number number
  +String arabic
  +String transliteration
  +String meaningEnglish
}
class ProphetName {
  +Number order
  +String name
  +String arabic
  +String reference
}
User "1" --> "0..*" Mosque : registeredBy ObjectId
User "1" --> "0..*" MosqueManager : user ObjectId
User "1" --> "0..*" ManagerRating : userId ObjectId
User "1" --> "0..*" SilentModeSubscription : userId ObjectId
Mosque "1" <-- "0..*" MosqueManager : mosque ref
Mosque "1" <-- "0..*" JamaatTiming : mosque ref
MosqueManager "1" <-- "0..*" JamaatTiming : manager ref
MosqueManager "1" <-- "0..*" ManagerRating : manager ref
Mosque "1" <-- "0..*" ManagerRating : mosque ref
Mosque "1" <-- "0..*" SilentModeSubscription : mosque ref
```

All nine boxes above are exported models in `backend/services/islamic-service/src/models/`. `Mosque.registeredBy` and `MosqueManager.user` declare `ref: 'User'`, but the User model is owned by the auth service; these declarations alone do not establish cross-service `populate()` or a foreign key. `ManagerRating.userId` and `SilentModeSubscription.userId` have no `ref`. `JamaatTiming` links an approved manager to a mosque and date. `PrayerTiming`, `Azkar`, `AsmaUlHusna`, and `ProphetName` are standalone reference content, so inventing a link to User would be inaccurate. `qiblaService.calculateQiblaDirection` computes a direction with no Qibla database class. Silent-mode subscriptions store preferences; the mobile platform performs the device sound-mode change.

**Behavior files:** `controllers/{mosqueController,mosqueManagerController,jamaatTimingController,managerRatingController,silentModeSubscriptionController,prayerTimingController,qiblaController}.js`; `services/{jamaatTimingService,qiblaService}.js`. Controllers query or update the model names shown; `jamaatTimingService` contains date and prayer validation.

## How to narrate the complete backend

1. Flutter sends a request to the gateway. The gateway either handles news itself or proxies to the selected service; the target's route/controller performs its own checks.
2. On protected service routes, the service obtains an account ID from the auth session check. Other public endpoints can query content without creating any User record in their own database.
3. The controller calls a service function/class or directly queries a Mongoose model, as shown by the behavior files above. Services construct queries, validate data, perform external calls where implemented, and save documents through repositories or models.
4. Relations inside a document (for example Institute → Program, FinanceBook → Bill, SafetyNetwork → Contact) are embedded. `ref` fields are stored ObjectIds. Cross-service IDs need explicit HTTP calls when data from the other service is needed, as in the government → identity consent path.
5. A response flows back through the service and gateway to Flutter. Background work, such as announcement push, document retention, and crawlers, runs outside a single user request; do not draw it as a synchronous model method.

**Authentication and AI paths:** `Otp` is a real auth Mongoose model with a TTL on `expiresAt`; `authController` handles registration, login, OTP verification and password reset. For the government assistant, `assistantService.classifyAndFetch` calls `integrations/aiClient.js`, which calls the Python AI service (`backend/services/ai-service/app.py`), then resolves a matching `GovernmentService` through `serviceCatalogService`. The scikit-learn classifier artifacts in `model/` are not Mongoose classes. Education's `educationAIController.askAI` delegates to `services/ai/educationAIService.js`; it is a separate path from the government classifier. These API/module interactions belong in a sequence diagram, not as fake operations on User or Institute.

**Important limitations:** A class diagram cannot encode the full order of every call. Keep the integrated data and method views here for structure, and use the corresponding sequence/activity diagrams for exact runtime order, error paths, and asynchronous delivery. This document records the local working tree on 12 December 2026; some files are uncommitted, so a supervisor checking a different Git branch may see a different implementation.

## Operations: what the backend actually declares

**Why the model boxes have no custom methods:** Most schemas end with `mongoose.model(...)` and declare fields and indexes only. They do not call `schema.methods.*`, `schema.statics.*`, or define class methods. Their instances receive Mongoose operations such as `save()`, and their models receive `find()`, `findOne()`, `create()`, and `updateOne()` from Mongoose. Those inherited library operations are invoked by the application's routes, controllers, services, and repositories. Writing `+submitApplication()` inside `GovernmentApplication` or `+start()` inside `SosSession` would falsely claim those methods exist on those models. The boxes below put each operation on the actual **module** or real JavaScript class that owns it.

```mermaid
classDiagram
direction LR
class authController {
  <<module>>
  +registerUser(req,res)
  +loginUser(req,res)
  +googleLogin(req,res)
  +verifyOtp(req,res)
  +resetPassword(req,res)
  +getUserProfile(req,res)
}
class personalizationController {
  <<module>>
  +getPersonalization(req,res)
  +addRecentService(req,res)
  +saveService(req,res)
  +submitServiceRequest(req,res)
}
class financeRoutes {
  <<Express router>>
  +GET finance overview
  +POST bill
  +POST mark bill paid
  +POST entry
  +PUT budget
  +POST goal
  +POST contribute to goal
}
class paymentPlacesService {
  <<module>>
  +searchPaymentPlaces(location)
  +buildQuery(latitude,longitude)
}
class User {
  <<Mongoose model>>
  +String email
  +String password
}
class UserPersonalization {
  <<Mongoose model>>
  +Shortcut[] recentServices
  +Shortcut[] savedServices
}
class FinanceBook {
  <<Mongoose model>>
  +Bill[] bills
  +Entry[] entries
  +Budget[] budgets
  +Goal[] goals
}
authController ..> User : Mongoose queries
personalizationController ..> UserPersonalization : findOneAndUpdate / save
financeRoutes ..> FinanceBook : Mongoose queries
```

`financeRoutes` names an Express router module; HTTP verbs are route operations, not exported functions with those names. Its bill-paid handler sets `Bill.paidAt` and pushes an expense `Entry`. Payment-place routes call `paymentPlacesService.searchPaymentPlaces` and persist fallback results in `PaymentPlaceCache`. Open `backend/services/auth-service/src/routes/financeRoutes.js` and `paymentPlacesRoutes.js` for the actual route handlers.

```mermaid
classDiagram
direction LR
class governmentAssistantService {
  <<module>>
  +classifyAndFetch(message)
}
class serviceCatalogService {
  <<module>>
  +listServices(filters)
  +getServiceById(serviceId)
}
class officeService {
  <<module>>
  +getNearbyOffices(lat,lng,serviceId)
}
class officeFeedbackService {
  <<module>>
  +submit(userId,officeId,data)
  +summary(officeId,serviceId)
}
class applicationService {
  <<real class: ApplicationService>>
  +prepareApplication(userId,payload,authorization)
  +submitApplication(userId,serviceId,officeId,submittedData)
  +getApplicationsByUser(userId)
}
class documentVaultService {
  <<module>>
  +createDocument(userId,body,files)
  +listDocuments(userId)
  +extendDocument(userId,id)
  +deleteDocument(userId,id)
  +createConsent(userId,selection)
  +validateConsent(userId,selection)
}
class eIdentityService {
  <<module>>
  +createProfile(userId,data)
  +getProfile(userId)
  +updateProfile(userId,data)
  +getInternalProfileDto(userId)
}
governmentAssistantService ..> serviceCatalogService : matched service
applicationService ..> documentVaultService : consent check via HTTP controller
```

The last dashed link abbreviates the actual chain `ApplicationService → identityClient.validateDocumentConsent → HTTP → documentVaultController.validateConsent → documentVaultService.validateConsent`. `ApplicationService` is a real class in `backend/services/government-service/services/applicationService.js`; the labels for other service boxes are exported module functions from their corresponding files. `officeFeedbackService` also exports an error type; the core operations above are those used for feedback.

```mermaid
classDiagram
direction LR
class healthFacilityService {
  <<module>>
  +getFacilitiesByCategory(category)
  +getFacilityById(facilityId)
}
class hospitalService {
  <<module>>
  +listHospitals()
}
class healthAssistantService {
  <<module>>
  +answerQuestion(question,dependencies)
  +retrieve(question)
}
class medicineFeedbackController {
  <<module>>
  +submitMedicineFeedback(req,res)
  +getMedicineFeedback(req,res)
  +getBestRatedMedicines(req,res)
}
class HealthFacility {
  <<Mongoose model>>
  +String facilityId
  +String category
}
class MedicineFeedback {
  <<Mongoose model>>
  +ObjectId medicine
  +Number rating
}
healthFacilityService ..> HealthFacility : reads
medicineFeedbackController ..> MedicineFeedback : upserts / reads
```

Health's `medicineController.searchMedicines/getMedicineByBarcode` queries `Medicine`; `hospitalService.listHospitals` reads `Hospital`. The controller accepts a user ID in the feedback body, so its model association is not proof that the authenticated user submitted it. The health assistant's retrieval and answer functions are not methods on a facility.

```mermaid
classDiagram
direction LR
class educationController {
  <<module>>
  +getInstitutesByCategory(req,res)
  +getNearbyInstitutes(req,res)
  +getInstituteById(req,res)
  +getBestOptions(req,res)
  +refreshComsatsAdmissionData(req,res)
}
class educationAIController {
  <<module>>
  +askAI(req,res)
}
class educationAIService {
  <<module>>
  +askEducationAI(question)
}
class Institute {
  <<Mongoose model>>
  +Program[] programs
  +Scholarship[] scholarships
}
educationController ..> Institute : queries / updates
educationAIController ..> educationAIService : calls
```

`educationController` directly queries `Institute` and calls `comsatsUpdater.updateComsatsAdmissionData` for refresh. The AI answer path uses `educationAIService`; the AI function does not belong on `Institute`.

```mermaid
classDiagram
direction LR
class announcementService {
  <<module>>
  +submit(ownerId,key,input,files)
  +ownerHistory(ownerId,query)
  +transition(id,ownerId,target)
  +review(id,reviewerId,target,reason)
}
class sosService {
  <<module>>
  +start(ownerId,key,body)
  +detail(accountId,id)
  +inbox(accountId,query)
  +history(ownerId,query)
  +updateLocation(ownerId,id,body)
  +end(ownerId,id,status)
}
class safetyNetworkService {
  <<module>>
  +get(ownerId)
  +replace(ownerId,body)
  +invitations(accountId,query)
  +changeLink(accountId,id,status)
}
class verificationNetworkService {
  <<module>>
  +get(ownerId)
  +add(ownerId,body)
  +remove(ownerId,accountId)
  +vote(id,accountId,value)
}
class announcementPush {
  <<module>>
  +startAnnouncementPush()
  +recipientQuery(alert,now)
  +sendBatch(auth,devices,data,ttl)
}
class Announcement {
  <<Mongoose model>>
  +String status
}
class SafetyNetwork {
  <<Mongoose model>>
  +Contact[] contacts
}
class SosSession {
  <<Mongoose model>>
  +Recipient[] recipients
}
announcementService ..> Announcement : creates / updates
safetyNetworkService ..> SafetyNetwork : reads / updates
sosService ..> SafetyNetwork : copies accepted contacts
sosService ..> SosSession : creates / updates
announcementPush ..> Announcement : finds pending push
```

The `announcementService`, `sosService`, `safetyNetwork`, `verificationNetwork`, and `announcementPush` names correspond to files under `backend/services/alerts-service/src/services/`. `alertInteractions.create/list/comments/responses/reportQueue/decide` handles `AlertInteraction`; `announcementDiscovery.discover/detail/media/share` queries announcements. The service operations above exist as functions in those modules; their use does not turn the model boxes into service classes.

```mermaid
classDiagram
direction LR
class jamaatTimingService {
  <<module>>
  +validateSubmissionDate(date)
  +validatePrayerTimes(date,prayerTimes,options)
  +verifyApprovedManager(managerId,mosqueId,userId)
  +findDisplayedTiming(mosqueId,date)
  +listHistoricalTimings(mosque,before)
}
class jamaatTimingController {
  <<module>>
  +submitJamaatTimings(req,res)
  +getMosqueTimingSubmissions(req,res)
  +getDisplayedJamaatTiming(req,res)
  +getJamaatTimingHistory(req,res)
}
class mosqueController {
  <<module>>
  +registerMosque(req,res)
  +getNearbyMosques(req,res)
  +getMosqueById(req,res)
}
class managerRatingController {
  <<module>>
  +rateManager(req,res)
  +getManagerRating(req,res)
}
class silentModeSubscriptionController {
  <<module>>
  +enableSilentReminder(req,res)
  +disableSilentReminder(req,res)
  +getSilentReminder(req,res)
}
class qiblaService {
  <<module>>
  +calculateQiblaDirection(latitude,longitude)
}
class JamaatTiming {
  <<Mongoose model>>
  +Date date
}
class MosqueManager {
  <<Mongoose model>>
  +String status
}
jamaatTimingController ..> jamaatTimingService : validates / selects
jamaatTimingService ..> MosqueManager : checks approval
jamaatTimingController ..> JamaatTiming : upserts / reads
```

Islamic's other controllers directly query `PrayerTiming`, `Azkar`, `AsmaUlHusna`, and `ProphetName`. `managerRatingController` updates `ManagerRating` and recalculates manager statistics; `silentModeSubscriptionController` persists a preference in `SilentModeSubscription`. `qiblaService` computes a direction and has no corresponding database model.

**Supervisor answer:** “The model classes store attributes. Most have no custom methods; Mongoose supplies persistence operations. Our application logic is in these named service functions, controllers and Express handlers. For example, `sosService.start()` reads `SafetyNetwork`, creates `SosSession`, and returns a summary. `ApplicationService.prepareApplication()` reads a government service, calls identity consent validation over HTTP, then creates a government application. I can open each function and each schema in its source file.”
