# Government backend — complete implementation-faithful UML class diagram

**Source snapshot:** 14 December 2026  
**Scope:** `backend/services/government-service`  
**Notation:** `+` public, `-` private, `#` protected, `$` static/inherited model operation.

JavaScript does not declare parameter or return types in this project. Types shown below are inferred
from constructor assignments, validation, calls, return values, Mongoose schemas, and Express usage.
`Promise<T>` means the implemented method is asynchronous and resolves to `T`.

## 1. Complete architectural relationship view

```mermaid
classDiagram
direction LR

class GovernmentServer
class DatabaseConnection
class GovernmentRouter
class AuthMiddleware

class ServiceController
class ApplicationController
class OfficeController
class OfficeFeedbackController
class AssistantController

class ApplicationService
class ServiceCatalogService
class OfficeService
class OfficeFeedbackService
class AssistantService
class ApplicationRequirements
class ServiceSnapshotResolver
class CrawlerValidationService

class ApplicationRepository
class ServiceRepository
class OfficeRepository
class OfficeFeedbackRepository
class CrawlerRepository

class AiClient
class IdentityClient
class IGovernmentProvider {
  <<interface-like>>
}
class MockNadraProvider
class GovernmentProviderFactory

class BaseCrawler {
  <<abstract-like>>
}
class DgipPassportCrawler
class StructuredOfficialCrawler
class SourceExtractors
class OfficialCrawlerRegistry
class CrawlerScheduler

class SubmittedDataValidator

class GovernmentApplication {
  <<Mongoose model>>
}
class GovernmentService {
  <<Mongoose model>>
}
class GovernmentOffice {
  <<Mongoose model>>
}
class OfficeFeedback {
  <<Mongoose model>>
}
class GovernmentServiceSnapshot {
  <<Mongoose model>>
}
class CrawlerRun {
  <<Mongoose model>>
}

GovernmentServer --> DatabaseConnection : starts with
GovernmentServer --> GovernmentRouter : mounts
GovernmentServer --> CrawlerScheduler : schedules
GovernmentRouter --> AuthMiddleware : protects routes
GovernmentRouter --> ServiceController
GovernmentRouter --> ApplicationController
GovernmentRouter --> OfficeController
GovernmentRouter --> OfficeFeedbackController
GovernmentRouter --> AssistantController

ServiceController --> ServiceCatalogService
ServiceController --> ApplicationRequirements
ApplicationController --> ApplicationService
OfficeController --> OfficeService
OfficeFeedbackController --> OfficeFeedbackService
AssistantController --> AssistantService

ApplicationService --> IGovernmentProvider
ApplicationService --> ApplicationRepository
ApplicationService --> ServiceRepository
ApplicationService --> IdentityClient
ApplicationService --> ApplicationRequirements
ApplicationService --> SubmittedDataValidator
ServiceCatalogService --> ServiceRepository
ServiceCatalogService --> ServiceSnapshotResolver
OfficeService --> OfficeRepository
OfficeFeedbackService --> OfficeRepository
OfficeFeedbackService --> ServiceRepository
OfficeFeedbackService --> OfficeFeedbackRepository
AssistantService --> AiClient
AssistantService --> ServiceCatalogService
ServiceSnapshotResolver --> CrawlerRepository
CrawlerValidationService --> GovernmentService

ApplicationRepository --> GovernmentApplication
ServiceRepository --> GovernmentService
OfficeRepository --> GovernmentOffice
OfficeFeedbackRepository --> OfficeFeedback
CrawlerRepository --> GovernmentServiceSnapshot
CrawlerRepository --> CrawlerRun

IGovernmentProvider <|.. MockNadraProvider : implements contract
GovernmentProviderFactory ..> MockNadraProvider : creates
BaseCrawler <|-- DgipPassportCrawler
BaseCrawler <|-- StructuredOfficialCrawler
BaseCrawler --> CrawlerRepository
BaseCrawler --> CrawlerValidationService
StructuredOfficialCrawler --> SourceExtractors : configured callbacks
OfficialCrawlerRegistry ..> DgipPassportCrawler : creates
OfficialCrawlerRegistry ..> StructuredOfficialCrawler : creates
CrawlerScheduler --> OfficialCrawlerRegistry
CrawlerScheduler --> CrawlerRepository
```

## 2. Startup, routing, middleware, and controllers

