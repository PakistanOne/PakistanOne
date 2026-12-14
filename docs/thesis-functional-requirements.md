# 2.4 Functional Requirements

Table 2.1 records PakistanOne's functional requirements at the feature level. Each row identifies the screen and interactive element from which the requirement is derived. The mockup identifiers M1-M9 below are **provisional screen groups**; the final screen and element references must be assigned after the mockups are versioned. A feature may span more than one screen. These requirements describe the intended system and do not assert that every feature is complete.

## Module 1: Authentication and User Management

| Feature (mockup, UI element) | Functional requirement (ID: statement) | Business rule |
|---|---|---|
| Register account (M1, registration form) | **FR1.1:** The system shall register a user using a unique email address, name, and password after validating the entered details. | The password must meet the configured policy. |
| Verify email (M1, OTP form) | **FR1.2:** The system shall verify the user's email address using a time-limited one-time code when email verification is required. | Expired or incorrect codes must be rejected. |
| Sign in (M1, sign-in form) | **FR1.3:** The system shall authenticate a registered user using email and password and start a session after successful verification. | Credentials must be checked against the stored password hash. |
| Google sign-in (M1, Google button) | **FR1.4:** The system shall allow a user to sign in with a verified Google account and associate it with the corresponding application account. | An email address must not create duplicate user accounts. |
| Recover password (M1, forgot-password and OTP forms) | **FR1.5:** The system shall allow a user to reset their password after verifying a code sent to the registered email address. | Codes expire after the configured period. |
| View and edit account (M1, account form) | **FR1.6:** The system shall allow an authenticated user to view and update permitted account details. | The email address remains unique. |
| Sign out (M1, sign-out control) | **FR1.7:** The system shall end the user's local session and remove locally stored access credentials when the user signs out. | A removed token cannot be used by that device unless a new session is established. |

## Module 2: E-Identity and Document Safe

| Feature (mockup, UI element) | Functional requirement (ID: statement) | Business rule |
|---|---|---|
| Manage identity profile (M2, identity form) | **FR2.1:** The system shall allow an authenticated user to create, view, and update their identity profile. | Only the profile owner may access or change private details. |
| Record health details (M2, health-details form) | **FR2.2:** The system shall allow a user to record and revise their blood group and other supported health details. | Blood group is user-provided and must not be treated as clinically verified. |
| Store documents (M2, add-document control) | **FR2.3:** The system shall allow a user to upload and privately view supported identity documents in their Document Safe. | Access requires authentication and document ownership. |
| Review extracted details (M2, document review form) | **FR2.4:** The system shall extract supported text from an uploaded document and allow the user to review or correct it before saving. | Unreviewed extraction must not be treated as confirmed identity data. |
| Manage documents (M2, document actions) | **FR2.5:** The system shall allow a user to update supported document metadata and remove their own documents. | Retention and deletion follow the user's consent and applicable storage rules. |
| Document expiry (M2, expiry field and notice) | **FR2.6:** The system shall show an in-app notice when a stored document is nearing or has passed its recorded expiry date. | A notice depends on a valid stored expiry date. |
| Consent to document use (M2, consent selector) | **FR2.7:** The system shall allow a user to approve the use of a selected document reference for a supported government application. | The application receives an authorized reference, not an unrestricted copy of the document. |

## Module 3: Government Services

| Feature (mockup, UI element) | Functional requirement (ID: statement) | Business rule |
|---|---|---|
| Browse services (M3, category list) | **FR3.1:** The system shall display available government service categories and their services. | Only catalogued services are displayed. |
| Search services (M3, search field) | **FR3.2:** The system shall return government services matching the user's entered name, category, or supported keyword. | Empty results must be identified as such. |
| View guidance (M3, service detail) | **FR3.3:** The system shall display available eligibility, required documents, steps, fees, office details, and official links for a selected service. | Display only fields supported by the stored source data; identify missing information. |
| Open official source (M3, official-source link) | **FR3.4:** The system shall open the recorded official source for a selected service. | The destination must be an approved official link. |
| Find offices (M3, nearby offices and map) | **FR3.5:** The system shall show available government offices relevant to the selected service and location, including contact and map details when available. | Location-dependent results require location access or a user-selected area. |
| Ask government assistant (M3, question field) | **FR3.6:** The system shall classify a user's supported government-service question and return matching service guidance or a clarification response. | An unsupported or uncertain question must not be presented as a confident match. |
| Prepare application (M3, apply form) | **FR3.7:** The system shall allow a user to prepare and review a supported government-service application using entered details and consented document references. | Preparation within PakistanOne does not imply submission to a government authority. |

