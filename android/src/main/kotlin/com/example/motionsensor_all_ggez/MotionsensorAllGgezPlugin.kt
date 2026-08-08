package com.example.motionsensor_all_ggez

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorDirectChannel
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Build
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import java.util.concurrent.ConcurrentHashMap

/**
 * MotionsensorAllGgezPlugin
 * Handles queries and continuous background sampling of all Android motion sensors.
 */
class MotionsensorAllGgezPlugin : FlutterPlugin, MethodCallHandler, SensorEventListener {
    private lateinit var channel: MethodChannel
    private var sensorManager: SensorManager? = null
    
    // Thread-safe map to cache the latest readings for each active motion sensor type
    private val latestReadings = ConcurrentHashMap<Int, Map<String, Any>>()

    private val motionSensorTypes = listOf(
        Sensor.TYPE_ACCELEROMETER,
        Sensor.TYPE_ACCELEROMETER_UNCALIBRATED,
        Sensor.TYPE_GYROSCOPE,
        Sensor.TYPE_GYROSCOPE_UNCALIBRATED,
        Sensor.TYPE_GRAVITY,
        Sensor.TYPE_LINEAR_ACCELERATION,
        Sensor.TYPE_ROTATION_VECTOR,
        Sensor.TYPE_GAME_ROTATION_VECTOR,
        Sensor.TYPE_SIGNIFICANT_MOTION
    )

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "motionsensor_all_ggez")
        channel.setMethodCallHandler(this)
        
        sensorManager = flutterPluginBinding.applicationContext.getSystemService(Context.SENSOR_SERVICE) as SensorManager
        registerSensorListeners()
    }

    private fun registerSensorListeners() {
        val sm = sensorManager ?: return
        for (type in motionSensorTypes) {
            val sensor = sm.getDefaultSensor(type)
            if (sensor != null) {
                sm.registerListener(this, sensor, SensorManager.SENSOR_DELAY_NORMAL)
            }
        }
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "getAllMotionSensors" -> {
                result.success(getAllMotionSensorData())
            }
            "refreshSensors" -> {
                // Re-register listeners to fetch fresh snapshot
                sensorManager?.let { sm ->
                    sm.unregisterListener(this)
                    registerSensorListeners()
                }
                result.success(getAllMotionSensorData())
            }
            else -> result.notImplemented()
        }
    }

    private fun getAllMotionSensorData(): Map<String, Any?> {
        val sm = sensorManager ?: return emptyMap()
        val response = mutableMapOf<String, Any?>()

        for (type in motionSensorTypes) {
            val sensor = sm.getDefaultSensor(type)
            val key = getSensorKeyName(type)

            if (sensor != null) {
                val caps = mutableMapOf<String, Any?>(
                    "name" to sensor.name,
                    "vendor" to sensor.vendor,
                    "type" to sensor.type,
                    "stringType" to sensor.stringType,
                    "resolution" to sensor.resolution,
                    "maximumRange" to sensor.maximumRange,
                    "power" to sensor.power,
                    "minDelay" to sensor.minDelay,
                    "maxDelay" to sensor.maxDelay,
                    "reportingMode" to sensor.reportingMode
                )

                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    caps["isDirectChannelTypeSupported"] = sensor.isDirectChannelTypeSupported(SensorDirectChannel.TYPE_MEMORY_FILE)
                } else {
                    caps["isDirectChannelTypeSupported"] = false
                }

                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                    caps["isDynamicSensor"] = sensor.isDynamicSensor
                } else {
                    caps["isDynamicSensor"] = false
                }

                val sensorData = mutableMapOf<String, Any?>(
                    "isAvailable" to true,
                    "capabilities" to caps,
                    "reading" to latestReadings[type]
                )
                response[key] = sensorData
            } else {
                response[key] = mapOf(
                    "isAvailable" to false,
                    "capabilities" to null,
                    "reading" to null
                )
            }
        }
        return response
    }

    private fun getSensorKeyName(type: Int): String {
        return when (type) {
            Sensor.TYPE_ACCELEROMETER -> "accelerometer"
            Sensor.TYPE_ACCELEROMETER_UNCALIBRATED -> "accelerometerUncalibrated"
            Sensor.TYPE_GYROSCOPE -> "gyroscope"
            Sensor.TYPE_GYROSCOPE_UNCALIBRATED -> "gyroscopeUncalibrated"
            Sensor.TYPE_GRAVITY -> "gravity"
            Sensor.TYPE_LINEAR_ACCELERATION -> "linearAcceleration"
            Sensor.TYPE_ROTATION_VECTOR -> "rotationVector"
            Sensor.TYPE_GAME_ROTATION_VECTOR -> "gameRotationVector"
            Sensor.TYPE_SIGNIFICANT_MOTION -> "significantMotion"
            else -> "unknown_$type"
        }
    }

    override fun onSensorChanged(event: SensorEvent?) {
        if (event == null) return
        val floatValues = event.values.map { it.toDouble() }
        
        val readingMap = mapOf(
            "values" to floatValues,
            "accuracy" to event.accuracy,
            "timestamp" to event.timestamp
        )
        latestReadings[event.sensor.type] = readingMap
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        sensorManager?.unregisterListener(this)
        sensorManager = null
    }
}