```mermaid
classDiagram
direction TB

class DatabaseConnection {
  +Mongoose mongoose
  +DnsResolver dns
  +Environment environment
  +String[] dnsServers
  +DatabaseConnection(database:Mongoose, dnsResolver:DnsResolver, environment:Environment)
  +connect() Promise~void~
}

class GovernmentServer {
  +Express express
  +Function cors
  +Function connectDB
  +Router governmentRoutes
  +Function scheduleGovernmentCrawlers
  +Environment environment
  +Number|String port
  +ExpressApplication app
  +GovernmentServer(options:ServerDependencies)
  +createApp() ExpressApplication
  +start() Promise~HttpServer|null~
}

class GovernmentRouter {
  +Express express
  +ServiceController serviceController
  +ApplicationController applicationController
  +AuthMiddleware authMiddleware
  +OfficeController officeController
  +AssistantController assistantController
  +OfficeFeedbackController officeFeedbackController
  +Router router
  +GovernmentRouter(dependencies:RouterDependencies)
  +registerRoutes() Router
}

class AuthMiddleware {
  +JsonWebToken jwt
  +Environment environment
  +AuthMiddleware(tokenLibrary:JsonWebToken, environment:Environment)
  +protect(req:Request, res:Response, next:NextFunction) Response|void
}

class ServiceController {
  +ServiceCatalogService serviceCatalogService
  +ApplicationRequirements applicationRequirements
  +ServiceController(catalogService:ServiceCatalogService, requirements:ApplicationRequirements)
  +listServices(req:Request, res:Response) Promise~Response~
  +getServiceById(req:Request, res:Response) Promise~Response~
  +getApplicationRequirements(req:Request, res:Response) Response
}

class ApplicationController {
  +ApplicationService applicationService
  +ApplicationController(service:ApplicationService)
  +handleError(res:Response, error:Error) Response
  +submitApplication(req:Request, res:Response) Promise~Response~
  +prepareApplication(req:Request, res:Response) Promise~Response~
  +getApplicationByTrackingId(req:Request, res:Response) Promise~Response~
  +getApplicationsByUser(req:Request, res:Response) Promise~Response~
}

class OfficeController {
  +OfficeService officeService
  +OfficeController(service:OfficeService)
  +getNearbyOffices(req:Request, res:Response) Promise~Response~
}

class OfficeFeedbackController {
  +OfficeFeedbackService service
  +OfficeFeedbackController(feedbackService:OfficeFeedbackService)
  +handle(res:Response, action:Function) Promise~Response~
  +submit(req:Request, res:Response) Promise~Response~
  +summary(req:Request, res:Response) Promise~Response~
}

class AssistantController {
  +AssistantService assistantService
  +ServiceCatalogService serviceCatalogService
  +AssistantController(service:AssistantService, catalog:ServiceCatalogService)
  +query(req:Request, res:Response) Promise~Response~
}

GovernmentServer --> DatabaseConnection : connectDB
GovernmentServer --> GovernmentRouter : /government
GovernmentRouter --> AuthMiddleware
GovernmentRouter --> ServiceController
GovernmentRouter --> ApplicationController
GovernmentRouter --> OfficeController
GovernmentRouter --> OfficeFeedbackController
GovernmentRouter --> AssistantController
```

## 3. Services, integrations, providers, utilities, and errors

