import 'package:flutter/services.dart';

/// Represents physical capability metadata of an Android motion sensor.
class SensorCapabilities {
  final String name;
  final String vendor;
  final int type;
  final String stringType;
  final double resolution;
  final double maximumRange;
  final double power;
  final int minDelay;
  final int maxDelay;
  final int reportingMode;
  final bool isDirectChannelTypeSupported;
  final bool isDynamicSensor;

  SensorCapabilities({
    required this.name,
    required this.vendor,
    required this.type,
    required this.stringType,
    required this.resolution,
    required this.maximumRange,
    required this.power,
    required this.minDelay,
    required this.maxDelay,
    required this.reportingMode,
    required this.isDirectChannelTypeSupported,
    required this.isDynamicSensor,
  });

  factory SensorCapabilities.fromMap(Map<dynamic, dynamic> map) {
    return SensorCapabilities(
      name: map['name'] ?? '',
      vendor: map['vendor'] ?? '',
      type: map['type'] ?? 0,
      stringType: map['stringType'] ?? '',
      resolution: (map['resolution'] as num?)?.toDouble() ?? 0.0,
      maximumRange: (map['maximumRange'] as num?)?.toDouble() ?? 0.0,
      power: (map['power'] as num?)?.toDouble() ?? 0.0,
      minDelay: map['minDelay'] ?? 0,
      maxDelay: map['maxDelay'] ?? 0,
      reportingMode: map['reportingMode'] ?? 0,
      isDirectChannelTypeSupported: map['isDirectChannelTypeSupported'] ?? false,
      isDynamicSensor: map['isDynamicSensor'] ?? false,
    );
  }
}

/// Represents real-time data output emitted by a motion sensor event.
class SensorReading {
  final List<double> values;
  final int accuracy;
  final int timestamp;

  SensorReading({
    required this.values,
    required this.accuracy,
    required this.timestamp,
  });

  /// Quick accessor for X-axis value (0.0 if empty).
  double get x => values.isNotEmpty ? values[0] : 0.0;

  /// Quick accessor for Y-axis value (0.0 if empty).
  double get y => values.length > 1 ? values[1] : 0.0;

  /// Quick accessor for Z-axis value (0.0 if empty).
  double get z => values.length > 2 ? values[2] : 0.0;

  /// Quick accessor for W scalar value (for quaternions/rotation vectors).
  double get w => values.length > 3 ? values[3] : 0.0;

  factory SensorReading.fromMap(Map<dynamic, dynamic> map) {
    final rawValues = map['values'] as List<dynamic>? ?? [];
    return SensorReading(
      values: rawValues.map((e) => (e as num).toDouble()).toList(),
      accuracy: map['accuracy'] ?? 0,
      timestamp: map['timestamp'] ?? 0,
    );
  }
}

/// Node encapsulating availability, metadata, and readings for a specific motion sensor.
class MotionSensorInfo {
  final bool isAvailable;
  final SensorCapabilities? capabilities;
  final SensorReading? reading;

  MotionSensorInfo({
    required this.isAvailable,
    this.capabilities,
    this.reading,
  });

  factory MotionSensorInfo.fromMap(Map<dynamic, dynamic>? map) {
    if (map == null || map['isAvailable'] == false) {
      return MotionSensorInfo(isAvailable: false);
    }
    return MotionSensorInfo(
      isAvailable: true,
      capabilities: map['capabilities'] != null
          ? SensorCapabilities.fromMap(map['capabilities'])
          : null,
      reading: map['reading'] != null
          ? SensorReading.fromMap(map['reading'])
          : null,
    );
  }
}

/// Bundle class providing direct access to all Android Motion Sensors.
class MotionSensorBundle {
  final MotionSensorInfo accelerometer;
  final MotionSensorInfo accelerometerUncalibrated;
  final MotionSensorInfo gyroscope;
  final MotionSensorInfo gyroscopeUncalibrated;
  final MotionSensorInfo gravity;
  final MotionSensorInfo linearAcceleration;
  final MotionSensorInfo rotationVector;
  final MotionSensorInfo gameRotationVector;
  final MotionSensorInfo significantMotion;

  MotionSensorBundle({
    required this.accelerometer,
    required this.accelerometerUncalibrated,
    required this.gyroscope,
    required this.gyroscopeUncalibrated,
    required this.gravity,
    required this.linearAcceleration,
    required this.rotationVector,
    required this.gameRotationVector,
    required this.significantMotion,
  });

  factory MotionSensorBundle.fromMap(Map<dynamic, dynamic> map) {
    return MotionSensorBundle(
      accelerometer: MotionSensorInfo.fromMap(map['accelerometer']),
      accelerometerUncalibrated: MotionSensorInfo.fromMap(map['accelerometerUncalibrated']),
      gyroscope: MotionSensorInfo.fromMap(map['gyroscope']),
      gyroscopeUncalibrated: MotionSensorInfo.fromMap(map['gyroscopeUncalibrated']),
      gravity: MotionSensorInfo.fromMap(map['gravity']),
      linearAcceleration: MotionSensorInfo.fromMap(map['linearAcceleration']),
      rotationVector: MotionSensorInfo.fromMap(map['rotationVector']),
      gameRotationVector: MotionSensorInfo.fromMap(map['gameRotationVector']),
      significantMotion: MotionSensorInfo.fromMap(map['significantMotion']),
    );
  }
}

/// Main entry point for `motionsensor_all_ggez`.
class MotionSensorAllGgez {
  static const MethodChannel _channel = MethodChannel('motionsensor_all_ggez');

  /// Fetches capabilities and current readings for all motion sensors at once.
  static Future<MotionSensorBundle> getAllSensors() async {
    final Map<dynamic, dynamic>? data = await _channel.invokeMethod('getAllMotionSensors');
    return MotionSensorBundle.fromMap(data ?? {});
  }

  /// Triggers a listener refresh and fetches updated capability and reading data.
  static Future<MotionSensorBundle> refreshSensors() async {
    final Map<dynamic, dynamic>? data = await _channel.invokeMethod('refreshSensors');
    return MotionSensorBundle.fromMap(data ?? {});
  }
}