## Module 4: Health Services

| Feature (mockup, UI element) | Functional requirement (ID: statement) | Business rule |
|---|---|---|
| Select health need (M4, health categories) | **FR4.1:** The system shall allow a user to select a supported health need or facility category. | Categories correspond to available search filters. |
| Find facilities (M4, nearby results) | **FR4.2:** The system shall display relevant available hospitals, clinics, pharmacies, laboratories, or emergency facilities for the selected area. | Nearby distance requires usable location data. |
| View facility (M4, facility details) | **FR4.3:** The system shall display available address, contact, hours, distance, and map information for a selected facility. | Missing fields must not be fabricated. |
| Navigate and call (M4, directions and call controls) | **FR4.4:** The system shall open available navigation or phone actions for a selected facility. | The action is shown only when the required destination or number is available. |
| Request blood (M4, blood request form) | **FR4.5:** The system shall allow an authenticated user to create a time-limited blood donation request with a required blood group, location, contact method, and urgency details. | A request must expire or be closed; it is not a verified medical order. |
| Distribute blood request (M4, request notification) | **FR4.6:** The system shall notify eligible users about an active blood request and identify matching blood groups where users have supplied that information. | Match indicators depend on user-provided blood groups; broad sharing must not label nonmatching users as compatible. |
| Respond to blood request (M4, response control) | **FR4.7:** The system shall allow a notified user to respond to an active blood request and allow the requester to view responses. | Responses are unavailable after the request has ended or expired. |
| Close blood request (M4, request status) | **FR4.8:** The system shall allow the requester to close their request and remove it from active request listings. | Only the requester or an authorized moderator may close the request. |

## Module 5: Islamic Services

| Feature (mockup, UI element) | Functional requirement (ID: statement) | Business rule |
|---|---|---|
| Prayer times (M5, prayer schedule) | **FR5.1:** The system shall show prayer times for the selected or current location and date. | The displayed calculation method and location must be identifiable. |
| Qibla (M5, Qibla display) | **FR5.2:** The system shall calculate and display the Qibla direction for an available location. | The feature must indicate when location or device orientation is unavailable. |
| Find Islamic places (M5, nearby places) | **FR5.3:** The system shall show available nearby mosques, madrassas, Islamic centres, and prayer places. | Nearby results depend on location access or a selected area. |
| Read and listen to Quran (M5, surah reader and audio controls) | **FR5.4:** The system shall allow a user to select a surah or verse and read its available text or play its available recitation. | Playback requires an available audio source. |
| Mosque silent mode (M5, silent-mode settings) | **FR5.5:** The system shall allow a user to enable location-based mosque sound-mode assistance and restore the previous sound mode when the relevant session ends. | Changes require user consent and device permissions; restore the recorded previous mode. |
| Tasbeeh (M5, counter control) | **FR5.6:** The system shall count user-initiated Tasbeeh taps and allow the user to reset the count. | Reset occurs only on user request. |
| Zakat calculation (M5, Zakat form) | **FR5.7:** The system shall calculate an indicative Zakat amount from user-entered eligible assets and liabilities. | Show the calculation basis and label the result as an estimate. |

## Module 6: Alerts and Safety

| Feature (mockup, UI element) | Functional requirement (ID: statement) | Business rule |
|---|---|---|
| Manage trusted contacts (M6, contacts form) | **FR6.1:** The system shall allow an authenticated user to add, view, edit, and remove trusted contacts. | Contact information must pass the supported format validation. |
| Initiate SOS (M6, SOS control) | **FR6.2:** The system shall create an active SOS session when the user triggers SOS and identify eligible trusted contacts. | If no contact is eligible, the system must clearly state that no contact alert can be sent. |
| Share SOS details (M6, SOS confirmation and status) | **FR6.3:** The system shall send available SOS details and current location, when available, to eligible trusted contacts and display the delivery state to the user. | An unavailable location must be marked as unavailable, not replaced with a guessed position. |
| End SOS (M6, end-session control) | **FR6.4:** The system shall allow the user to end an active SOS session and display its final state. | Only an authorized user may end their session. |
| Create community alert (M6, alert form) | **FR6.5:** The system shall allow an authenticated user to submit a community safety alert with a category, description, and relevant area. | Alerts follow the defined moderation and expiry rules. |
| View relevant alerts (M6, alert list and filters) | **FR6.6:** The system shall show active community alerts relevant to a selected area and category. | Expired or removed alerts must not appear as active. |