```mermaid
classDiagram
direction LR

class IGovernmentProvider {
  <<interface-like class>>
  +submitApplication(serviceId:String, submittedData:Object) Promise~ProviderSubmission~
  +getStatus(providerReference:String) Promise~ProviderStatus|null~
}

class MockNadraProvider {
  +Map~String,String~ statuses
  +MockNadraProvider()
  +submitApplication(serviceId:String, submittedData:Object) Promise~ProviderSubmission~
  +getStatus(providerReference:String) Promise~ProviderStatus|null~
}

class GovernmentProviderFactory {
  +Class~IGovernmentProvider~ ProviderClass
  +GovernmentProviderFactory(ProviderClass:Class)
  +create() IGovernmentProvider
}

class ApplicationService {
  +IGovernmentProvider provider
  +ApplicationRepository applicationRepository
  +ServiceRepository serviceRepository
  +IdentityClient identityClient
  +Function getRequirements
  +Function uuid
  +ApplicationService(provider:IGovernmentProvider, dependencies:Object)
  +submitApplication(userId:String, serviceId:String, officeId:String?, submittedData:Object) Promise~GovernmentApplication~
  +prepareApplication(userId:String, payload:Object, authorization:String) Promise~GovernmentApplication~
  +getApplicationByTrackingId(trackingId:String, requestingUserId:String) Promise~GovernmentApplication~
  +getApplicationsByUser(userId:String) Promise~GovernmentApplication[]~
}

class ServiceCatalogService {
  +ServiceRepository serviceRepository
  +ServiceSnapshotResolver snapshotResolver
  +ServiceCatalogService(repository:ServiceRepository, resolver:ServiceSnapshotResolver)
  +listServices(filters:CatalogFilters) Promise~ResolvedGovernmentService[]~
  +getServiceById(serviceId:String) Promise~ResolvedGovernmentService~
}

class OfficeService {
  +OfficeRepository officeRepository
  +String timeZone
  +String[] days
  +OfficeService(repository:OfficeRepository, timeZone:String)
  +radians(value:Number) Number
  +haversineDistance(lat:Number, lng:Number, location:Location) Number
  +parseTime(value:String) Number|null
  +isCurrentlyOpen(openingHours:OpeningHour[], now:Date) Boolean
  +validNumber(value:unknown) Boolean
  +getNearbyOffices(lat:Number|String, lng:Number|String, serviceId:String) Promise~NearbyOffice[]~
}

class OfficeFeedbackService {
  +OfficeRepository officeRepository
  +ServiceRepository serviceRepository
  +OfficeFeedbackRepository feedbackRepository
  +Object correctionLimits
  +OfficeFeedbackService(officeRepository:OfficeRepository, serviceRepository:ServiceRepository, feedbackRepository:OfficeFeedbackRepository)
  +check(officeId:String, serviceId:String) Promise~void~
  +summary(officeId:String, serviceId:String) Promise~FeedbackSummary~
  +submit(userId:String, officeId:String, data:FeedbackInput) Promise~FeedbackSummary~
  +validateCorrections(value:Object) Object
}

class AssistantService {
  +AiClient aiClient
  +ServiceCatalogService serviceCatalogService
  +Environment environment
  +AssistantService(ai:AiClient, catalog:ServiceCatalogService, environment:Environment)
  +getConfidenceThreshold() Number
  +classifyAndFetch(message:String) Promise~AssistantMatch~
}

class ApplicationRequirements {
  +Object definitions
  +ApplicationRequirementsData defaultRequirements
  +ApplicationRequirements(requirements:Object)
  +getRequirements(serviceId:String) ApplicationRequirementsData
}

class ServiceSnapshotResolver {
  +CrawlerRepository crawlerRepository
  +Function clock
  +ServiceSnapshotResolver(repository:CrawlerRepository, clock:Function)
  +plain(value:Object|MongooseDocument) Object
  +resolveServices(services:GovernmentService[]) Promise~ResolvedGovernmentService[]~
}

class CrawlerValidationService {
  +GovernmentService model
  +Set~String~ allowedFields
  +Set~String~ textFields
  +Set~String~ listFields
  +CrawlerValidationService(model:GovernmentService)
  +hasMarkup(value:String) Boolean
  +validateText(field:String, value:String) void
  +validatePatch(record:Object) Promise~Object~
}

class SubmittedDataValidator {
  +Set~String~ identityFields
  +RegExp identityPattern
  +SubmittedDataValidator(forbiddenFields:Set~String~)
  +containsIdentityFields(value:unknown) Boolean
}

class AiClient {
  +AxiosInstance httpClient
  +Environment environment
  +Number timeoutMs
  +AiClient(httpClient:AxiosInstance, environment:Environment)
  +getBaseUrl() String
  +classify(text:String) Promise~ClassificationResult~
}

class IdentityClient {
  +Function fetch
  +Environment environment
  +Number timeoutMs
  +IdentityClient(fetchImplementation:Function, environment:Environment)
  +getBaseUrl() String
  +validateDocumentConsent(request:ConsentValidationRequest) Promise~DocumentReference[]~
}

class ValidationError {
  <<error>>
}
class NotFoundError {
  <<error>>
}
class ForbiddenError {
  <<error>>
}
class ServiceNotFoundError {
  <<error>>
  +String name
  +ServiceNotFoundError()
}
class OfficeQueryError {
  <<error>>
}
class FeedbackError {
  <<error>>
  +Number status
  +FeedbackError(message:String, status:Number)
}
class AiServiceUnavailableError {
  <<error>>
  +String name
  +AiServiceUnavailableError()
}
class Error {
  <<JavaScript built-in>>
  +String name
  +String message
}

Error <|-- ValidationError
Error <|-- NotFoundError
Error <|-- ForbiddenError
Error <|-- ServiceNotFoundError
Error <|-- OfficeQueryError
Error <|-- FeedbackError
Error <|-- AiServiceUnavailableError
IGovernmentProvider <|-- MockNadraProvider
GovernmentProviderFactory ..> MockNadraProvider : instantiates
ApplicationService --> IGovernmentProvider
ApplicationService --> IdentityClient
ApplicationService --> SubmittedDataValidator
AssistantService --> AiClient
AssistantService --> ServiceCatalogService
ServiceCatalogService --> ServiceSnapshotResolver
```

