package com.example.pakistanone

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.MethodChannel

/** Bounded network/GPS fallback when Google fused location produces no fix. */
class ForegroundLocation(private val activity: Activity) {
    private val manager = activity.getSystemService(Context.LOCATION_SERVICE) as LocationManager
    private val handler = Handler(Looper.getMainLooper())
    private var pending: MethodChannel.Result? = null
    private var listener: LocationListener? = null
    private val timeout = Runnable { finish(null) }

    fun current(result: MethodChannel.Result) {
        if (pending != null) { result.error("busy", "A location request is already running.", null); return }
        val fine = activity.checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) == PackageManager.PERMISSION_GRANTED
        val coarse = activity.checkSelfPermission(Manifest.permission.ACCESS_COARSE_LOCATION) == PackageManager.PERMISSION_GRANTED
        if (!fine && !coarse) { result.error("permission", "Allow location access in app settings.", null); return }
        val providers = listOf(LocationManager.NETWORK_PROVIDER) + if (fine) listOf(LocationManager.GPS_PROVIDER) else emptyList()
        val enabled = providers.filter { manager.isProviderEnabled(it) }
        if (enabled.isEmpty()) { result.success(null); return }
        pending = result
        listener = object : LocationListener {
            override fun onLocationChanged(location: Location) {
                if (valid(location)) finish(location)
            }
            override fun onProviderEnabled(provider: String) {}
            override fun onProviderDisabled(provider: String) {}
            @Deprecated("Required for older Android versions")
            override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) {}
        }
        handler.postDelayed(timeout, 8000)
        var started = false
        for (provider in enabled) {
            if (pending == null) break
            try {
                manager.getLastKnownLocation(provider)?.let { if (valid(it)) finish(it) }
                if (pending != null) {
                    manager.requestLocationUpdates(provider, 0L, 0f, listener!!, Looper.getMainLooper())
                    started = true
                }
            } catch (_: SecurityException) { /* Try the other permitted provider. */ }
        }
        if (!started && pending != null) finish(null)
    }
    private fun valid(location: Location): Boolean {
        val age = System.currentTimeMillis() - location.time
        return age >= -60_000 && age <= 10 * 60_000 && location.hasAccuracy() && location.accuracy <= 5000
    }
    private fun finish(location: Location?) {
        val result = pending ?: return
        pending = null
        handler.removeCallbacks(timeout)
        listener?.let { manager.removeUpdates(it) }
        listener = null
        result.success(location?.let { mapOf("latitude" to it.latitude, "longitude" to it.longitude,
            "accuracy" to it.accuracy.toDouble(), "timestamp" to it.time) })
    }
    fun close() { finish(null) }
}
