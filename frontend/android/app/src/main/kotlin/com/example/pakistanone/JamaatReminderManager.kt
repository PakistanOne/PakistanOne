package com.example.pakistanone

import android.Manifest
import android.app.*
import android.app.job.JobInfo
import android.app.job.JobScheduler
import android.content.*
import android.content.pm.PackageManager
import android.media.AudioManager
import android.net.Uri
import android.os.Build
import android.os.SystemClock
import android.provider.Settings
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL
import java.text.SimpleDateFormat
import java.util.*

/** Native alarms/actions continue without a Flutter engine or open Activity. */
object JamaatReminderManager {
    val executor = java.util.concurrent.Executors.newSingleThreadExecutor()
    const val CHANNEL = "jamaat_reminders"
    const val REMIND = "com.example.pakistanone.JAMAAT_REMIND"
    const val SILENCE = "com.example.pakistanone.JAMAAT_SILENCE"
    const val RESTORE = "com.example.pakistanone.JAMAAT_RESTORE"
    const val JOB = 7401
    const val ACTIVE_NOTIFICATION = 7402
    private val prayers = listOf("fajr", "dhuhr", "asr", "maghrib", "isha")
    private fun prefs(c: Context) = c.getSharedPreferences("jamaat_reminders", Context.MODE_PRIVATE)
    private fun notifications(c: Context) = c.getSystemService(NotificationManager::class.java)
    private fun alarms(c: Context) = c.getSystemService(AlarmManager::class.java)
    private fun configs(c: Context) = JSONObject(prefs(c).getString("mosques", "{}")!!)
    private fun events(c: Context) = JSONObject(prefs(c).getString("events", "{}")!!)

    fun notificationsAllowed(c: Context): Boolean =
        (Build.VERSION.SDK_INT < 33 || c.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED) &&
        notifications(c).areNotificationsEnabled() &&
        (Build.VERSION.SDK_INT < 26 || notifications(c).getNotificationChannel(CHANNEL)?.importance != NotificationManager.IMPORTANCE_NONE)
    fun soundAllowed(c: Context) = notifications(c).isNotificationPolicyAccessGranted
    fun exactAllowed(c: Context) = Build.VERSION.SDK_INT < 31 || alarms(c).canScheduleExactAlarms()
    fun ready(c: Context) = notificationsAllowed(c) && soundAllowed(c) && exactAllowed(c)

    fun createChannel(c: Context) {
        if (Build.VERSION.SDK_INT >= 26) {
            notifications(c).createNotificationChannel(NotificationChannel(CHANNEL, "Jamaat reminders", NotificationManager.IMPORTANCE_HIGH).apply {
                description = "Reminder five minutes before your selected mosque's Jamaat"
            })
        }
    }

    @Synchronized fun status(c: Context, mosque: String): Map<String, Any> {
        val enabled = configs(c).has(mosque)
        return mapOf("enabled" to enabled, "ready" to (enabled && ready(c)),
            "scheduled" to events(c).length(), "automatic" to (configs(c).optJSONObject(mosque)?.optBoolean("automatic", false) ?: false))
    }

    fun enable(c: Context, mosque: String, name: String, base: String, automatic: Boolean = false): Int {
        check(ready(c)) { "Allow notifications, Do Not Disturb access and Alarms & reminders first." }
        val all = configs(c)
        val previous = all.optJSONObject(mosque)
        all.put(mosque, JSONObject().put("name", name).put("base", base.trimEnd('/')).put("automatic", automatic))
        prefs(c).edit().putString("mosques", all.toString()).commit()
        try {
            val count = refresh(c, mosque, requireNetwork = true)
            scheduleJob(c)
            return count
        } catch (e: Exception) {
            disable(c, mosque)
            if (previous != null) {
                val restored = configs(c).put(mosque, previous)
                prefs(c).edit().putString("mosques", restored.toString()).commit()
            }
            throw e
        }
    }