`IGovernmentProvider` and `BaseCrawler` are ordinary JavaScript classes, because JavaScript has no
`interface` or `abstract` keyword in this code. Their operations throw until implemented, so the
UML uses implementation-faithful `interface-like` and `abstract-like` stereotypes.

## 4. Repository layer and Mongoose dependency

```mermaid
classDiagram
direction LR

class ApplicationRepository {
  +GovernmentApplication model
  +ApplicationRepository(model:GovernmentApplication)
  +create(data:Object) Promise~GovernmentApplication~
  +findByTrackingId(trackingId:String) Query~GovernmentApplication|null~
  +findByUserId(userId:String) Query~GovernmentApplication[]~
  +updateStatus(trackingId:String, status:String, timestamp:Date) Query~GovernmentApplication|null~
}

class ServiceRepository {
  +GovernmentService model
  +ServiceRepository(model:GovernmentService)
  +findAll(filters:Object) Query~GovernmentService[]~
  +findByServiceId(serviceId:String) Query~GovernmentService|null~
  +create(data:Object) Promise~GovernmentService~
  +search(query:String) Query~GovernmentService[]~
}

class OfficeRepository {
  +GovernmentOffice model
  +OfficeRepository(model:GovernmentOffice)
  +findByServiceCapability(serviceId:String) Query~GovernmentOffice[]~
  +findAll() Query~GovernmentOffice[]~
  +findById(id:String|ObjectId) Query~GovernmentOffice|null~
}

class OfficeFeedbackRepository {
  +OfficeFeedback model
  +Mongoose mongoose
  +OfficeFeedbackRepository(model:OfficeFeedback, mongooseLibrary:Mongoose)
  +save(key:Object, data:Object) Query~OfficeFeedback~
  +counts(officeId:String, serviceId:String) Aggregate~FeedbackCounts[]~
}

class CrawlerRepository {
  +GovernmentServiceSnapshot snapshotModel
  +CrawlerRun runModel
  +CrawlerRepository(snapshotModel:GovernmentServiceSnapshot, runModel:CrawlerRun)
  +upsertServicePatch(input:ServicePatchInput) Query~GovernmentServiceSnapshot~
  +findByServiceIds(serviceIds:String[]) Query~GovernmentServiceSnapshot[]~|Array
  +startRun(data:Object) Promise~CrawlerRun~
  +finishRun(id:ObjectId, update:Object) Query~CrawlerRun|null~
}

class GovernmentApplication {
  <<Mongoose model>>
}
class GovernmentService {
  <<Mongoose model>>
}
class GovernmentOffice {
  <<Mongoose model>>
}
class OfficeFeedback {
  <<Mongoose model>>
}
class GovernmentServiceSnapshot {
  <<Mongoose model>>
}
class CrawlerRun {
  <<Mongoose model>>
}

ApplicationRepository --> GovernmentApplication : model
ServiceRepository --> GovernmentService : model
OfficeRepository --> GovernmentOffice : model
OfficeFeedbackRepository --> OfficeFeedback : model
CrawlerRepository --> GovernmentServiceSnapshot : snapshotModel
CrawlerRepository --> CrawlerRun : runModel
```

## 5. Crawler subsystem

