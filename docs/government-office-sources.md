# Government office listings and feedback - 8 December 2026

Office listings are saved as `dataSource: seed`. The location status records
whether a pin is source-listed, user-supplied or approximate. The review date
records a source review. An approximate pin can mark a nearby landmark or a service area.

- NADRA pins: White Rock 34.1727807,73.2270299; N-35 34.1413175,73.2134557;
  NADRA 34.1382043,73.209095; Registration Center 34.1343425,73.2032558.
- Alternate `Nadra Office` pin 34.1731894,73.2268227 is about 49 metres from
  White Rock: possible duplicate, not independently published as another office.
- Passport: [DGI&P](https://www.dgip.gov.pk/contactus/offices.php) lists House No. 878,
  near PC Hotel, Mansehra Road. The pin marks the [PC Hotel landmark](https://mapcarta.com/W308006390)
  at 34.18169,73.23091.
- Licensing: 1 Club Road, Abbottabad (34.1498195,73.2122486).
  [Office directory](https://b2c.com.pk/companies/driving_license_centers/abbottabad).
- Deputy Commissioner: https://www.openstreetmap.org/way/516038706
  (34.14267,73.21112), identified through https://mapcarta.com/W516038706.
  District portal: https://abbotabad.kp.gov.pk/.
- Birth registration: the issuing office is the Village or Neighbourhood Council
  for the place of birth. The map pin marks the Abbottabad service area.
  [KP Local Government](https://lgkp.gov.pk/pages/registration-bdmd).
- Police clearance: the [Abbottabad facilitation centre](https://www.dawn.com/news/1961974)
  handles character certificates. The approximate pin marks [Police Lines](https://pk.near-place.com/police-nearby-police-lines-abbottabad-abbottabad)
  at 34.1418542,73.2113457.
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
