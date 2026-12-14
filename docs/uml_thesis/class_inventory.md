# Class inventory

| Class | Type | Module | Responsibility | Source file |
|---|---|---|---|---|
| FinanceBook | Mongoose-generated model | Auth & finance | Persists FinanceBook documents | `backend/services/auth-service/src/models/FinanceBook.js` |
| Otp | Mongoose-generated model | Auth & finance | Persists Otp documents | `backend/services/auth-service/src/models/Otp.js` |
| PaymentPlaceCache | Mongoose-generated model | Auth & finance | Persists PaymentPlaceCache documents | `backend/services/auth-service/src/models/PaymentPlaceCache.js` |
| ServiceRequest | Mongoose-generated model | Auth & finance | Persists ServiceRequest documents | `backend/services/auth-service/src/models/ServiceRequest.js` |
| User | Mongoose-generated model | Auth & finance | Persists User documents | `backend/services/auth-service/src/models/User.js` |
| UserPersonalization | Mongoose-generated model | Auth & finance | Persists UserPersonalization documents | `backend/services/auth-service/src/models/UserPersonalization.js` |
| CrawlerRun | Mongoose-generated model | Government | Persists CrawlerRun documents | `backend/services/government-service/models/CrawlerRun.js` |
| GovernmentApplication | Mongoose-generated model | Government | Persists GovernmentApplication documents | `backend/services/government-service/models/GovernmentApplication.js` |
| GovernmentOffice | Mongoose-generated model | Government | Persists GovernmentOffice documents | `backend/services/government-service/models/GovernmentOffice.js` |
| GovernmentService | Mongoose-generated model | Government | Persists GovernmentService documents | `backend/services/government-service/models/GovernmentService.js` |
| GovernmentServiceSnapshot | Mongoose-generated model | Government | Persists GovernmentServiceSnapshot documents | `backend/services/government-service/models/GovernmentServiceSnapshot.js` |
| OfficeFeedback | Mongoose-generated model | Government | Persists OfficeFeedback documents | `backend/services/government-service/models/OfficeFeedback.js` |
| DocumentConsent | Mongoose-generated model | Identity | Persists DocumentConsent documents | `backend/services/identity-service/models/DocumentConsent.js` |
| EIdentityProfile | Mongoose-generated model | Identity | Persists EIdentityProfile documents | `backend/services/identity-service/models/EIdentityProfile.js` |
| IdentityDocument | Mongoose-generated model | Identity | Persists IdentityDocument documents | `backend/services/identity-service/models/IdentityDocument.js` |
| IdentityNotification | Mongoose-generated model | Identity | Persists IdentityNotification documents | `backend/services/identity-service/models/IdentityNotification.js` |
| HealthFacility | Mongoose-generated model | Health | Persists HealthFacility documents | `backend/services/health-service/models/HealthFacility.js` |
| Hospital | Mongoose-generated model | Health | Persists Hospital documents | `backend/services/health-service/models/Hospital.js` |
| Medicine | Mongoose-generated model | Health | Persists Medicine documents | `backend/services/health-service/models/Medicine.js` |
| MedicineFeedback | Mongoose-generated model | Health | Persists MedicineFeedback documents | `backend/services/health-service/models/MedicineFeedback.js` |
| Institute | Mongoose-generated model | Education | Persists Institute documents | `backend/services/education-service/src/models/Institute.js` |
| AlertDevice | Mongoose-generated model | Alerts & safety | Persists AlertDevice documents | `backend/services/alerts-service/src/models/AlertDevice.js` |
| AlertInteraction | Mongoose-generated model | Alerts & safety | Persists AlertInteraction documents | `backend/services/alerts-service/src/models/AlertInteraction.js` |
| AlertPreferences | Mongoose-generated model | Alerts & safety | Persists AlertPreferences documents | `backend/services/alerts-service/src/models/AlertPreferences.js` |
| Announcement | Mongoose-generated model | Alerts & safety | Persists Announcement documents | `backend/services/alerts-service/src/models/Announcement.js` |
| SafetyNetwork | Mongoose-generated model | Alerts & safety | Persists SafetyNetwork documents | `backend/services/alerts-service/src/models/SafetyNetwork.js` |
| SosSession | Mongoose-generated model | Alerts & safety | Persists SosSession documents | `backend/services/alerts-service/src/models/SosSession.js` |
| VerificationNetwork | Mongoose-generated model | Alerts & safety | Persists VerificationNetwork documents | `backend/services/alerts-service/src/models/VerificationNetwork.js` |
| AsmaUlHusna | Mongoose-generated model | Islamic | Persists AsmaUlHusna documents | `backend/services/islamic-service/src/models/AsmaUlHusna.js` |
| Azkar | Mongoose-generated model | Islamic | Persists Azkar documents | `backend/services/islamic-service/src/models/Azkar.js` |
| JamaatTiming | Mongoose-generated model | Islamic | Persists JamaatTiming documents | `backend/services/islamic-service/src/models/JamaatTiming.js` |
| ManagerRating | Mongoose-generated model | Islamic | Persists ManagerRating documents | `backend/services/islamic-service/src/models/ManagerRating.js` |
| Mosque | Mongoose-generated model | Islamic | Persists Mosque documents | `backend/services/islamic-service/src/models/Mosque.js` |
| MosqueManager | Mongoose-generated model | Islamic | Persists MosqueManager documents | `backend/services/islamic-service/src/models/MosqueManager.js` |
| PrayerTiming | Mongoose-generated model | Islamic | Persists PrayerTiming documents | `backend/services/islamic-service/src/models/PrayerTiming.js` |
| ProphetName | Mongoose-generated model | Islamic | Persists ProphetName documents | `backend/services/islamic-service/src/models/ProphetName.js` |
| SilentModeSubscription | Mongoose-generated model | Islamic | Persists SilentModeSubscription documents | `backend/services/islamic-service/src/models/SilentModeSubscription.js` |
| ValidationError | Concrete JavaScript class | Government | Implements ValidationError behavior | `backend/services/government-service/services/applicationService.js` |
| NotFoundError | Concrete JavaScript class | Government | Implements NotFoundError behavior | `backend/services/government-service/services/applicationService.js` |
| ForbiddenError | Concrete JavaScript class | Government | Implements ForbiddenError behavior | `backend/services/government-service/services/applicationService.js` |
| ApplicationService | Concrete JavaScript class | Government | Implements ApplicationService behavior | `backend/services/government-service/services/applicationService.js` |
| IGovernmentProvider | Base contract class (not JS interface) | Government | Implements IGovernmentProvider behavior | `backend/services/government-service/providers/IGovernmentProvider.js` |
| MockNadraProvider | Concrete JavaScript class | Government | Implements MockNadraProvider behavior | `backend/services/government-service/providers/MockNadraProvider.js` |
| BaseCrawler | Concrete JavaScript class | Government | Implements BaseCrawler behavior | `backend/services/government-service/crawlers/BaseCrawler.js` |
| DgipPassportCrawler | Concrete JavaScript class | Government | Implements DgipPassportCrawler behavior | `backend/services/government-service/crawlers/DgipPassportCrawler.js` |
| StructuredOfficialCrawler | Concrete JavaScript class | Government | Implements StructuredOfficialCrawler behavior | `backend/services/government-service/crawlers/StructuredOfficialCrawler.js` |
| AyubHospitalCrawler | Concrete JavaScript class | Health | Implements AyubHospitalCrawler behavior | `backend/services/health-service/crawlers/AyubHospitalCrawler.js` |
| JinnahHospitalCrawler | Concrete JavaScript class | Health | Implements JinnahHospitalCrawler behavior | `backend/services/health-service/crawlers/JinnahHospitalCrawler.js` |
| MedicineCrawler | Concrete JavaScript class | Health | Implements MedicineCrawler behavior | `backend/services/health-service/crawlers/MedicineCrawler.js` |
| ServiceError | Concrete JavaScript class | Shared auth | Implements ServiceError behavior | `backend/shared/authSession.js` |