```mermaid
classDiagram
direction LR

class BaseCrawler {
  <<abstract-like>>
  +String sourceKey
  +String sourceName
  +String[] entryPoints
  +RegExp allowlistPattern
  +String allowedHost
  +Map~String,MongooseModel~ collections
  +Number maxPages
  +Number delayMs
  +Number freshnessDays
  +CrawlerRepository snapshotRepository
  +String currentUrl
  +BaseCrawler(options:CrawlerOptions)
  +fetchPage(url:String) Promise~String~
  +discoverLinks(html:String, baseUrl:String, allowlistPattern:RegExp) String[]
  +extract(html:String, url:String) Object
  +normalize(rawData:Object, url:String) NormalizedCrawlerData
  +saveToDb(data:Object[], targetCollection:String) Promise~void~
  +crawl() Promise~CrawlerReport~
}

class DgipPassportCrawler {
  +DgipPassportCrawler(options:Object)
  +extract(html:String, url:String) Object
  +extractOrdinaryPassport(document:CheerioAPI) PassportRawData
  +extractProcess(document:CheerioAPI) PassportProcessRawData
  +extractOffices(document:CheerioAPI) OfficeRawData
  +normalize(rawData:Object, url:String) NormalizedCrawlerData
}

class StructuredOfficialCrawler {
  +PageDefinition[] pages
  +StructuredOfficialCrawler(options:StructuredCrawlerOptions)
  +discoverLinks() String[]
  +extract(html:String, url:String) StructuredPageData
  +normalize(rawData:StructuredPageData, url:String) NormalizedCrawlerData
}

class SourceExtractors {
  +SourceExtractors()
  +sentenceList(text:String) String[]
  +between(text:String, start:String, end:String) String
  +drivingRequirements(raw:StructuredPageData) Object
  +policeClearance(raw:StructuredPageData) Object
  +birthRegistration(raw:StructuredPageData) Object
  +degreeAttestation(raw:StructuredPageData) Object
}

class OfficialCrawlerRegistry {
  +Function[] factories
  +OfficialCrawlerRegistry(factories:Function[])
  +createOfficialCrawlers() BaseCrawler[]
}

class CrawlerScheduler {
  +Cron cron
  +CrawlerRepository crawlerRepository
  +OfficialCrawlerRegistry crawlerRegistry
  +Class~DgipPassportCrawler~ DgipPassportCrawler
  +Environment environment
  +Boolean running
  +CrawlerScheduler(dependencies:CrawlerSchedulerDependencies)
  +runCrawler(crawler:BaseCrawler) Promise~CrawlerReport~
  +runDgipCrawler() Promise~void~
  +runAllOfficialCrawlers() Promise~CrawlerResult[]~
  +scheduleDgipCrawler() ScheduledTask
  +scheduleGovernmentCrawlers() ScheduledTask
}

class CrawlerValidationService {
  +validatePatch(record:Object) Promise~Object~
}
class CrawlerRepository
class GovernmentService
class GovernmentOffice

BaseCrawler <|-- DgipPassportCrawler
BaseCrawler <|-- StructuredOfficialCrawler
BaseCrawler --> CrawlerValidationService : validates patches
BaseCrawler --> CrawlerRepository : saves snapshots
BaseCrawler --> GovernmentService : configured model
BaseCrawler --> GovernmentOffice : configured model
StructuredOfficialCrawler --> SourceExtractors : extractor callbacks
OfficialCrawlerRegistry o-- "1..*" BaseCrawler : creates
CrawlerScheduler --> OfficialCrawlerRegistry
CrawlerScheduler --> CrawlerRepository
CrawlerScheduler --> BaseCrawler : executes
```

## 6. Persistence model attributes, embedded value objects, and multiplicities

Mongoose creates each exported model constructor at runtime. Each model file now also owns an
explicit `*ModelDefinition` class that builds the unchanged schema and generated model.

