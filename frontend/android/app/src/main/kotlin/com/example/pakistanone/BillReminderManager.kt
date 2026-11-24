package com.example.pakistanone

import android.Manifest
import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.NotificationCompat
import org.json.JSONArray
import org.json.JSONObject

object BillReminderManager {
    private const val channel = "bill_reminders"
    private const val storage = "bill_reminders"
    const val action = "com.example.pakistanone.BILL_REMINDER"

    fun permitted(context: Context) = Build.VERSION.SDK_INT < 33 ||
        context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED

    private fun alarm(context: Context) = context.getSystemService(AlarmManager::class.java)
    private fun pending(context: Context, id: String) = PendingIntent.getBroadcast(
        context, id.hashCode(), Intent(context, BillReminderReceiver::class.java).apply {
            action = BillReminderManager.action
            putExtra("id", id)
        }, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)

    fun sync(context: Context, items: List<Map<String, Any>>) {
        val prefs = context.getSharedPreferences(storage, Context.MODE_PRIVATE)
        val previous = JSONArray(prefs.getString("items", "[]"))
        for (index in 0 until previous.length()) {
            val old = previous.getJSONObject(index)
            alarm(context).cancel(pending(context, old.getString("id")))
            context.getSystemService(NotificationManager::class.java).cancel(old.getString("id").hashCode())
        }
        val updated = JSONArray()
        for (item in items) {
            val event = JSONObject(item)
            updated.put(event)
            schedule(context, event)
        }
        prefs.edit().putString("items", updated.toString()).apply()
    }

    fun clear(context: Context) = sync(context, emptyList())

    fun restore(context: Context) {
        val events = JSONArray(context.getSharedPreferences(storage, Context.MODE_PRIVATE).getString("items", "[]"))
        for (index in 0 until events.length()) schedule(context, events.getJSONObject(index))
    }

    private fun schedule(context: Context, event: JSONObject) {
        val at = event.optLong("at")
        if (at <= System.currentTimeMillis()) return
        alarm(context).setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pending(context, event.getString("id")))
    }

    fun show(context: Context, id: String) {
        if (!permitted(context)) return
        val events = JSONArray(context.getSharedPreferences(storage, Context.MODE_PRIVATE).getString("items", "[]"))
        val event = (0 until events.length()).map { events.getJSONObject(it) }.firstOrNull { it.optString("id") == id } ?: return
        val manager = context.getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT >= 26) manager.createNotificationChannel(NotificationChannel(channel, "Bill reminders", NotificationManager.IMPORTANCE_DEFAULT))
        val open = PendingIntent.getActivity(context, id.hashCode(), Intent(context, MainActivity::class.java), PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        manager.notify(id.hashCode(), NotificationCompat.Builder(context, channel)
            .setSmallIcon(android.R.drawable.ic_dialog_info)
            .setContentTitle(event.optString("title"))
            .setContentText(event.optString("body"))
            .setContentIntent(open)
            .setAutoCancel(true)
            .build())
    }

    fun notifyBudget(context: Context, id: String, title: String, body: String) {
        if (!permitted(context)) return
        val prefs = context.getSharedPreferences(storage, Context.MODE_PRIVATE)
        if (prefs.getBoolean(id, false)) return
        prefs.edit().putBoolean(id, true).apply()
        val manager = context.getSystemService(NotificationManager::class.java)
        if (Build.VERSION.SDK_INT >= 26) manager.createNotificationChannel(NotificationChannel(channel, "Bill reminders", NotificationManager.IMPORTANCE_DEFAULT))
        manager.notify(id.hashCode(), NotificationCompat.Builder(context, channel)
            .setSmallIcon(android.R.drawable.ic_dialog_info)
            .setContentTitle(title).setContentText(body).setAutoCancel(true).build())
    }
}

class BillReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            BillReminderManager.action -> intent.getStringExtra("id")?.let { BillReminderManager.show(context, it) }
            Intent.ACTION_BOOT_COMPLETED, Intent.ACTION_TIME_CHANGED, Intent.ACTION_TIMEZONE_CHANGED -> BillReminderManager.restore(context)
        }
    }
}

