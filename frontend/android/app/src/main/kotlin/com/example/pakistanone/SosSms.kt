package com.example.pakistanone

import android.Manifest
import android.app.Activity
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.telephony.SmsManager

internal object SosSms {
    private val keyPattern = Regex("[a-f0-9]{24}:[a-f0-9]{24}")
    private val phonePattern = Regex("\\+[1-9]\\d{7,14}")

    private fun store(context: Context) = context.getSharedPreferences("sos_sms_results", Context.MODE_PRIVATE)

    fun hasMessaging(context: Context): Boolean =
        context.packageManager.hasSystemFeature(PackageManager.FEATURE_TELEPHONY)

    fun canSend(context: Context) = hasMessaging(context) &&
        context.checkSelfPermission(Manifest.permission.SEND_SMS) == PackageManager.PERMISSION_GRANTED

    fun status(context: Context, key: String): String {
        if (!key.matches(keyPattern)) return "unavailable"
        val saved = store(context)
        val status = saved.getString(key, "unsent") ?: "unsent"
        val started = saved.getLong("$key:started", 0)
        return if (status == "sending" && System.currentTimeMillis() - started > 60_000) "unknown" else status
    }

    @Suppress("DEPRECATION")
    fun send(context: Context, key: String, phone: String, body: String): String {
        if (!key.matches(keyPattern) || !phone.matches(phonePattern) || body.isBlank() || body.length > 480) {
            return "unavailable"
        }
        val saved = store(context)
        val previous = status(context, key)
        if (previous != "unsent") return previous
        if (!canSend(context)) return "unavailable"
        return try {
            val manager = if (Build.VERSION.SDK_INT >= 31) context.getSystemService(SmsManager::class.java)
                else SmsManager.getDefault()
            if (manager == null) return "unavailable"
            val parts = manager.divideMessage(body)
            if (!saved.edit().putString(key, "sending")
                    .putInt("$key:remaining", parts.size)
                    .putLong("$key:started", System.currentTimeMillis()).commit()) return "unavailable"
            val callbacks = ArrayList(parts.mapIndexed { index, _ ->
                val intent = Intent(context, SosSmsResultReceiver::class.java)
                    .setData(Uri.parse("pakistanone://sos-sms/$key/$index"))
                    .putExtra("key", key)
                PendingIntent.getBroadcast(context, 0, intent, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_ONE_SHOT)
            })
            if (parts.size == 1) manager.sendTextMessage(phone, null, parts[0], callbacks[0], null)
            else manager.sendMultipartTextMessage(phone, null, parts, callbacks, null)
            "sending"
        } catch (_: Exception) {
            saved.edit().putString(key, "failed").remove("$key:remaining").apply()
            "failed"
        }
    }

    fun report(context: Context, key: String, sent: Boolean) {
        if (!key.matches(keyPattern)) return
        val saved = store(context)
        if (saved.getString(key, null) != "sending") return
        val remaining = saved.getInt("$key:remaining", 1) - 1
        val editor = saved.edit()
        when {
            !sent -> editor.putString(key, "failed").remove("$key:remaining")
            remaining <= 0 -> editor.putString(key, "sent").remove("$key:remaining")
            else -> editor.putInt("$key:remaining", remaining)
        }.apply()
    }
}

class SosSmsResultReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val key = intent.getStringExtra("key") ?: return
        SosSms.report(context, key, resultCode == Activity.RESULT_OK)
    }
}
