# Relationships

| Source ID | Type | Target ID | Multiplicities | Evidence |
|---|---|---|---|---|
| government.MockNadraProvider | generalization | government.IGovernmentProvider | unknown / unknown | `backend/services/government-service/providers/MockNadraProvider.js` |
| government.DgipPassportCrawler | generalization | government.BaseCrawler | unknown / unknown | `backend/services/government-service/crawlers/DgipPassportCrawler.js` |
| government.StructuredOfficialCrawler | generalization | government.BaseCrawler | unknown / unknown | `backend/services/government-service/crawlers/StructuredOfficialCrawler.js` |
| government.ApplicationService | association | government.IGovernmentProvider | 1 / 1 | `backend/services/government-service/services/applicationService.js` |
| auth_and_finance.Otp | association | auth_and_finance.User | unknown / unknown | `backend/services/auth-service/src/models/Otp.js` |
| auth_and_finance.FinanceBook | association | auth_and_finance.User | unknown / unknown | `backend/services/auth-service/src/models/FinanceBook.js` |
| auth_and_finance.UserPersonalization | association | auth_and_finance.User | unknown / unknown | `backend/services/auth-service/src/models/UserPersonalization.js` |
| health.MedicineFeedback | association | health.Medicine | unknown / unknown | `backend/services/health-service/models/MedicineFeedback.js` |
| alerts_and_safety.AlertInteraction | association | alerts_and_safety.Announcement | unknown / unknown | `backend/services/alerts-service/src/models/AlertInteraction.js` |
| identity.DocumentConsent | association | identity.IdentityDocument | unknown / unknown | `backend/services/identity-service/models/DocumentConsent.js` |
| identity.IdentityNotification | association | identity.IdentityDocument | unknown / unknown | `backend/services/identity-service/models/IdentityNotification.js` |
| islamic.MosqueManager | association | islamic.Mosque | unknown / unknown | `backend/services/islamic-service/src/models/MosqueManager.js` |
| islamic.JamaatTiming | association | islamic.Mosque | unknown / unknown | `backend/services/islamic-service/src/models/JamaatTiming.js` |
| islamic.JamaatTiming | association | islamic.MosqueManager | unknown / unknown | `backend/services/islamic-service/src/models/JamaatTiming.js` |
| islamic.ManagerRating | association | islamic.MosqueManager | unknown / unknown | `backend/services/islamic-service/src/models/ManagerRating.js` |
| islamic.ManagerRating | association | islamic.Mosque | unknown / unknown | `backend/services/islamic-service/src/models/ManagerRating.js` |
| islamic.SilentModeSubscription | association | islamic.Mosque | unknown / unknown | `backend/services/islamic-service/src/models/SilentModeSubscription.js` |
| government.GovernmentApplication | dependency | government.GovernmentService | unknown / unknown | `backend/services/government-service/models/GovernmentApplication.js` |
| government.GovernmentServiceSnapshot | dependency | government.GovernmentService | unknown / unknown | `backend/services/government-service/models/GovernmentServiceSnapshot.js` |
| government.OfficeFeedback | dependency | government.GovernmentOffice | unknown / unknown | `backend/services/government-service/models/OfficeFeedback.js` |
| alerts_and_safety.SosSession | dependency | alerts_and_safety.SafetyNetwork | unknown / unknown | `backend/services/alerts-service/src/services/sosService.js` |
