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
        val blood = message.data["category"] in setOf("blood-donor", "blood-share")
        val deadline = message.data["deadline"]?.let {
            runCatching { java.time.Instant.parse(it).toEpochMilli() }.getOrNull()
        }
        if (blood && (deadline == null || deadline <= System.currentTimeMillis())) return
        val donor = message.data["category"] == "blood-donor"
        val urgent = donor || message.data["category"] in setOf("accident", "fire", "medical", "safety", "missing-child")
        val channel = when {
            donor -> "pakistanone_blood_donors"
            blood -> "pakistanone_blood_share"
            urgent -> "pakistanone_urgent_alerts"
            else -> "pakistanone_alerts"
        }
        if (Build.VERSION.SDK_INT >= 26) {
            manager.createNotificationChannel(NotificationChannel(
                channel,
                when {
                    donor -> "Blood donor requests"
                    blood -> "Blood request sharing"
                    urgent -> "PakistanOne Urgent Alerts"
                    else -> "PakistanOne Alerts"
                },
                if (urgent) NotificationManager.IMPORTANCE_HIGH else NotificationManager.IMPORTANCE_DEFAULT,
            ))
        }
        val route = if (blood) "blood:$id" else id
        val intent = Intent(this, MainActivity::class.java).putExtra("alertId", route)
            .setData(Uri.parse(if (blood) "pakistanone://blood/$id" else "pakistanone://alerts/$id"))
            .addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        val pending = PendingIntent.getActivity(this, 0, intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        val smallIcon = if (blood) R.drawable.ic_blood_notification else R.drawable.ic_community_notification
        val category = message.data["categoryLabel"]?.trim()?.takeIf { it.isNotEmpty() }
            ?: if (blood) "Blood request" else "Community alert"
        val headline = message.data["title"]?.trim()?.takeIf { it.isNotEmpty() }
        val title = if (blood && headline != null) "Blood request • $headline" else headline ?: category
        val body = message.data["body"]?.trim()?.takeIf { it.isNotEmpty() } ?: "Tap to view details."
        val location = message.data["location"]?.trim()?.takeIf { it.isNotEmpty() }
        val expanded = listOfNotNull(body, location).joinToString("\n")
        val accent = when {
            donor -> 0xFFAD2532.toInt()
            blood -> 0xFF9A6500.toInt()
            else -> 0xFF11704B.toInt()
        }
        val notification = NotificationCompat.Builder(this, channel)
            .setSmallIcon(smallIcon)
            .setColor(accent)
            .setContentTitle(title)
            .setContentText(body)
            .setSubText(category.takeUnless { it == title })
            .setStyle(NotificationCompat.BigTextStyle().bigText(expanded))
            .setWhen(message.sentTime.takeIf { it > 0 } ?: System.currentTimeMillis())
            .setShowWhen(true)
            .setVisibility(NotificationCompat.VISIBILITY_PRIVATE)
            .setPriority(if (urgent) NotificationCompat.PRIORITY_HIGH else NotificationCompat.PRIORITY_DEFAULT)
            .setContentIntent(pending)
            .setAutoCancel(true)
            .setOnlyAlertOnce(true)
            .apply {
                if (blood && deadline != null) setTimeoutAfter((deadline - System.currentTimeMillis()).coerceAtLeast(1))
            }
            .build()
        manager.notify(route, 0, notification)
    }

    companion object {
        @Volatile var tokenChanged: (() -> Unit)? = null
    }
}
