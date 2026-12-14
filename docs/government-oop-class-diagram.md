# Government backend OOP class diagram

Implementation snapshot: 14 December 2026.

The Government service is now organized around JavaScript classes. Each module still exports its
previous callable operations, so existing routes, tests, scripts, and consumers keep the same API.
Those compatibility exports are bound methods of a default class instance.

## Request and business layers

```mermaid
classDiagram
direction LR

class GovernmentRouter {
  +Router router
  +ServiceController serviceController
  +ApplicationController applicationController
  +AuthMiddleware authMiddleware
  +registerRoutes() Router
}
class ServiceController {
  +ServiceCatalogService serviceCatalogService
  +ApplicationRequirements applicationRequirements
  +listServices(req, res)
  +getServiceById(req, res)
  +getApplicationRequirements(req, res)
}
class ApplicationController {
  +ApplicationService applicationService
  +submitApplication(req, res)
  +prepareApplication(req, res)
  +getApplicationByTrackingId(req, res)
  +getApplicationsByUser(req, res)
  +handleError(res, error)
}
class OfficeController {
  +OfficeService officeService
  +getNearbyOffices(req, res)
}
class OfficeFeedbackController {
  +OfficeFeedbackService service
  +submit(req, res)
  +summary(req, res)
  +handle(res, action)
}
class AssistantController {
  +AssistantService assistantService
  +query(req, res)
}
class AuthMiddleware {
  +jsonwebtoken jwt
  +Object environment
  +protect(req, res, next)
}

class ApplicationService {
  +IGovernmentProvider provider
  +ApplicationRepository applicationRepository
  +ServiceRepository serviceRepository
  +IdentityClient identityClient
  +submitApplication(userId, serviceId, officeId, submittedData)
  +prepareApplication(userId, payload, authorization)
  +getApplicationByTrackingId(trackingId, requestingUserId)
  +getApplicationsByUser(userId)
}
class ServiceCatalogService {
  +ServiceRepository serviceRepository
  +ServiceSnapshotResolver snapshotResolver
  +listServices(filters)
  +getServiceById(serviceId)
}
class OfficeService {
  +OfficeRepository officeRepository
  +String timeZone
  +String[] days
  +getNearbyOffices(lat, lng, serviceId)
  +haversineDistance(lat, lng, location)
  +isCurrentlyOpen(openingHours, now)
}
class OfficeFeedbackService {
  +OfficeRepository officeRepository
  +ServiceRepository serviceRepository
  +OfficeFeedbackRepository feedbackRepository
  +submit(userId, officeId, data)
  +summary(officeId, serviceId)
  +validateCorrections(value)
}
class AssistantService {
  +AiClient aiClient
  +ServiceCatalogService serviceCatalogService
  +classifyAndFetch(message)
  +getConfidenceThreshold()
}
class ServiceSnapshotResolver {
  +CrawlerRepository crawlerRepository
  +resolveServices(services)
}
class CrawlerValidationService {
  +GovernmentService model
  +Set allowedFields
  +validatePatch(record)
}
class ApplicationRequirements {
  +Object definitions
  +Object defaultRequirements
  +getRequirements(serviceId)
}

GovernmentRouter --> ServiceController
GovernmentRouter --> ApplicationController
GovernmentRouter --> OfficeController
GovernmentRouter --> OfficeFeedbackController
GovernmentRouter --> AssistantController
GovernmentRouter --> AuthMiddleware
ApplicationController --> ApplicationService
ServiceController --> ServiceCatalogService
ServiceController --> ApplicationRequirements
OfficeController --> OfficeService
OfficeFeedbackController --> OfficeFeedbackService
AssistantController --> AssistantService
ApplicationService --> IGovernmentProvider
ApplicationService --> ApplicationRepository
ApplicationService --> ServiceRepository
ApplicationService --> IdentityClient
ServiceCatalogService --> ServiceRepository
ServiceCatalogService --> ServiceSnapshotResolver
AssistantService --> AiClient
AssistantService --> ServiceCatalogService
```

