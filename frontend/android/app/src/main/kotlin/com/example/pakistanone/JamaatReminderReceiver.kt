package com.example.pakistanone

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import java.util.concurrent.Executors

class JamaatReminderReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        try { when (intent.action) {
            JamaatReminderManager.REMIND -> JamaatReminderManager.remind(context, intent.getStringExtra("key") ?: return)
            JamaatReminderManager.SILENCE -> JamaatReminderManager.silence(context, intent.getStringExtra("key") ?: return)
            JamaatReminderManager.RESTORE -> JamaatReminderManager.restore(context, intent.getStringExtra("key") == "manual")
            else -> {
                val pending = goAsync()
                executor.execute {
                    try { JamaatReminderManager.rearm(context) }
                    finally { pending.finish() }
                }
            }
        } } catch (e: Exception) { android.util.Log.e("JamaatReminders", "Reminder action failed", e) }
    }
    companion object { private val executor = Executors.newSingleThreadExecutor() }
}