```mermaid
classDiagram
direction LR

class MongooseModel {
  <<library contract>>
  +find(filter:Object)$ Query
  +findOne(filter:Object)$ Query
  +findById(id:ObjectId|String)$ Query
  +create(data:Object)$ Promise
  +findOneAndUpdate(filter:Object, update:Object, options:Object)$ Query
  +updateOne(filter:Object, update:Object, options:Object)$ Query
  +validate() Promise~void~
  +save() Promise~Document~
  +toObject() Object
}

class GovernmentApplication {
  <<Mongoose model>>
  +ObjectId _id
  +String userId
  +String serviceId
  +String officeId
  +String trackingId
  +String providerReference
  +String status
  +String[] workflowSnapshot
  +Mixed submittedData
  +StatusHistoryEntry[] statusHistory
  +PreparationStatus preparationStatus
  +String identityConsentId
  +DocumentReference[] documentReferences
  +Date declarationAcceptedAt
  +Date createdAt
  +Date updatedAt
  +Number __v
  +GovernmentApplication(data:Object)
}

class GovernmentService {
  <<Mongoose model>>
  +ObjectId _id
  +String serviceId
  +String title
  +String department
  +String category
  +ServiceType serviceType
  +String shortDescription
  +String description
  +String[] eligibility
  +String[] requiredDocuments
  +Fee[] fees
  +ProcessingTime processingTime
  +String[] workflow
  +String officialLink
  +String[] tags
  +DataSource dataSource
  +Date createdAt
  +Date updatedAt
  +Number __v
  +GovernmentService(data:Object)
}

class GovernmentOffice {
  <<Mongoose model>>
  +ObjectId _id
  +String name
  +String listingKey
  +Boolean active
  +LocationStatus locationStatus
  +String sourceUrl
  +Date checkedAt
  +Boolean serviceAvailabilityConfirmed
  +String department
  +String address
  +String city
  +String district
  +String province
  +Location location
  +String phone
  +String email
  +OpeningHour[] openingHours
  +String[] servicesSupported
  +Number estimatedWaitTime
  +String[] accessibilityFeatures
  +String insiderTip
  +DataSource dataSource
  +Date createdAt
  +Date updatedAt
  +Number __v
  +GovernmentOffice(data:Object)
}

class OfficeFeedback {
  <<Mongoose model>>
  +ObjectId _id
  +String userId
  +ObjectId officeId
  +String serviceId
  +Boolean visited
  +FeedbackAnswer serviceAvailable
  +FeedbackAnswer locationCorrect
  +CorrectionType correctionType
  +String comment
  +OfficeCorrections corrections
  +ReviewStatus reviewStatus
  +Date createdAt
  +Date updatedAt
  +Number __v
  +OfficeFeedback(data:Object)
}

class GovernmentServiceSnapshot {
  <<Mongoose model>>
  +ObjectId _id
  +String serviceId
  +String sourceKey
  +String sourceName
  +Number priority
  +Mixed payload
  +Mixed fieldMeta
  +Date lastSuccessAt
  +Date createdAt
  +Date updatedAt
  +Number __v
  +GovernmentServiceSnapshot(data:Object)
}

class CrawlerRun {
  <<Mongoose model>>
  +ObjectId _id
  +String sourceKey
  +String sourceName
  +CrawlerRunStatus status
  +Date startedAt
  +Date completedAt
  +Number pagesVisited
  +Number pagesFailed
  +Number serviceUpdates
  +Number officeUpdates
  +CrawlerFailure[] failures
  +Date createdAt
  +Date updatedAt
  +Number __v
  +CrawlerRun(data:Object)
}

class StatusHistoryEntry {
  <<embedded schema>>
  +ObjectId _id
  +String status
  +Date timestamp
}
class DocumentReference {
  <<embedded schema>>
  +ObjectId _id
  +String documentId
  +String type
  +String displayName
}
class Fee {
  <<embedded schema>>
  +ObjectId _id
  +String tier
  +Number amount
  +String currency
}
class ProcessingTime {
  <<embedded schema>>
  +Number min
  +Number max
  +String unit
}
class Location {
  <<embedded object>>
  +Number lat
  +Number lng
}
class OpeningHour {
  <<embedded schema>>
  +ObjectId _id
  +String day
  +String open
  +String close
}
class OfficeCorrections {
  <<embedded schema>>
  +String name
  +String address
  +String phone
  +String website
  +String servicesOffered
  +String locationDetails
  +String accessibility
  +String other
  +OpeningHoursCorrection[] openingHours
}
class OpeningHoursCorrection {
  <<embedded schema>>
  +Weekday day
  +Boolean closed
  +String open
  +String close
}
class CrawlerFailure {
  <<embedded schema>>
  +ObjectId _id
  +String url
  +String message
}

GovernmentApplication ..> MongooseModel : generated by
GovernmentService ..> MongooseModel : generated by
GovernmentOffice ..> MongooseModel : generated by
OfficeFeedback ..> MongooseModel : generated by
GovernmentServiceSnapshot ..> MongooseModel : generated by
CrawlerRun ..> MongooseModel : generated by

GovernmentApplication "1" *-- "0..*" StatusHistoryEntry
GovernmentApplication "1" *-- "0..*" DocumentReference
GovernmentService "1" *-- "0..*" Fee
GovernmentService "1" *-- "0..1" ProcessingTime
GovernmentOffice "1" *-- "0..1" Location
GovernmentOffice "1" *-- "0..*" OpeningHour
OfficeFeedback "1" *-- "0..1" OfficeCorrections
OfficeCorrections "1" *-- "0..7" OpeningHoursCorrection
CrawlerRun "1" *-- "0..*" CrawlerFailure

GovernmentApplication "0..*" --> "1" GovernmentService : serviceId string
GovernmentApplication "0..*" --> "0..1" GovernmentOffice : officeId string
OfficeFeedback "0..*" --> "1" GovernmentOffice : officeId ObjectId
OfficeFeedback "0..*" --> "1" GovernmentService : serviceId string
GovernmentServiceSnapshot "0..*" --> "1" GovernmentService : serviceId string
```

