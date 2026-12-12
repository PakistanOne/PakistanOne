package com.example.pakistanone

import android.Manifest
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import androidx.core.app.NotificationCompat
import com.google.firebase.messaging.FirebaseMessagingService
import com.google.firebase.messaging.RemoteMessage

class AlertsFirebaseService : FirebaseMessagingService() {
    override fun onNewToken(token: String) {
        tokenChanged?.invoke()
    }

    override fun onMessageReceived(message: RemoteMessage) {
        val id = message.data["alertId"]?.takeIf { it.matches(Regex("[a-fA-F0-9]{24}")) } ?: return
        if (Build.VERSION.SDK_INT >= 33 && checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) return
        val manager = getSystemService(NotificationManager::class.java)
        if (!manager.areNotificationsEnabled()) return
        val urgent = message.data["category"] in setOf("accident", "fire", "medical", "safety", "missing-child")
        val channel = if (urgent) "pakistanone_urgent_alerts" else "pakistanone_alerts"
        if (Build.VERSION.SDK_INT >= 26) {
            manager.createNotificationChannel(NotificationChannel(
                channel,
                if (urgent) "PakistanOne Urgent Alerts" else "PakistanOne Alerts",
                if (urgent) NotificationManager.IMPORTANCE_HIGH else NotificationManager.IMPORTANCE_DEFAULT,
            ))
        }
        val intent = Intent(this, MainActivity::class.java).putExtra("alertId", id)
            .setData(Uri.parse("pakistanone://alerts/$id"))
            .addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        val pending = PendingIntent.getActivity(this, 0, intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        val smallIcon = when (message.data["category"]) {
            "accident", "fire", "medical", "safety", "weather", "harassment", "theft" -> android.R.drawable.ic_dialog_alert
            "missing-person", "missing-child", "lost-item", "found-item" -> android.R.drawable.ic_menu_search
            else -> android.R.drawable.ic_dialog_info
        }
        val category = message.data["categoryLabel"]?.takeIf { it.isNotBlank() } ?: "PakistanOne Alerts"
        val headline = message.data["title"]?.takeIf { it.isNotBlank() }
        val body = message.data["body"]?.takeIf { it.isNotBlank() } ?: "Open the app to view the alert."
        val location = message.data["location"]?.takeIf { it.isNotBlank() }
        val notification = NotificationCompat.Builder(this, channel)
            .setSmallIcon(smallIcon)
            .setContentTitle(if (headline == null) category else "$category · $headline")
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(listOfNotNull(body, location).joinToString("\n")))
            .setVisibility(NotificationCompat.VISIBILITY_PRIVATE)
            .setPriority(if (urgent) NotificationCompat.PRIORITY_HIGH else NotificationCompat.PRIORITY_DEFAULT)
            .setContentIntent(pending)
            .setAutoCancel(true)
            .setOnlyAlertOnce(true)
            .build()
        manager.notify(id, 0, notification)
    }

    companion object {
        @Volatile var tokenChanged: (() -> Unit)? = null
    }
}
