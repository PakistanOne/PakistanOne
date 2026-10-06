package com.example.pakistanone

import org.junit.Assert.*
import org.junit.Test
import java.util.TimeZone

class JamaatReminderPlanTest {
    @Test fun pakistanTimingDoesNotFollowPhoneTimezone() {
        val old = TimeZone.getDefault()
        try {
            TimeZone.setDefault(TimeZone.getTimeZone("America/Los_Angeles"))
            assertEquals(1791171900000L, JamaatReminderPlan.prayerAt("2026-10-05", "08:45"))
        } finally { TimeZone.setDefault(old) }
    }
    @Test fun reminderAndRestoreUseTheRequestedIntervals() {
        val prayer = JamaatReminderPlan.prayerAt("2026-10-05", "13:30")!!
        assertEquals(prayer - 300_000, JamaatReminderPlan.reminderAt(prayer))
        val tapped = prayer - 120_000
        assertEquals(tapped + 600_000, JamaatReminderPlan.restoreAt(tapped))
    }
    @Test fun automaticOnlyRunsOnceWithinTheReminderWindow() {
        val prayer = JamaatReminderPlan.prayerAt("2026-10-06", "13:30")!!
        val reminder = JamaatReminderPlan.reminderAt(prayer)
        assertTrue(JamaatReminderPlan.shouldAutoSilence(true, reminder, prayer, false))
        assertFalse(JamaatReminderPlan.shouldAutoSilence(false, reminder, prayer, false))
        assertFalse(JamaatReminderPlan.shouldAutoSilence(true, reminder, prayer, true))
        assertFalse(JamaatReminderPlan.shouldAutoSilence(true, reminder - 1, prayer, false))
        assertFalse(JamaatReminderPlan.shouldAutoSilence(true, prayer, prayer, false))
        assertEquals(prayer + 300_000, JamaatReminderPlan.restoreAt(reminder))
    }
    @Test fun invalidAndMissingTimesAreNotScheduled() {
        assertNull(JamaatReminderPlan.prayerAt("2026-02-31", "05:30"))
        assertNull(JamaatReminderPlan.prayerAt("2026-10-05", "25:00"))
        assertNull(JamaatReminderPlan.prayerAt("2026-10-05", ""))
    }
    @Test fun overlappingSilenceKeepsOriginalMode() {
        assertEquals(2, JamaatReminderPlan.originalMode(0, 1000, 2))
        assertEquals(1, JamaatReminderPlan.originalMode(1, 0, 2))
        assertEquals(0, JamaatReminderPlan.originalMode(0, 0, 2))
    }
    @Test fun staleAlarmCannotEndANewerSilentSession() {
        assertFalse(JamaatReminderPlan.shouldRestore(1000, 2000, false))
        assertTrue(JamaatReminderPlan.shouldRestore(2000, 2000, false))
        assertTrue(JamaatReminderPlan.shouldRestore(1000, 2000, true))
        assertFalse(JamaatReminderPlan.shouldRestore(2000, 0, true))
    }
}
