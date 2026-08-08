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

  double get x => values.isNotEmpty ? values[0] : 0.0;
  double get y => values.length > 1 ? values[1] : 0.0;
  double get z => values.length > 2 ? values[2] : 0.0;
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

  // Direct property getters for static access anywhere in your app:
  double get x => reading?.x ?? 0.0;
  double get y => reading?.y ?? 0.0;
  double get z => reading?.z ?? 0.0;
  double get w => reading?.w ?? 0.0;
  int get accuracy => reading?.accuracy ?? 0;
  int get timestamp => reading?.timestamp ?? 0;

  String get name => capabilities?.name ?? 'Unknown';
  String get vendor => capabilities?.vendor ?? 'Unknown';
  double get power => capabilities?.power ?? 0.0;
  double get resolution => capabilities?.resolution ?? 0.0;
  double get maximumRange => capabilities?.maximumRange ?? 0.0;
  int get minDelay => capabilities?.minDelay ?? 0;
  int get maxDelay => capabilities?.maxDelay ?? 0;
  int get reportingMode => capabilities?.reportingMode ?? 0;
  bool get isDirectChannelTypeSupported => capabilities?.isDirectChannelTypeSupported ?? false;
  bool get isDynamicSensor => capabilities?.isDynamicSensor ?? false;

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

/// Container holding sensor state data.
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

  factory MotionSensorBundle.empty() {
    return MotionSensorBundle(
      accelerometer: MotionSensorInfo(isAvailable: false),
      accelerometerUncalibrated: MotionSensorInfo(isAvailable: false),
      gyroscope: MotionSensorInfo(isAvailable: false),
      gyroscopeUncalibrated: MotionSensorInfo(isAvailable: false),
      gravity: MotionSensorInfo(isAvailable: false),
      linearAcceleration: MotionSensorInfo(isAvailable: false),
      rotationVector: MotionSensorInfo(isAvailable: false),
      gameRotationVector: MotionSensorInfo(isAvailable: false),
      significantMotion: MotionSensorInfo(isAvailable: false),
    );
  }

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

/// Global static interface for `motionsensor_all_ggez`.
class MotionSensorAllGgez {
  static const MethodChannel _channel = MethodChannel('motionsensor_all_ggez');

  // Internal static cache
  static MotionSensorBundle _currentBundle = MotionSensorBundle.empty();

  // Direct Static Getters: Type `MotionSensorAllGgez.accelerometer.x` anywhere!
  static MotionSensorInfo get accelerometer => _currentBundle.accelerometer;
  static MotionSensorInfo get accelerometerUncalibrated => _currentBundle.accelerometerUncalibrated;
  static MotionSensorInfo get gyroscope => _currentBundle.gyroscope;
  static MotionSensorInfo get gyroscopeUncalibrated => _currentBundle.gyroscopeUncalibrated;
  static MotionSensorInfo get gravity => _currentBundle.gravity;
  static MotionSensorInfo get linearAcceleration => _currentBundle.linearAcceleration;
  static MotionSensorInfo get rotationVector => _currentBundle.rotationVector;
  static MotionSensorInfo get gameRotationVector => _currentBundle.gameRotationVector;
  static MotionSensorInfo get significantMotion => _currentBundle.significantMotion;

  /// Fetch and update the global static state.
  static Future<MotionSensorBundle> getAllSensors() async {
    final Map<dynamic, dynamic>? data = await _channel.invokeMethod('getAllMotionSensors');
    _currentBundle = MotionSensorBundle.fromMap(data ?? {});
    return _currentBundle;
  }

  /// Re-registers listeners, refreshes global static state, and returns updated data.
  static Future<MotionSensorBundle> refreshSensors() async {
    final Map<dynamic, dynamic>? data = await _channel.invokeMethod('refreshSensors');
    _currentBundle = MotionSensorBundle.fromMap(data ?? {});
    return _currentBundle;
  }
}