    @Synchronized fun setAutomatic(c: Context, mosque: String, automatic: Boolean) {
        check(ready(c)) { "Allow notifications, Do Not Disturb access and Alarms & reminders first." }
        val all = configs(c)
        val config = all.optJSONObject(mosque) ?: error("Enable reminders on this phone first.")
        config.put("automatic", automatic)
        prefs(c).edit().putString("mosques", all.toString()).commit()
        // Alarms read the current choice at delivery; timing schedules need no changes.
    }

    @Synchronized fun disable(c: Context, mosque: String) {
        val all = configs(c); all.remove(mosque)
        prefs(c).edit().putString("mosques", all.toString()).commit()
        val pending = events(c)
        for (key in pending.keys().asSequence().toList()) {
            if (pending.getJSONObject(key).optString("mosque") == mosque) {
                cancel(c, key); pending.remove(key)
            }
        }
        prefs(c).edit().putString("events", pending.toString()).commit()
        if (all.length() == 0) c.getSystemService(JobScheduler::class.java).cancel(JOB)
        // Leave an active restore alarm intact so disabling never strands the phone in silent mode.
    }

    @Synchronized fun clear(c: Context) {
        for (key in configs(c).keys().asSequence().toList()) disable(c, key)
        restore(c, manual = true)
    }

    private fun pending(c: Context, action: String, key: String): PendingIntent =
        PendingIntent.getBroadcast(c, 0, Intent(c, JamaatReminderReceiver::class.java).apply {
            this.action = action
            data = Uri.parse("pakistanone://jamaat/$action/${Uri.encode(key)}")
            putExtra("key", key)
        }, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)

