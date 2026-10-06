package com.example.pakistanone

import java.text.SimpleDateFormat
import java.util.Locale
import java.util.TimeZone

object JamaatReminderPlan {
    const val BEFORE_MS = 5 * 60_000L
    const val SILENT_MS = 10 * 60_000L
    fun prayerAt(date: String, time: String): Long? {
        if (!Regex("^\\d{4}-\\d{2}-\\d{2}$").matches(date) ||
            !Regex("^([01]\\d|2[0-3]):[0-5]\\d$").matches(time)) return null
        return try {
            SimpleDateFormat("yyyy-MM-dd HH:mm", Locale.US).apply {
                timeZone = TimeZone.getTimeZone("Asia/Karachi")
                isLenient = false
            }.parse("$date $time")?.time
        } catch (_: Exception) { null }
    }
    // Existing configurations remain manual until the user explicitly opts in.
    fun shouldAutoSilence(automatic: Boolean, now: Long, prayerAt: Long, triggered: Boolean) =
        automatic && !triggered && now >= reminderAt(prayerAt) && now < prayerAt
    fun reminderAt(prayerAt: Long) = prayerAt - BEFORE_MS
    fun restoreAt(tappedAt: Long) = tappedAt + SILENT_MS
    fun originalMode(currentMode: Int, existingDeadline: Long, existingMode: Int) =
        if (existingDeadline > 0) existingMode else currentMode
    fun shouldRestore(now: Long, deadline: Long, manual: Boolean) =
        deadline > 0 && (manual || now >= deadline)
}
