# Verified relationship matrix

Null multiplicity means the source does not enforce or establish a precise bound. Cross-service identifiers are dependencies unless stronger structural evidence exists.

| Source | Type | Target | Source multiplicity | Target multiplicity | Evidence |
|---|---|---|---|---|---|
| MockNadraProvider | generalization: extends | IGovernmentProvider | unknown | unknown | `backend/services/government-service/providers/MockNadraProvider.js` (high) |
| DgipPassportCrawler | generalization: extends | BaseCrawler | unknown | unknown | `backend/services/government-service/crawlers/DgipPassportCrawler.js` (high) |
| StructuredOfficialCrawler | generalization: extends | BaseCrawler | unknown | unknown | `backend/services/government-service/crawlers/StructuredOfficialCrawler.js` (high) |
| ApplicationService | association: provider instance | IGovernmentProvider | 1 | 1 | `backend/services/government-service/services/applicationService.js` (medium) |
| Otp | association: ObjectId ref | User | unknown | unknown | `backend/services/auth-service/src/models/Otp.js` (high) |
| FinanceBook | association: ObjectId ref | User | unknown | unknown | `backend/services/auth-service/src/models/FinanceBook.js` (high) |
| UserPersonalization | association: ObjectId ref | User | unknown | unknown | `backend/services/auth-service/src/models/UserPersonalization.js` (high) |
| MedicineFeedback | association: ObjectId ref | Medicine | unknown | unknown | `backend/services/health-service/models/MedicineFeedback.js` (high) |
| AlertInteraction | association: ObjectId ref | Announcement | unknown | unknown | `backend/services/alerts-service/src/models/AlertInteraction.js` (high) |
| DocumentConsent | association: ObjectId array ref | IdentityDocument | unknown | unknown | `backend/services/identity-service/models/DocumentConsent.js` (high) |
| IdentityNotification | association: ObjectId ref | IdentityDocument | unknown | unknown | `backend/services/identity-service/models/IdentityNotification.js` (high) |
| MosqueManager | association: ObjectId ref | Mosque | unknown | unknown | `backend/services/islamic-service/src/models/MosqueManager.js` (high) |
| JamaatTiming | association: ObjectId ref | Mosque | unknown | unknown | `backend/services/islamic-service/src/models/JamaatTiming.js` (high) |
| JamaatTiming | association: ObjectId ref | MosqueManager | unknown | unknown | `backend/services/islamic-service/src/models/JamaatTiming.js` (high) |
| ManagerRating | association: ObjectId ref | MosqueManager | unknown | unknown | `backend/services/islamic-service/src/models/ManagerRating.js` (high) |
| ManagerRating | association: ObjectId ref | Mosque | unknown | unknown | `backend/services/islamic-service/src/models/ManagerRating.js` (high) |
| SilentModeSubscription | association: ObjectId ref | Mosque | unknown | unknown | `backend/services/islamic-service/src/models/SilentModeSubscription.js` (high) |
| GovernmentApplication | dependency: identifier lookup / snapshot, no database ref | GovernmentService | unknown | unknown | `backend/services/government-service/models/GovernmentApplication.js` (high) |
| GovernmentServiceSnapshot | dependency: identifier lookup / snapshot, no database ref | GovernmentService | unknown | unknown | `backend/services/government-service/models/GovernmentServiceSnapshot.js` (high) |
| OfficeFeedback | dependency: identifier lookup / snapshot, no database ref | GovernmentOffice | unknown | unknown | `backend/services/government-service/models/OfficeFeedback.js` (high) |
| SosSession | dependency: identifier lookup / snapshot, no database ref | SafetyNetwork | unknown | unknown | `backend/services/alerts-service/src/services/sosService.js` (high) |
