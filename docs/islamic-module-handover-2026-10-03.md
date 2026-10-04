# Islamic module — continuation after the previous summary

Updated: 3 October 2026. Read this together with the earlier full project summary.

## How to help the user

Explain simply, one step at a time. Provide complete file contents when creating
or changing code, so the user can copy/paste. Complete the backend before the
Flutter frontend. Use npm.cmd in PowerShell. Keep credentials private.

Project: D:\Desktop\Prayer and Education Module
Islamic service: backend/services/islamic-service (port 5006).
Health service uses 5005 and belongs to the user's friend; do not modify it.

## Completed since the previous summary

1. Diagnosed the MongoDB connection failure locally without printing credentials.
   The MONGO_URI value did not have a valid mongodb:// or mongodb+srv:// prefix.
   A connection attempt returned MongoParseError, not an Atlas connectivity error.
2. The user corrected the Islamic .env connection string by copying the complete
   Education URI and changing only its database name to pakistanone_islamic.
3. The user restarted the service. Their screenshot confirmed:

   MongoDB connected: pakistanone_islamic
   Islamic service running on port 5006

4. The user also confirmed http://localhost:5006/api/islamic/health works with the
   database connected. Do not repeat the earlier connection troubleshooting unless
   a new failure occurs. The active state of the server in a later chat is unknown.
5. We selected the general prayer-calendar backend as the next feature, separate
   from mosque jamaat schedules.
6. The user supplied twelve monthly calendar photographs and three close-ups.
   Copies of all fifteen images were saved inside the project. They do not need
   to be requested again unless a particular number is genuinely unreadable.
7. Saved source notes in the calendar README. No new prayer API/model/import code
   was built during these steps. No calendar rows were imported into Atlas.

## Files already saved

Relative to the project root:

- backend/services/islamic-service/src/data/prayer-calendar/README.md
- backend/services/islamic-service/src/data/prayer-calendar/source-images/01.jpeg
  through 12.jpeg: January through December, respectively.
- backend/services/islamic-service/src/data/prayer-calendar/source-images/notes-1.jpeg
  (lower notes, including Fajr azaan and Asr convention).
- backend/services/islamic-service/src/data/prayer-calendar/source-images/notes-2.jpeg
  (upper notes, including Zawal precaution).
- backend/services/islamic-service/src/data/prayer-calendar/source-images/notes-3.jpeg
  (large column headings and December sample rows).

The original images remain in C:\Users\GCA\Downloads. Use project copies for
continuation. There is not yet a JSON/CSV file containing the daily timings.

## What the supplied calendar says

The title describes a perpetual timetable for prayer, sehri and iftar, covering
Abbottabad, Mansehra and surrounding areas. February includes a 29th-day row.
This is the user's chosen local source; do not claim independent verification of
every printed value or indefinite astronomical accuracy.

Columns, right to left: date, Subh Sadiq, sunrise (Tulu Aftab), Zawal Aftab,
Misl Awwal, Asr, Maghrib, Isha. Each printed time has hour and minute subcolumns.

The interpretation communicated to the user is:

| App field | Source/mapping |
| --- | --- |
| Fajr start | Subh Sadiq |
| Sunrise | Tulu Aftab |
| Zuhr | Listed Zawal plus five minutes, following the source's precaution note |
| Asr — Hanafi | Separate Asr column |
| Asr — Shafi'i | Misl Awwal column |
| Maghrib | Maghrib column |
| Isha | Isha column |

The notes recommend Fajr azaan ten minutes after Subh Sadiq as a precaution.
Keep that note separate: do not silently add ten minutes to Fajr start, and do not
treat it as a mosque's actual azaan or jamaat schedule.

Preserve listed Zawal separately from derived Zuhr. Preserve both Asr columns and
label the convention. These mappings describe this calendar, not universal
religious rulings. Review the saved close-ups when implementing the mapping.

Use Asia/Karachi local time. Preserve month/day data for the perpetual calendar;
only return February 29 when the requested year is a leap year. The detailed date
validation and storage schema have not yet been implemented.

## What remains — immediate next task

1. Inspect the saved calendar photos and source notes.
2. Create a structured data file by transcribing all daily rows (366 including
   February 29), preserving all seven printed timing columns and source metadata.
3. Check every row against the images. Validate date coverage, duplicate dates,
   valid hours/minutes, AM/PM conversion and suspicious discontinuities. Do not
   invent unreadable values, interpolate them silently, or call unreviewed data
   verified. Ask only for specific unreadable details if needed.
4. Build the Mongoose model, read API and repeatable import script. Use the existing
   service's style, inspect its files first, and give complete changed code files.
5. Import the checked data into pakistanone_islamic and test a selected date.
   Connection success alone has not created/imported the prayer-calendar dataset.

At the stopping point, the user asked for this handover file because their usage
limit was nearing. The next chat should continue with calendar transcription and
the prayer-timings backend, not repeat cluster setup or request all images again.

## Broader plan remains unchanged

Backend first, then Flutter. Later work includes religious content (names/duas),
mosque map and registration, dated jamaat schedules and ten-day bulk editing,
community timekeeper voting/management (rules still to finalize), gateway/auth
integration, and Android notification-triggered temporary Prayer Quiet Mode.
General prayer calendar data must stay separate from mosque-specific jamaat data.
Consult the earlier full summary for details; none of these later features were
implemented in this continuation.
