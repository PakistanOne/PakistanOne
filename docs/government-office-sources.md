# Government office listings and feedback — 5 October 2026

Office pins supplied by the project owner are saved as `dataSource: seed`, with
`locationStatus: user-supplied`; they are not labelled crawler output or officially verified.
The seed stores source links and a review date. This date records a source review, not a visit.
All service mappings are candidate mappings; branch availability remains unconfirmed.

- NADRA pins: White Rock 34.1727807,73.2270299; N-35 34.1413175,73.2134557;
  NADRA 34.1382043,73.209095; Registration Center 34.1343425,73.2032558.
- Alternate `Nadra Office` pin 34.1731894,73.2268227 is about 49 metres from
  White Rock: possible duplicate, not independently published as another office.
- Passport: 34.1820515,73.2790282; licensing: 34.1498195,73.2122486.
  The driving-office link was supplied twice and is stored once.
- Deputy Commissioner: https://www.openstreetmap.org/way/516038706
  (34.14267,73.21112), identified through https://mapcarta.com/W516038706.
  District portal: https://abbotabad.kp.gov.pk/. Exact domicile desk not confirmed.
- Birth registration: https://www.lgkp.gov.pk/page/village-neighbourhood-councils
  identifies the relevant council as responsible. The area pin is approximate,
  not a verified council building; jurisdiction must be confirmed.
- Police: https://abbottabadpolice.kp.gov.pk/ . The area pin is approximate;
  current PAL entrance is not verified.
- HEC now describes fully online, paperless attestation without office visits:
  https://www.hec.gov.pk/english/services/students/das/Pages/Degree-Attestation.aspx
  and https://www.hec.gov.pk/english/HECAnnouncements/Pages/OPDAS.aspx.
  No Abbottabad/Haripur HEC office is claimed. FBR status remains online.

`node seed/offices.js` upserts nine curated listings. Previous illustrative seed
records are deactivated (recoverable); DGIP crawler records are not modified.
Unknown hours and wait times are not fabricated. Directions remain available
for approximate markers, which carry an explicit note.

## Feedback

GET `/government/offices/:officeId/feedback?serviceId=...` returns anonymous counts.
POST to the same path requires JWT. Body: `serviceId`, `visited` (boolean),
`serviceAvailable` and `locationCorrect` (`yes`, `no`, `unsure`), optional
`correctionType` (`address`, `hours`, `contact`, `service`, `other`) and `comment`.
One report per authenticated user/office/service is enforced by a unique index;
resubmission updates that report. Non-visitors can propose corrections but cannot
vote on their visit. Availability percentage uses yes/(yes+no); unsure is shown
separately. Raw comments and user IDs are not exposed publicly. Suggestions remain
pending for manual review and do not automatically change offices. There is no
admin review UI in this version. Visitor reports are not official verification.