    private fun setAlarm(c: Context, at: Long, action: String, key: String) {
        check(exactAllowed(c)) { "Allow Alarms & reminders for accurate reminders and sound restoration." }
        alarms(c).setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pending(c, action, key))
    }
    private fun sameBoot(c: Context) = prefs(c).getInt("restoreBoot", -2) == Settings.Global.getInt(c.contentResolver, Settings.Global.BOOT_COUNT, -1)
    private fun restoreClock(c: Context) = if (sameBoot(c)) SystemClock.elapsedRealtime() else System.currentTimeMillis()
    private fun restoreDeadline(c: Context) = prefs(c).getLong(if (sameBoot(c)) "restoreElapsed" else "restoreAt", 0)
    private fun setRestoreAlarm(c: Context) {
        check(exactAllowed(c)) { "Allow Alarms & reminders for automatic sound restoration." }
        alarms(c).setExactAndAllowWhileIdle(
            if (sameBoot(c)) AlarmManager.ELAPSED_REALTIME_WAKEUP else AlarmManager.RTC_WAKEUP,
            restoreDeadline(c), pending(c, RESTORE, "restore"))
    }
    private fun cancel(c: Context, key: String) {
        alarms(c).cancel(pending(c, REMIND, key))
        notifications(c).cancel(key, 1)
    }

    /** Refresh the rolling ten-day window. Failed network reads retain the last known alarms. */
    fun refresh(c: Context, onlyMosque: String? = null, requireNetwork: Boolean = false): Int {
        val all = configs(c)
        val pending = events(c)
        var successfulReads = 0
        val zone = TimeZone.getTimeZone("Asia/Karachi")
        val formatter = SimpleDateFormat("yyyy-MM-dd", Locale.US).apply { timeZone = zone }
        val now = System.currentTimeMillis()
        for (key in pending.keys().asSequence().toList()) {
            if (pending.getJSONObject(key).optLong("prayerAt") <= now) {
                cancel(c, key); pending.remove(key)
            }
        }
        for (mosque in all.keys().asSequence().toList()) {
            if (onlyMosque != null && mosque != onlyMosque) continue
            val config = all.getJSONObject(mosque)
            val day = Calendar.getInstance(zone)
            for (offset in 0..9) {
                val date = formatter.format(day.time); day.add(Calendar.DAY_OF_MONTH, 1)
                try {
                    val connection = URL("${config.getString("base")}/api/islamic/mosques/${Uri.encode(mosque)}/jamaat-timings/display?date=$date").openConnection() as HttpURLConnection
                    connection.connectTimeout = 5000; connection.readTimeout = 5000
                    val data: JSONObject?
                    try {
                        when (connection.responseCode) {
                            200 -> {
                                val body = JSONObject(connection.inputStream.bufferedReader().use { it.readText() })
                                check(body.optBoolean("success")) { "Unable to retrieve Jamaat timings." }
                                data = body.getJSONObject("data")
                            }
                            404 -> data = null
                            else -> throw IllegalStateException("Unable to retrieve Jamaat timings.")
                        }
                        successfulReads++
                    } finally { connection.disconnect() }
                    for (prayer in prayers) {
                        val key = "$mosque/$date/$prayer"
                        val value = data?.optString(prayer) ?: ""
                        val at = JamaatReminderPlan.prayerAt(date, value) ?: 0L
                        val remindAt = JamaatReminderPlan.reminderAt(at)
                        // Do not repost an already delivered reminder during periodic refresh.
                        if (remindAt > now && ready(c)) {
                            val event = JSONObject().put("mosque", mosque).put("name", config.getString("name"))
                                .put("prayer", prayer).put("time", value).put("prayerAt", at).put("remindAt", remindAt)
                            setAlarm(c, remindAt, REMIND, key)
                            pending.put(key, event)
                        } else if (pending.has(key) && (at == 0L || pending.getJSONObject(key).optLong("prayerAt") != at)) {
                            cancel(c, key); pending.remove(key)
                        }
                    }
                } catch (e: Exception) {
                    android.util.Log.w("JamaatReminders", "Schedule refresh unavailable for $date", e)
                }
            }
        }
        prefs(c).edit().putString("events", pending.toString()).commit()
        if (requireNetwork && successfulReads == 0) throw IllegalStateException("Unable to fetch mosque timings. Check your connection and try again.")
        return pending.keys().asSequence().count { onlyMosque == null || pending.getJSONObject(it).optString("mosque") == onlyMosque }
    }

    fun scheduleJob(c: Context) {
        if (configs(c).length() == 0) return
        c.getSystemService(JobScheduler::class.java).schedule(JobInfo.Builder(JOB, ComponentName(c, JamaatRefreshJob::class.java))
            .setRequiredNetworkType(JobInfo.NETWORK_TYPE_ANY).setPeriodic(15 * 60_000L).setPersisted(true).build())
    }

    @Synchronized fun rearm(c: Context) {
        createChannel(c)
        val now = System.currentTimeMillis()
        val restoreAt = prefs(c).getLong("restoreAt", 0)
        if (restoreAt > 0) {
            if (restoreDeadline(c) <= restoreClock(c)) restore(c)
            else if (exactAllowed(c)) setRestoreAlarm(c)
        }
        if (ready(c)) for (key in events(c).keys().asSequence().toList()) {
            val event = events(c).getJSONObject(key)
            if (event.optLong("remindAt") > now) setAlarm(c, event.getLong("remindAt"), REMIND, key)
        }
        scheduleJob(c)
    }

    private fun builder(c: Context): Notification.Builder =
        (if (Build.VERSION.SDK_INT >= 26) Notification.Builder(c, CHANNEL) else Notification.Builder(c))
            .setSmallIcon(R.drawable.ic_jamaat_notification).setAutoCancel(true)
            .setVisibility(Notification.VISIBILITY_PRIVATE).setCategory(Notification.CATEGORY_REMINDER)

    @Synchronized fun remind(c: Context, key: String) {
        val event = events(c).optJSONObject(key) ?: return
        if (!configs(c).has(event.getString("mosque")) || !notificationsAllowed(c) || event.getLong("prayerAt") <= System.currentTimeMillis()) return
        val automatic = configs(c).getJSONObject(event.getString("mosque")).optBoolean("automatic", false)
        if (automatic) {
            if (JamaatReminderPlan.shouldAutoSilence(automatic, System.currentTimeMillis(),
                    event.getLong("prayerAt"), event.optBoolean("autoTriggered", false))) {
                if (silence(c, key)) {
                    val allEvents = events(c)
                    event.put("autoTriggered", true)
                    allEvents.put(key, event)
                    prefs(c).edit().putString("events", allEvents.toString()).commit()
                }
            }
            return
        }
        val prayer = event.getString("prayer").replaceFirstChar { it.uppercase() }
        val action = Notification.Action.Builder(null, "Turn on silent", pending(c, SILENCE, key)).build()
        val notification = builder(c).setContentTitle("$prayer Jamaat in 5 minutes")
            .setContentText("${event.getString("name")} · Tap Turn on silent for 10 minutes.")
            .addAction(action)
        if (Build.VERSION.SDK_INT >= 26) notification.setTimeoutAfter((event.getLong("prayerAt") - System.currentTimeMillis()).coerceAtLeast(1))
        notifications(c).notify(key, 1, notification.build())
    }

    @Synchronized fun silence(c: Context, key: String): Boolean {
        val event = events(c).optJSONObject(key) ?: return false
        if (!configs(c).has(event.getString("mosque")) || event.getLong("prayerAt") <= System.currentTimeMillis()) return false
        if (!ready(c)) {
            if (notificationsAllowed(c)) notifications(c).notify(key, 1, builder(c)
                .setContentTitle("Silent mode needs permission")
                .setContentText("Open PakistanOne and enable the reminder again to restore permissions.").build())
            return false
        }
        val audio = c.getSystemService(AudioManager::class.java)
        val state = prefs(c)
        val previous = JamaatReminderPlan.originalMode(audio.ringerMode, state.getLong("restoreAt", 0), state.getInt("previousRinger", AudioManager.RINGER_MODE_NORMAL))
        val at = JamaatReminderPlan.restoreAt(System.currentTimeMillis())
        // Persist and arm restoration before changing sound, surviving process death.
        state.edit().putInt("previousRinger", previous).putLong("restoreAt", at)
            .putLong("restoreElapsed", JamaatReminderPlan.restoreAt(SystemClock.elapsedRealtime()))
            .putInt("restoreBoot", Settings.Global.getInt(c.contentResolver, Settings.Global.BOOT_COUNT, -1)).commit()
        try {
            setRestoreAlarm(c)
            audio.ringerMode = AudioManager.RINGER_MODE_SILENT
            check(audio.ringerMode == AudioManager.RINGER_MODE_SILENT) { "This phone did not allow silent mode." }
            notifications(c).cancel(key, 1)
            notifications(c).notify(ACTIVE_NOTIFICATION, builder(c).setContentTitle("Silent mode is on")
                .setContentText("Your previous sound setting will return in 10 minutes.")
                .addAction(Notification.Action.Builder(null, "Restore sound now", pending(c, RESTORE, "manual")).build()).build())
            return true
        } catch (e: Exception) {
            restore(c, manual = true)
            android.util.Log.e("JamaatReminders", "Unable to activate silent mode", e)
            if (notificationsAllowed(c)) notifications(c).notify(key, 1, builder(c)
                .setContentTitle("Unable to turn on silent mode")
                .setContentText("Check sound permissions in PakistanOne or use your phone’s sound controls.").build())
            return false
        }
    }

    @Synchronized fun restore(c: Context, manual: Boolean = false) {
        val state = prefs(c)
        val deadline = state.getLong("restoreAt", 0)
        if (deadline == 0L) return
        if (!JamaatReminderPlan.shouldRestore(restoreClock(c), restoreDeadline(c), manual)) {
            if (exactAllowed(c)) setRestoreAlarm(c)
            return
        }
        val audio = c.getSystemService(AudioManager::class.java)
        try {
            if (audio.ringerMode == AudioManager.RINGER_MODE_SILENT) audio.ringerMode = state.getInt("previousRinger", AudioManager.RINGER_MODE_NORMAL)
            state.edit().remove("restoreAt").remove("restoreElapsed").remove("restoreBoot").remove("previousRinger").commit()
            alarms(c).cancel(pending(c, RESTORE, "restore"))
            notifications(c).cancel(ACTIVE_NOTIFICATION)
        } catch (e: Exception) {
            android.util.Log.e("JamaatReminders", "Sound restoration needs permission", e)
            if (notificationsAllowed(c)) notifications(c).notify(ACTIVE_NOTIFICATION, builder(c)
                .setContentTitle("Please restore your phone's sound")
                .setContentText("Silent-mode permission was removed. Use your phone's sound controls.").build())
        }
    }
}
