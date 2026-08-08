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
        methodChannel = MethodChannel(flutterPluginBinding.binaryMessenger, "motionsensor_all_ggez")
        methodChannel.setMethodCallHandler(this)

        eventChannel = EventChannel(flutterPluginBinding.binaryMessenger, "motionsensor_all_ggez/stream")
        eventChannel.setStreamHandler(this)

        sensorManager = flutterPluginBinding.applicationContext.getSystemService(Context.SENSOR_SERVICE) as SensorManager
    }

    private fun registerSensorListeners() {
        val sm = sensorManager ?: return
        // 100,000 microseconds = 100 ms = 10 Hz update frequency
        val samplingPeriodUs = 100_000 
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

        latestReadings[event.sensor.type] = mapOf(
            "values" to floatValues,
            "accuracy" to event.accuracy,
            "timestamp" to event.timestamp
        )

        // Throttle emission to stream every 100 ms (0.1 seconds)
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