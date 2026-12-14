# PakistanOne UML class diagram — implementation faithful

> Government OOP update (14 December 2026): the Government service has since been re-engineered
> into class-based controllers, services, repositories, integrations, routing, crawler orchestration,
> and startup. Use [government-oop-class-diagram.md](government-oop-class-diagram.md) for the current
> Government implementation. The Government module/function descriptions below document the earlier
> pre-refactor snapshot; the other backend domains remain useful as originally recorded.

This is the original cross-backend class-diagram snapshot. It separates (1) actual classes written with `class` and (2) Mongoose-generated model classes. The latter have domain attributes and inherited persistence methods, but currently declare **no custom instance methods**. At the time of this snapshot, controllers, routes, and most service functions were not classes and were therefore excluded from class boxes. The corresponding operations and request paths are traced in [backend-class-diagram.md](backend-class-diagram.md).

## Actual object-oriented classes and their methods

```mermaid
classDiagram
direction TB
class IGovernmentProvider {
  +submitApplication(serviceId, submittedData)
  +getStatus(providerReference)
}
class MockNadraProvider {
  +Map statuses
  +submitApplication(serviceId, submittedData)
  +getStatus(providerReference)
}
class ApplicationService {
  +IGovernmentProvider provider
  +submitApplication(userId, serviceId, officeId, submittedData)
  +prepareApplication(userId, payload, authorization)
  +getApplicationByTrackingId(trackingId, requestingUserId)
  +getApplicationsByUser(userId)
}
class BaseCrawler {
  +String sourceKey
  +String sourceName
  +String[] entryPoints
  +Number maxPages
  +fetchPage(url)
  +discoverLinks(html, baseUrl, allowlistPattern)
  +extract(html, url)
  +normalize(rawData, url)
  +saveToDb(data, targetCollection)
  +crawl()
}
class DgipPassportCrawler {
  +extract(html, url)
  +normalize(rawData, url)
}
class StructuredOfficialCrawler {
  +Array pages
  +discoverLinks()
  +extract(html, url)
  +normalize(rawData, url)
}
class MedicineCrawler {
  +String baseUrl
  +String[] targetMedicines
  +Number maxPerMedicine
  +cleanText(value)
  +parsePrice(value)
  +parseMedicines(html, sourceUrl)
  +fetchPage(page)
  +crawlAll(options)
}
class AyubHospitalCrawler {
  +crawl()
}
class JinnahHospitalCrawler {
  +crawl()
  +extract(html)
}
IGovernmentProvider <|-- MockNadraProvider
ApplicationService --> IGovernmentProvider : provider instance
BaseCrawler <|-- DgipPassportCrawler
BaseCrawler <|-- StructuredOfficialCrawler
```

`BaseCrawler.extract/normalize` throw until overridden, so they are *abstract-like operations* in code, although `BaseCrawler` is **not declared** an abstract class in JavaScript. The health crawlers are independent classes; they do not inherit from the government crawler. `ApplicationService` uses a provider object; its other collaborators are imported function modules and HTTP clients, not owned class attributes. The current provider is the mock.

**Open in code:** `backend/services/government-service/{services/applicationService.js,providers/IGovernmentProvider.js,providers/MockNadraProvider.js,crawlers/BaseCrawler.js,crawlers/DgipPassportCrawler.js,crawlers/StructuredOfficialCrawler.js}` and `backend/services/health-service/crawlers/{MedicineCrawler,AyubHospitalCrawler,JinnahHospitalCrawler}.js`. Additional `Error` subclasses (`ServiceError`, validation/not-found errors) exist, but are omitted here because they do not explain the core domain workflow.

## Mongoose-generated classes and operations

Each named model is created using `mongoose.model('Name', schema)`. Mongoose gives the **model constructor** static operations such as `find()`, `findOne()`, `create()`, `updateOne()` and `findOneAndUpdate()`, and **documents** instance operations such as `save()`. The UML boxes below show key domain attributes; `MongooseModel` is a notation for the library-provided behavior, **not a class declared in the repository**. Dashed dependencies indicate use of that library contract, not a JavaScript `extends` statement.