## Persistence, crawler, provider, and startup layers

```mermaid
classDiagram
direction LR

class ApplicationRepository {
  +GovernmentApplication model
  +create(data)
  +findByTrackingId(trackingId)
  +findByUserId(userId)
  +updateStatus(trackingId, status, timestamp)
}
class ServiceRepository {
  +GovernmentService model
  +findAll(filters)
  +findByServiceId(serviceId)
  +create(data)
  +search(query)
}
class OfficeRepository {
  +GovernmentOffice model
  +findByServiceCapability(serviceId)
  +findAll()
  +findById(id)
}
class OfficeFeedbackRepository {
  +OfficeFeedback model
  +save(key, data)
  +counts(officeId, serviceId)
}
class CrawlerRepository {
  +GovernmentServiceSnapshot snapshotModel
  +CrawlerRun runModel
  +upsertServicePatch(data)
  +findByServiceIds(serviceIds)
  +startRun(data)
  +finishRun(id, update)
}

class IGovernmentProvider {
  <<interface-like>>
  +submitApplication(serviceId, submittedData)
  +getStatus(providerReference)
}
class MockNadraProvider {
  +Map statuses
  +submitApplication(serviceId, submittedData)
  +getStatus(providerReference)
}
class GovernmentProviderFactory {
  +Class ProviderClass
  +create()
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
class DgipPassportCrawler
class StructuredOfficialCrawler {
  +Array pages
}
class OfficialCrawlerRegistry {
  +Function[] factories
  +createOfficialCrawlers()
}
class CrawlerScheduler {
  +Boolean running
  +CrawlerRepository crawlerRepository
  +OfficialCrawlerRegistry crawlerRegistry
  +runCrawler(crawler)
  +runDgipCrawler()
  +runAllOfficialCrawlers()
  +scheduleGovernmentCrawlers()
}
class SourceExtractors {
  +drivingRequirements(raw)
  +policeClearance(raw)
  +birthRegistration(raw)
  +degreeAttestation(raw)
}
class DatabaseConnection {
  +Mongoose mongoose
  +String[] dnsServers
  +connect()
}
class GovernmentServer {
  +Express app
  +Number port
  +DatabaseConnection connectDB
  +createApp()
  +start()
}

IGovernmentProvider <|-- MockNadraProvider
GovernmentProviderFactory ..> MockNadraProvider : creates
BaseCrawler <|-- DgipPassportCrawler
BaseCrawler <|-- StructuredOfficialCrawler
OfficialCrawlerRegistry ..> BaseCrawler : creates
CrawlerScheduler --> OfficialCrawlerRegistry
CrawlerScheduler --> CrawlerRepository
GovernmentServer --> DatabaseConnection
GovernmentServer --> GovernmentRouter
GovernmentServer --> CrawlerScheduler
```

## Model classes

`GovernmentService`, `GovernmentOffice`, `GovernmentApplication`, `OfficeFeedback`,
`GovernmentServiceSnapshot`, and `CrawlerRun` remain Mongoose model classes. Their schema paths are
their domain attributes. They inherit model methods such as `find()`, `findOne()`, `create()`, and
`findOneAndUpdate()`, while documents inherit `save()` and validation behavior. No artificial
business methods were added to these persistence records; business behavior remains in the service
classes and persistence queries remain in repository classes.

## Compatibility contract

For example, `serviceCatalogService.js` exports `ServiceCatalogService` and a default
`serviceCatalogService` instance, while still exporting `listServices()` and `getServiceById()` with
their old names. The same pattern is used across converted controllers, services, repositories,
integrations, middleware, crawler orchestration, and routes. Therefore the HTTP paths, response
shapes, status codes, validation rules, database schemas, and crawler schedules are unchanged.
