package com.example.pakistanone

import android.Manifest
import android.app.NotificationManager
import android.content.Intent
import android.location.Geocoder
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.provider.ContactsContract.CommonDataKinds.Phone
import android.speech.RecognizerIntent
import com.google.firebase.FirebaseApp
import com.google.firebase.messaging.FirebaseMessaging
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private lateinit var qiblaCompass: QiblaCompass
    private lateinit var foregroundLocation: ForegroundLocation
    private var permissionResult: MethodChannel.Result? = null
    private var speechResult: MethodChannel.Result? = null
    private var contactResult: MethodChannel.Result? = null
    private var alertsPermission: MethodChannel.Result? = null
    private var billsPermission: MethodChannel.Result? = null
    private var pendingBills: List<Map<String, Any>>? = null
    private var billsPermissionAsked = false
    private var alertsChannel: MethodChannel? = null
    private var waitingFor = ""
    private var waitingRuntimeNotification = false
    private val executor = JamaatReminderManager.executor

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        MethodChannel(engine.dartExecutor.binaryMessenger, "pakistanone/weather_location").setMethodCallHandler { call, result ->
            if (call.method != "locality") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val latitude = call.argument<Double>("latitude")
            val longitude = call.argument<Double>("longitude")
            if (latitude == null || longitude == null ||
                latitude !in -90.0..90.0 || longitude !in -180.0..180.0 || !Geocoder.isPresent()) {
                result.success(null)
                return@setMethodCallHandler
            }
            executor.execute {
                @Suppress("DEPRECATION")
                val address = runCatching {
                    Geocoder(this).getFromLocation(latitude, longitude, 1)?.firstOrNull()
                }.getOrNull()
                runOnUiThread { result.success(address?.locality ?: address?.subAdminArea) }
            }
        }
        MethodChannel(engine.dartExecutor.binaryMessenger, "pakistanone/phone_contacts").setMethodCallHandler { call, result ->
            if (call.method != "pick") {
                result.notImplemented()
            } else if (contactResult != null) {
                result.error("busy", "The contact picker is already open.", null)
            } else {
                contactResult = result
                try {
                    startActivityForResult(Intent(Intent.ACTION_PICK, Phone.CONTENT_URI), 7421)
                } catch (_: android.content.ActivityNotFoundException) {
                    contactResult = null
                    result.error("unavailable", "No phone contact picker is available.", null)
                }
            }
        }
        MethodChannel(engine.dartExecutor.binaryMessenger, "pakistanone/bill_reminders").setMethodCallHandler { call, result ->
            when (call.method) {
                "sync" -> {
                    val items = (call.arguments as? List<*>)?.mapNotNull { value ->
                        (value as? Map<*, *>)?.entries?.associate { it.key.toString() to (it.value as Any) }
                    } ?: emptyList()
                    if (!BillReminderManager.permitted(this) && billsPermission == null && !billsPermissionAsked) {
                        billsPermissionAsked = true
                        billsPermission = result
                        pendingBills = items
                        requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 7420)
                    } else {
                        BillReminderManager.sync(this, items)
                        result.success(BillReminderManager.permitted(this))
                    }
                }
                "budget" -> {
                    val details = call.arguments as? Map<*, *>
                    if (details != null) BillReminderManager.notifyBudget(this, details["id"].toString(), details["title"].toString(), details["body"].toString())
                    result.success(null)
                }
                "clear" -> {
                    pendingBills = null
                    billsPermission?.success(false)
                    billsPermission = null
                    BillReminderManager.clear(this)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
        alertsChannel = MethodChannel(engine.dartExecutor.binaryMessenger, "pakistanone/alerts_firebase")
        AlertsFirebaseService.tokenChanged = { runOnUiThread { alertsChannel?.invokeMethod("tokenChanged", null) } }
        alertsChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "takeAlert" -> {
                    result.success(intent?.getStringExtra("alertId"))
                    intent?.removeExtra("alertId")
                }
                "token" -> {
                    if (FirebaseApp.getApps(this).isEmpty()) result.success(null)
                    else if (Build.VERSION.SDK_INT >= 33 && checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != android.content.pm.PackageManager.PERMISSION_GRANTED) {
                        if (call.arguments == true && alertsPermission == null) {
                            alertsPermission = result
                            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 7411)
                        } else result.success(null)
                    } else sendAlertsToken(result)
                }
                "clear" -> {
                    intent?.removeExtra("alertId")
                    if (FirebaseApp.getApps(this).isEmpty()) result.success(null)
                    else FirebaseMessaging.getInstance().deleteToken().addOnCompleteListener { result.success(null) }
                }
                else -> result.notImplemented()
            }
        }
        MethodChannel(engine.dartExecutor.binaryMessenger, "pakistanone/alerts_speech").setMethodCallHandler { call, result ->
            if (call.method != "recognize") {
                result.notImplemented()
            } else if (speechResult != null) {
                result.error("busy", "Speech recognition is already open.", null)
            } else {
                val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
                    putExtra(RecognizerIntent.EXTRA_LANGUAGE_MODEL, RecognizerIntent.LANGUAGE_MODEL_FREE_FORM)
                    putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 1)
                    (call.arguments as? String)?.takeIf { it == "ur-PK" || it == "en-PK" }?.let {
                        putExtra(RecognizerIntent.EXTRA_LANGUAGE, it)
                    }
                }
                speechResult = result
                try {
                    startActivityForResult(intent, 7410)
                } catch (error: android.content.ActivityNotFoundException) {
                    speechResult = null
                    result.error("speech_unavailable", "No speech recognition app is available.", null)
                } catch (error: SecurityException) {
                    speechResult = null
                    result.error("speech_unavailable", "Speech recognition could not be opened.", null)
                }
            }
        }
        MethodChannel(engine.dartExecutor.binaryMessenger, "pakistanone/alerts_share").setMethodCallHandler { call, result ->
            when (call.method) {
                "shareText" -> {
                    val text = call.arguments as? String
                    if (text.isNullOrBlank()) {
                        result.error("invalid_text", "No announcement to share.", null)
                    } else {
                        val intent = Intent(Intent.ACTION_SEND).apply {
                            type = "text/plain"
                            putExtra(Intent.EXTRA_TEXT, text)
                        }
                        try {
                            startActivity(Intent.createChooser(intent, null))
                            result.success(null)
                        } catch (error: android.content.ActivityNotFoundException) {
                            result.error("share_unavailable", "No sharing app is available.", null)
                        }
                    }
                }
                else -> result.notImplemented()
            }
        }
        qiblaCompass = QiblaCompass(this)
        EventChannel(engine.dartExecutor.binaryMessenger, "pakistanone/qibla_compass").setStreamHandler(qiblaCompass)
        MethodChannel(engine.dartExecutor.binaryMessenger, "pakistanone/qibla").setMethodCallHandler { call, result ->
            if (call.method == "location") {
                val lat = call.argument<Number>("latitude")?.toDouble()
                val lon = call.argument<Number>("longitude")?.toDouble()
                if (lat == null || lon == null || !lat.isFinite() || !lon.isFinite() || lat !in -90.0..90.0 || lon !in -180.0..180.0) result.error("location", "Invalid location.", null)
                else { qiblaCompass.location(lat, lon); result.success(null) }
            } else result.notImplemented()
        }
        foregroundLocation = ForegroundLocation(this)
        MethodChannel(engine.dartExecutor.binaryMessenger, "pakistanone/location").setMethodCallHandler { call, result ->
            if (call.method == "current") foregroundLocation.current(result) else result.notImplemented()
        }
        JamaatReminderManager.createChannel(this)
        executor.execute { JamaatReminderManager.rearm(this) }
        MethodChannel(engine.dartExecutor.binaryMessenger, "pakistanone/jamaat_reminders").setMethodCallHandler { call, result ->
            when (call.method) {
                "permissions" -> {
                    if (permissionResult != null) result.error("busy", "A permission request is already open.", null)
                    else { permissionResult = result; advancePermissions() }
                }
                "status" -> result.success(JamaatReminderManager.status(this, call.argument<String>("mosqueId") ?: ""))
                "enable", "disable", "refresh", "clear", "setAutomatic" -> executor.execute {
                    try {
                        val value: Any? = when (call.method) {
                            "enable" -> JamaatReminderManager.enable(this, call.argument<String>("mosqueId")!!, call.argument<String>("name")!!, call.argument<String>("base")!!, call.argument<Boolean>("automatic") ?: false)
                            "setAutomatic" -> { JamaatReminderManager.setAutomatic(this, call.argument<String>("mosqueId")!!, call.argument<Boolean>("automatic")!!); null }
                            "disable" -> { JamaatReminderManager.disable(this, call.argument<String>("mosqueId")!!); null }
                            "clear" -> { JamaatReminderManager.clear(this); null }
                            else -> JamaatReminderManager.refresh(this)
                        }
                        runOnUiThread { result.success(value) }
                    } catch (e: Exception) { runOnUiThread { result.error("reminder_error", e.message, null) } }
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onDestroy() {
        AlertsFirebaseService.tokenChanged = null
        alertsChannel?.setMethodCallHandler(null)
        alertsPermission?.success(null)
        alertsPermission = null
        speechResult?.success(null)
        speechResult = null
        if (::qiblaCompass.isInitialized) qiblaCompass.close()
        if (::foregroundLocation.isInitialized) foregroundLocation.close()
        super.onDestroy()
    }

    private fun advancePermissions() {
        try {
            if (!JamaatReminderManager.notificationsAllowed(this)) {
                waitingFor = "notifications"
                if (Build.VERSION.SDK_INT >= 33 && checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != android.content.pm.PackageManager.PERMISSION_GRANTED) {
                    waitingRuntimeNotification = true
                    requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), 7403)
                } else {
                    val notificationManager = getSystemService(NotificationManager::class.java)
                    val settings = if (Build.VERSION.SDK_INT >= 26 && notificationManager.getNotificationChannel(JamaatReminderManager.CHANNEL)?.importance == NotificationManager.IMPORTANCE_NONE)
                        Intent(Settings.ACTION_CHANNEL_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_CHANNEL_ID, JamaatReminderManager.CHANNEL)
                    else Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                    startActivityForResult(settings.putExtra(Settings.EXTRA_APP_PACKAGE, packageName), 7404)
                }
            } else if (!JamaatReminderManager.soundAllowed(this)) {
                waitingFor = "sound"
                startActivityForResult(Intent(Settings.ACTION_NOTIFICATION_POLICY_ACCESS_SETTINGS), 7404)
            } else if (!JamaatReminderManager.exactAllowed(this) && Build.VERSION.SDK_INT >= 31) {
                waitingFor = "alarms"
                startActivityForResult(Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, Uri.parse("package:$packageName")), 7404)
            } else {
                waitingFor = ""; permissionResult?.success(true); permissionResult = null
            }
        } catch (e: Exception) { finishPermissionError(e.message ?: "Unable to open permission settings.") }
    }

    private fun finishPermissionError(message: String) {
        waitingFor = ""; permissionResult?.error("permission_required", message, null); permissionResult = null
    }
    private fun returnedFromSettings() {
        if (permissionResult == null || waitingFor.isEmpty()) return
        val allowed = when (waitingFor) {
            "notifications" -> JamaatReminderManager.notificationsAllowed(this)
            "sound" -> JamaatReminderManager.soundAllowed(this)
            else -> JamaatReminderManager.exactAllowed(this)
        }
        if (!allowed) finishPermissionError("Allow $waitingFor access to enable Jamaat silent reminders.")
        else { waitingFor = ""; advancePermissions() }
    }
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == 7421) {
            val result = contactResult
            contactResult = null
            val uri = data?.data
            if (resultCode != RESULT_OK || uri == null) {
                result?.success(null)
                return
            }
            try {
                val contact = contentResolver.query(uri, arrayOf(Phone.DISPLAY_NAME, Phone.NUMBER), null, null, null)
                    ?.use { if (it.moveToFirst()) mapOf("name" to it.getString(0), "phone" to it.getString(1)) else null }
                result?.success(contact)
            } catch (_: RuntimeException) {
                result?.error("unavailable", "The selected contact could not be read.", null)
            }
            return
        }
        if (requestCode == 7404) returnedFromSettings()
        if (requestCode == 7410) {
            val pending = speechResult
            speechResult = null
            val text = if (resultCode == RESULT_OK) {
                data?.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS)?.firstOrNull()
            } else null
            pending?.success(text)
        }
    }
    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 7420) {
            val items = pendingBills
            pendingBills = null
            if (items != null) BillReminderManager.sync(this, items)
            billsPermission?.success(BillReminderManager.permitted(this))
            billsPermission = null
        }
        if (requestCode == 7403) { waitingRuntimeNotification = false; returnedFromSettings() }
        if (requestCode == 7411) {
            val pending = alertsPermission
            alertsPermission = null
            if (pending != null) {
                if (grantResults.firstOrNull() == android.content.pm.PackageManager.PERMISSION_GRANTED) sendAlertsToken(pending)
                else pending.success(null)
            }
        }
    }

    private fun sendAlertsToken(result: MethodChannel.Result) {
        if (!getSystemService(NotificationManager::class.java).areNotificationsEnabled()) {
            result.success(null)
            return
        }
        FirebaseMessaging.getInstance().token.addOnCompleteListener { task ->
            if (task.isSuccessful) result.success(task.result)
            else result.error("firebase_unavailable", "Could not register this device.", null)
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        intent.getStringExtra("alertId")?.let { id ->
            alertsChannel?.invokeMethod("openAlert", id, object : MethodChannel.Result {
                override fun success(result: Any?) {
                    if (result == true) intent.removeExtra("alertId")
                }
                override fun error(code: String, message: String?, details: Any?) = Unit
                override fun notImplemented() = Unit
            })
        }
    }
}