## 7. Enumerations and constrained values

```mermaid
classDiagram
class ServiceType {
  <<enumeration>>
  transactional
  informational
}
class DataSource {
  <<enumeration>>
  seed
  crawler
}
class PreparationStatus {
  <<enumeration>>
  prepared
  officially-submitted
}
class LocationStatus {
  <<enumeration>>
  user-supplied
  approximate
  source-listed
}
class FeedbackAnswer {
  <<enumeration>>
  yes
  no
  unsure
}
class CorrectionType {
  <<enumeration>>
  empty
  address
  hours
  contact
  service
  other
}
class ReviewStatus {
  <<enumeration>>
  pending
}
class CrawlerRunStatus {
  <<enumeration>>
  running
  success
  partial
  failed
}
class Weekday {
  <<enumeration>>
  Monday
  Tuesday
  Wednesday
  Thursday
  Friday
  Saturday
  Sunday
}

GovernmentService --> ServiceType
GovernmentService --> DataSource
GovernmentOffice --> DataSource
GovernmentOffice --> LocationStatus
GovernmentApplication --> PreparationStatus
OfficeFeedback --> FeedbackAnswer
OfficeFeedback --> CorrectionType
OfficeFeedback --> ReviewStatus
OpeningHoursCorrection --> Weekday
CrawlerRun --> CrawlerRunStatus
```

## 8. Model-definition, seed, script-runner, and test-suite classes