## Module 7: Education Services

| Feature (mockup, UI element) | Functional requirement (ID: statement) | Business rule |
|---|---|---|
| Search institutions (M7, institution search) | **FR7.1:** The system shall search available institutions by supported name, city, type, or program filters. | Results reflect the indexed institution data. |
| View institution (M7, institution details) | **FR7.2:** The system shall display available address, contact, programs, admissions information, and source details for a selected institution. | Missing or unavailable information must be distinguished from confirmed details. |
| Compare suitable options (M7, preference form and results) | **FR7.3:** The system shall present suitable institutions based on the supported academic and location preferences entered by the user. | The results must follow available eligibility data and must not guarantee admission. |
| View admission updates (M7, updates list) | **FR7.4:** The system shall display available admission or academic notices with their source and date. | Outdated notices must not be shown as current. |
| View schedule (M7, schedule search) | **FR7.5:** The system shall display an available institution or program schedule matching the user's selection. | If no current schedule is available, show an unavailable state. |

## Module 8: Dashboard and News

| Feature (mockup, UI element) | Functional requirement (ID: statement) | Business rule |
|---|---|---|
| Open modules (M8, dashboard shortcuts) | **FR8.1:** The system shall display entry points to the nine modules and open the selected module. | Shortcuts must lead to their corresponding module screens. |
| Select news area (M8, area selector) | **FR8.2:** The system shall allow a user to choose a supported local area for news. | The selected area determines the local feed. |
| Choose categories (M8, category preferences) | **FR8.3:** The system shall allow a user to enable or disable supported news categories. | Disabled categories must be excluded from the personalized feed. |
| Browse news (M8, carousel and news list) | **FR8.4:** The system shall display available news for the selected area and categories in the dashboard carousel and news list. | Show the publication time and identify empty or unavailable results. |
| Read news preview (M8, article detail) | **FR8.5:** The system shall show the article headline, source, available short preview, and image when provided, and allow the user to open the source article. | An absent preview or image must have a clear fallback; the app must not invent article text. |
| Refresh news (M8, refresh control) | **FR8.6:** The system shall request updated news when the user refreshes or reopens the feed. | A failed refresh must preserve a clear error or last-available state. |

## Module 9: Finance and Bills

| Feature (mockup, UI element) | Functional requirement (ID: statement) | Business rule |
|---|---|---|
| Browse bill services (M9, category and provider selector) | **FR9.1:** The system shall display supported bill categories and providers with their available inquiry or payment guidance. | Only supported providers and actions are shown. |
| Add or scan bill (M9, add bill control) | **FR9.2:** The system shall allow a user to enter a provider, reference, amount, and due date or scan a bill and review extracted fields before saving. | The entered amount is user supplied; scanned fields require review. |
| Manage bill reminders (M9, bill card and reminder control) | **FR9.3:** The system shall list saved bills and allow a user to edit or remove them and configure due-date reminders. | A reminder requires a valid due date and device notification permission. |
| Manage money (M9, money and budget tabs) | **FR9.4:** The system shall allow a user to record money entries and set a monthly budget. | Budget summaries use the user's recorded amounts. |
| Manage savings (M9, savings tab) | **FR9.5:** The system shall allow a user to create a savings goal and track recorded progress toward it. | Progress reflects saved user entries, not a bank balance. |
| Find payment guidance (M9, payment guides and places) | **FR9.6:** The system shall display available payment guidance and listed places for a selected provider or area. | PakistanOne does not execute or confirm a financial transaction; unavailable live locations must be identified. |

### Mockup reference key for the next step

M1 Authentication; M2 E-Identity; M3 Government; M4 Health; M5 Islamic; M6 Alerts and Safety; M7 Education; M8 Dashboard and News; M9 Finance and Bills. These are planning labels, **not claims that mockups with those identifiers already exist**. During mockup versioning, replace each provisional M reference with the actual screen version and specific UI element shown in the final mockup. Keep the FR identifiers stable where the feature meaning is unchanged.
