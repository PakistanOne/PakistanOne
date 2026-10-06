package com.example.pakistanone

import android.app.Activity
import android.content.Context
import android.hardware.GeomagneticField
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.view.Surface
import io.flutter.plugin.common.EventChannel

/** Device orientation uses magnetic sensors, corrected to true north at the user's location. */
class QiblaCompass(private val activity: Activity) : EventChannel.StreamHandler, SensorEventListener {
    private val sensors = activity.getSystemService(Context.SENSOR_SERVICE) as SensorManager
    private var sink: EventChannel.EventSink? = null
    private var declination = 0f
    private var gravity: FloatArray? = null
    private var magnetic: FloatArray? = null
    private var lastEmit = 0L
    private var accuracy = SensorManager.SENSOR_STATUS_UNRELIABLE
    fun location(latitude: Double, longitude: Double) {
        declination = GeomagneticField(latitude.toFloat(), longitude.toFloat(), 0f, System.currentTimeMillis()).declination
    }
    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        close(); sink = events; gravity = null; magnetic = null
        val rotation = sensors.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR)
        if (rotation != null) {
            if (!sensors.registerListener(this, rotation, SensorManager.SENSOR_DELAY_GAME)) unavailable()
        } else {
            val accelerometer = sensors.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)
            val magnetometer = sensors.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD)
            if (accelerometer == null || magnetometer == null) { unavailable(); return }
            val first = sensors.registerListener(this, accelerometer, SensorManager.SENSOR_DELAY_GAME)
            val second = sensors.registerListener(this, magnetometer, SensorManager.SENSOR_DELAY_GAME)
            if (!first || !second) unavailable()
        }
    }
    private fun unavailable() { sink?.error("compass_unavailable", "This phone has no usable compass sensor.", null); close() }
    override fun onCancel(arguments: Any?) = close()
    fun close() { sensors.unregisterListener(this); sink = null }
    override fun onAccuracyChanged(sensor: Sensor?, value: Int) { if (sensor?.type != Sensor.TYPE_ACCELEROMETER) accuracy = value }
    override fun onSensorChanged(event: SensorEvent) {
        val matrix = FloatArray(9)
        when(event.sensor.type) {
            Sensor.TYPE_ROTATION_VECTOR -> {
                accuracy = event.accuracy
                SensorManager.getRotationMatrixFromVector(matrix, event.values)
            }
            Sensor.TYPE_ACCELEROMETER, Sensor.TYPE_MAGNETIC_FIELD -> {
                if (event.sensor.type == Sensor.TYPE_ACCELEROMETER) gravity = event.values.clone() else magnetic = event.values.clone()
                val g = gravity ?: return; val m = magnetic ?: return
                if (!SensorManager.getRotationMatrix(matrix, null, g, m)) return
            }
            else -> return
        }
        val now = android.os.SystemClock.elapsedRealtime()
        if (now - lastEmit < 60) return
        lastEmit = now
        @Suppress("DEPRECATION")
        val rotation = activity.windowManager.defaultDisplay.rotation
        val axes = when(rotation) {
            Surface.ROTATION_90 -> SensorManager.AXIS_Y to SensorManager.AXIS_MINUS_X
            Surface.ROTATION_180 -> SensorManager.AXIS_MINUS_X to SensorManager.AXIS_MINUS_Y
            Surface.ROTATION_270 -> SensorManager.AXIS_MINUS_Y to SensorManager.AXIS_X
            else -> SensorManager.AXIS_X to SensorManager.AXIS_Y
        }
        val adjusted = FloatArray(9)
        if (!SensorManager.remapCoordinateSystem(matrix, axes.first, axes.second, adjusted)) return
        val orientation = SensorManager.getOrientation(adjusted, FloatArray(3))
        val heading = ((Math.toDegrees(orientation[0].toDouble()) + declination) % 360 + 360) % 360
        if (heading.isFinite()) sink?.success(mapOf("heading" to heading, "accuracy" to accuracy))
    }
}