```mermaid
classDiagram
direction LR

class CrawlerRunModelDefinition {
  +Mongoose mongoose
  +String modelName
  +Schema schema
  +CrawlerRunModelDefinition(mongooseLibrary:Mongoose)
  +createSchema() Schema
  +createModel() CrawlerRun
}
class GovernmentApplicationModelDefinition {
  +Mongoose mongoose
  +Function containsIdentityFields
  +String modelName
  +Schema schema
  +GovernmentApplicationModelDefinition(mongooseLibrary:Mongoose, identityFieldValidator:Function)
  +isSubmittedDataValid(value:unknown) Boolean
  +createSchema() Schema
  +createModel() GovernmentApplication
}
class GovernmentOfficeModelDefinition {
  +Mongoose mongoose
  +String modelName
  +Schema schema
  +GovernmentOfficeModelDefinition(mongooseLibrary:Mongoose)
  +createSchema() Schema
  +createModel() GovernmentOffice
}
class GovernmentServiceModelDefinition {
  +Mongoose mongoose
  +String modelName
  +Schema schema
  +GovernmentServiceModelDefinition(mongooseLibrary:Mongoose)
  +createSchema() Schema
  +createModel() GovernmentService
}
class GovernmentServiceSnapshotModelDefinition {
  +Mongoose mongoose
  +String modelName
  +Schema schema
  +GovernmentServiceSnapshotModelDefinition(mongooseLibrary:Mongoose)
  +createSchema() Schema
  +createModel() GovernmentServiceSnapshot
}
class OfficeFeedbackModelDefinition {
  +Mongoose mongoose
  +String modelName
  +Schema openingHoursCorrectionSchema
  +Schema correctionsSchema
  +Schema schema
  +OfficeFeedbackModelDefinition(mongooseLibrary:Mongoose)
  +createOpeningHoursCorrectionSchema() Schema
  +createCorrectionsSchema() Schema
  +createSchema() Schema
  +createModel() OfficeFeedback
}

class OfficeListingCatalog {
  +String[] nadraServices
  +Array[] rows
  +OfficeListingCatalog()
  +createRows() Array[]
  +toListing(row:Array) Object
  +getAll() Object[]
}
class GovernmentOfficeSeeder {
  +GovernmentOffice model
  +Object[] offices
  +String[] legacyOfficeNames
  +Object[] illustrativeOffices
  +GovernmentOfficeSeeder(dependencies:Object)
  +configureEnvironment() void
  +validateListings() Promise
  +deactivateLegacyListings() Promise
  +upsertListings() Promise~void~
  +seed() Promise~void~
}
class GovernmentServiceSeeder {
  +GovernmentService model
  +Object[] services
  +GovernmentServiceSeeder(dependencies:Object)
  +configureEnvironment() void
  +validateCatalog() Promise
  +upsertCatalog() Promise~void~
  +seed() Promise~void~
}

class DgipCrawlerRunner {
  +Function connectDB
  +Mongoose mongoose
  +Class DgipPassportCrawler
  +Dotenv dotenv
  +DgipCrawlerRunner(dependencies:Object)
  +run() Promise~CrawlerReport~
}
class OfficialCrawlerRunner {
  +Function connectDB
  +Mongoose mongoose
  +Function runAllOfficialCrawlers
  +Dotenv dotenv
  +OfficialCrawlerRunner(dependencies:Object)
  +reportResults(results:CrawlerResult[]) void
  +run() Promise~CrawlerResult[]~
}
class OfficeFeedbackAcceptanceCheck {
  +Function connectDB
  +OfficeFeedback Feedback
  +String userId
  +String baseUrl
  +OfficeFeedbackAcceptanceCheck(dependencies:Object)
  +createPost(url:String, headers:Object) Function
  +run() Promise~void~
  +cleanup() Promise~void~
}

class DgipContentNormalizer {
  +clean(value:unknown) String
  +money(value:unknown) Number
  +unique(values:Array) Array
  +uniqueFees(fees:Fee[]) Fee[]
}
class StructuredContentNormalizer {
  +clean(value:unknown) String
  +unique(values:Array) Array
}

class ApplicationTestSuite { +register() void }
class AssistantTestSuite { +register() void }
class CrawlerTestSuite { +register() void }
class OfficeFeedbackTestSuite { +register() void }
class OfficeTestSuite { +register() void }
class OfficeSeedTestSuite { +register() void }
class OopArchitectureTestSuite { +register() void }
class SnapshotResolverTestSuite { +register() void }

CrawlerRunModelDefinition ..> CrawlerRun : creates
GovernmentApplicationModelDefinition ..> GovernmentApplication : creates
GovernmentOfficeModelDefinition ..> GovernmentOffice : creates
GovernmentServiceModelDefinition ..> GovernmentService : creates
GovernmentServiceSnapshotModelDefinition ..> GovernmentServiceSnapshot : creates
OfficeFeedbackModelDefinition ..> OfficeFeedback : creates
GovernmentOfficeSeeder --> OfficeListingCatalog
GovernmentOfficeSeeder --> GovernmentOffice
GovernmentServiceSeeder --> GovernmentService
DgipCrawlerRunner --> DgipPassportCrawler
OfficialCrawlerRunner --> CrawlerScheduler
OfficeFeedbackAcceptanceCheck --> OfficeFeedback
DgipPassportCrawler *-- DgipContentNormalizer
StructuredOfficialCrawler *-- StructuredContentNormalizer
```

## 9. Scope boundary

The diagrams include every top-level explicit class and every exported Mongoose model class in the
Government backend. All 54 JavaScript files now contain at least one explicit class. Framework-required
callbacks, module composition roots, immutable catalog records, compatibility exports, and plain
request/response shapes are not represented as independent classes because they do not define
separate object identities.

The embedded-schema boxes are included because they are genuine structured parts of the Mongoose
models, but they are not independently exported collections.
