package com.example.motionsensor_all_ggez

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorDirectChannel
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Build
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import java.util.concurrent.ConcurrentHashMap

class MotionsensorAllGgezPlugin : FlutterPlugin, MethodCallHandler, EventChannel.StreamHandler, SensorEventListener {
    private lateinit var methodChannel: MethodChannel
    private lateinit var eventChannel: EventChannel
    private var eventSink: EventChannel.EventSink? = null
    private var sensorManager: SensorManager? = null

    private val latestReadings = ConcurrentHashMap<Int, Map<String, Any>>()
    private var lastEmitTime: Long = 0L
    private val emitIntervalMs: Long = 100L // 0.1 seconds (10 Hz)

    // For compass orientation matrix calculation
    private val gravityValues = FloatArray(3)
    private val magneticValues = FloatArray(3)
    private var hasGravity = false
    private var hasMagnetic = false
    private var compassHeadingDegrees = 0.0
    private var compassAccuracy = 0

    private val motionSensorTypes = listOf(
        Sensor.TYPE_ACCELEROMETER,
        Sensor.TYPE_ACCELEROMETER_UNCALIBRATED,
        Sensor.TYPE_GYROSCOPE,
        Sensor.TYPE_GYROSCOPE_UNCALIBRATED,
        Sensor.TYPE_GRAVITY,
        Sensor.TYPE_LINEAR_ACCELERATION,
        Sensor.TYPE_ROTATION_VECTOR,
        Sensor.TYPE_GAME_ROTATION_VECTOR,
        Sensor.TYPE_SIGNIFICANT_MOTION,
        Sensor.TYPE_MAGNETIC_FIELD
    )

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        methodChannel = MethodChannel(flutterPluginBinding.binaryMessenger, "motionsensor_all_ggez")
        methodChannel.setMethodCallHandler(this)

        eventChannel = EventChannel(flutterPluginBinding.binaryMessenger, "motionsensor_all_ggez/stream")
        eventChannel.setStreamHandler(this)

        sensorManager = flutterPluginBinding.applicationContext.getSystemService(Context.SENSOR_SERVICE) as SensorManager
    }

    private fun registerSensorListeners() {
        val sm = sensorManager ?: return
        val samplingPeriodUs = 100_000 // 100 ms (10 Hz)
        for (type in motionSensorTypes) {
            val sensor = sm.getDefaultSensor(type)
            if (sensor != null) {
                sm.registerListener(this, sensor, samplingPeriodUs)
            }
        }
    }

    private fun unregisterSensorListeners() {
        sensorManager?.unregisterListener(this)
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        this.eventSink = events
        registerSensorListeners()
    }

    override fun onCancel(arguments: Any?) {
        this.eventSink = null
        unregisterSensorListeners()
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "getAllMotionSensors" -> result.success(getAllMotionSensorData())
            "refreshSensors" -> {
                unregisterSensorListeners()
                registerSensorListeners()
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
                    "reportingMode" to sensor.reportingMode,
                    "isDirectChannelTypeSupported" to (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && sensor.isDirectChannelTypeSupported(SensorDirectChannel.TYPE_MEMORY_FILE)),
                    "isDynamicSensor" to (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N && sensor.isDynamicSensor)
                )

                response[key] = mapOf(
                    "isAvailable" to true,
                    "capabilities" to caps,
                    "reading" to latestReadings[type]
                )
            } else {
                response[key] = mapOf("isAvailable" to false, "capabilities" to null, "reading" to null)
            }
        }

        // Add calculated Compass heading data
        response["compass"] = mapOf(
            "isAvailable" to (hasGravity && hasMagnetic),
            "heading" to compassHeadingDegrees,
            "accuracy" to compassAccuracy
        )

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
            Sensor.TYPE_MAGNETIC_FIELD -> "magnetometer"
            else -> "unknown_$type"
        }
    }

    override fun onSensorChanged(event: SensorEvent?) {
        if (event == null) return
        val floatValues = event.values.map { it.toDouble() }

        latestReadings[event.sensor.type] = mapOf(
            "values" to floatValues,
            "accuracy" to event.accuracy,
            "timestamp" to event.timestamp
        )

        // Capture data for compass calculation
        if (event.sensor.type == Sensor.TYPE_ACCELEROMETER || event.sensor.type == Sensor.TYPE_GRAVITY) {
            System.arraycopy(event.values, 0, gravityValues, 0, 3)
            hasGravity = true
        } else if (event.sensor.type == Sensor.TYPE_MAGNETIC_FIELD) {
            System.arraycopy(event.values, 0, magneticValues, 0, 3)
            hasMagnetic = true
            compassAccuracy = event.accuracy
        }

        // Calculate Compass orientation relative to North
        if (hasGravity && hasMagnetic) {
            val r = FloatArray(9)
            val i = FloatArray(9)
            if (SensorManager.getRotationMatrix(r, i, gravityValues, magneticValues)) {
                val orientation = FloatArray(3)
                SensorManager.getOrientation(r, orientation)
                val azimuthRad = orientation[0]
                // Convert radians to degrees (0° to 360°)
                val azimuthDeg = Math.toDegrees(azimuthRad.toDouble())
                compassHeadingDegrees = (azimuthDeg + 360.0) % 360.0
            }
        }

        // Throttle stream output to ~0.1s
        val now = System.currentTimeMillis()
        if (now - lastEmitTime >= emitIntervalMs) {
            lastEmitTime = now
            eventSink?.success(getAllMotionSensorData())
        }
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        methodChannel.setMethodCallHandler(null)
        eventChannel.setStreamHandler(null)
        unregisterSensorListeners()
        sensorManager = null
    }
}