```mermaid
classDiagram
direction LR
class MongooseModel {
  <<library contract, conceptual>>
  +find(filter)$
  +findOne(filter)$
  +create(data)$
  +updateOne(filter, update)$
  +save()
}
class User {
  +ObjectId _id
  +String fullName
  +String email
  +String password
  +String googleId
  +Boolean isVerified
}
class UserPersonalization {
  +ObjectId userId
  +Shortcut[] recentServices
  +Shortcut[] savedServices
}
class FinanceBook {
  +ObjectId userId
  +Bill[] bills
  +Entry[] entries
  +Budget[] budgets
  +Goal[] goals
}
class Otp {
  +ObjectId userId
  +String otpCode
  +Date expiresAt
}
class GovernmentService {
  +String serviceId
  +String title
  +String serviceType
  +String[] workflow
}
class GovernmentApplication {
  +String userId
  +String serviceId
  +String trackingId
  +String status
  +String identityConsentId
}
class EIdentityProfile {
  +String userId
  +Object personalInfo
  +Object nationalIdentity
}
class IdentityDocument {
  +String userId
  +String type
  +DocumentFile[] files
  +String verificationStatus
}
class DocumentConsent {
  +String userId
  +ObjectId[] documentIds
  +Date expiresAt
}
User ..> MongooseModel : generated by library
UserPersonalization ..> MongooseModel : generated by library
FinanceBook ..> MongooseModel : generated by library
Otp ..> MongooseModel : generated by library
GovernmentService ..> MongooseModel : generated by library
GovernmentApplication ..> MongooseModel : generated by library
EIdentityProfile ..> MongooseModel : generated by library
IdentityDocument ..> MongooseModel : generated by library
DocumentConsent ..> MongooseModel : generated by library
User "1" --> "0..1" FinanceBook : userId
User "1" --> "0..1" UserPersonalization : userId
FinanceBook "1" *-- "0..*" Bill : embedded
FinanceBook "1" *-- "0..*" Entry : embedded
GovernmentApplication "0..*" --> "1" GovernmentService : serviceId string
DocumentConsent "0..*" --> "1..*" IdentityDocument : documentIds ref
GovernmentApplication ..> DocumentConsent : consent ID validated over HTTP
```

The `Bill`, `Entry`, `Shortcut`, and `DocumentFile` ends denote embedded schemas already defined in the model files; they are **not independently exported model classes**. The `..>` link to consent is a dependency across services and does not imply Mongoose `populate()`. For all fields and the remaining models, use the domain views in the companion file; do not repeat the same User definition per module.

```mermaid
classDiagram
direction LR
class User {
  +ObjectId _id
}
class Institute {
  +Program[] programs
  +Scholarship[] scholarships
  +AdmissionUpdate[] admissionUpdates
}
class Medicine {
  +String productName
  +String registrationNumber
}
class MedicineFeedback {
  +ObjectId medicine
  +String userId
  +Number rating
}
class Announcement {
  +String ownerId
  +String status
}
class SafetyNetwork {
  +String ownerId
  +Contact[] contacts
}
class SosSession {
  +String ownerId
  +Recipient[] recipients
  +String status
}
class Mosque {
  +ObjectId registeredBy
  +Point location
}
class MosqueManager {
  +ObjectId mosque
  +ObjectId user
  +String status
}
class JamaatTiming {
  +ObjectId mosque
  +ObjectId manager
  +Date date
}
class SilentModeSubscription {
  +ObjectId userId
  +ObjectId mosque
  +Boolean isEnabled
}
Institute "1" *-- "0..*" Program : embedded
Institute "1" *-- "0..*" Scholarship : embedded
User "1" --> "0..*" MedicineFeedback : userId string
Medicine "1" <-- "0..*" MedicineFeedback : ObjectId ref
User "1" --> "0..*" Announcement : ownerId string
User "1" --> "0..1" SafetyNetwork : ownerId string
User "1" --> "0..*" SosSession : ownerId string
SafetyNetwork ..> SosSession : recipients copied at start
User "1" --> "0..*" Mosque : registeredBy ObjectId
User "1" --> "0..*" MosqueManager : user ObjectId
Mosque "1" <-- "0..*" MosqueManager : ObjectId ref
Mosque "1" <-- "0..*" JamaatTiming : ObjectId ref
MosqueManager "1" <-- "0..*" JamaatTiming : ObjectId ref
Mosque "1" <-- "0..*" SilentModeSubscription : ObjectId ref
```

These are the important cross-domain associations, not a claim that this one page lists every field. Additional independent content models (`PrayerTiming`, `Azkar`, `AsmaUlHusna`, `ProphetName`, `HealthFacility`, `Hospital`) and supporting models (`OfficeFeedback`, `GovernmentOffice`, `GovernmentServiceSnapshot`, `CrawlerRun`, `PaymentPlaceCache`, `AlertInteraction`, `AlertDevice`, `AlertPreferences`, `VerificationNetwork`, `ManagerRating`, `IdentityNotification`, `ServiceRequest`) have their actual attributes in the companion domain views/source files. They also receive Mongoose's inherited operations and declare no custom model instance methods.

## What to say when asked about methods

“Our backend uses JavaScript classes for the government application/provider and crawlers. Most domain records are Mongoose model classes generated from schemas. They inherit database operations from Mongoose, but we did not attach domain methods to those schemas. The business operations belong to service and controller modules. For example `ApplicationService.prepareApplication()` checks service rules, calls identity consent validation through its HTTP client, and creates a `GovernmentApplication`. In alerts, `sosService.start()` is a module function that reads `SafetyNetwork` and creates `SosSession`; it is **not** `SosSession.start()`. I can show both the class/schema and the function in code.”

This is faithful to the current implementation. Turning every service function into an instance method would require a deliberate backend refactor and regression testing across routes; changing only UML labels would make the diagram impossible to defend against source code.
