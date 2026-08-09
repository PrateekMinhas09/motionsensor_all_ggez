import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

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

class MotionSensorInfo {
  final bool isAvailable;
  final SensorCapabilities? capabilities;
  final SensorReading? reading;

  MotionSensorInfo({
    required this.isAvailable,
    this.capabilities,
    this.reading,
  });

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

/// Represents North-facing compass orientation heading data (0° to 360°).
class CompassInfo {
  final bool isAvailable;
  /// Heading in degrees: 0° = North, 90° = East, 180° = South, 270° = West
  final double heading;
  final int accuracy;

  CompassInfo({
    required this.isAvailable,
    this.heading = 0.0,
    this.accuracy = 0,
  });

  factory CompassInfo.fromMap(Map<dynamic, dynamic>? map) {
    if (map == null || map['isAvailable'] == false) {
      return CompassInfo(isAvailable: false);
    }
    return CompassInfo(
      isAvailable: true,
      heading: (map['heading'] as num?)?.toDouble() ?? 0.0,
      accuracy: map['accuracy'] ?? 0,
    );
  }
}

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
  final MotionSensorInfo magnetometer;
  final CompassInfo compass;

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
    required this.magnetometer,
    required this.compass,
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
      magnetometer: MotionSensorInfo(isAvailable: false),
      compass: CompassInfo(isAvailable: false),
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
      magnetometer: MotionSensorInfo.fromMap(map['magnetometer']),
      compass: CompassInfo.fromMap(map['compass']),
    );
  }
}

class MotionSensorAllGgez {
  static const MethodChannel _channel = MethodChannel('motionsensor_all_ggez');
  static const EventChannel _eventChannel = EventChannel('motionsensor_all_ggez/stream');

  /// Reactive Notifier updated every 0.1 seconds automatically
  static final ValueNotifier<MotionSensorBundle> notifier = ValueNotifier(MotionSensorBundle.empty());

  static StreamSubscription? _subscription;

  // Direct static access
  static MotionSensorInfo get accelerometer => notifier.value.accelerometer;
  static MotionSensorInfo get gyroscope => notifier.value.gyroscope;
  static MotionSensorInfo get gravity => notifier.value.gravity;
  static MotionSensorInfo get linearAcceleration => notifier.value.linearAcceleration;
  static MotionSensorInfo get rotationVector => notifier.value.rotationVector;
  static MotionSensorInfo get gameRotationVector => notifier.value.gameRotationVector;
  static MotionSensorInfo get accelerometerUncalibrated => notifier.value.accelerometerUncalibrated;
  static MotionSensorInfo get gyroscopeUncalibrated => notifier.value.gyroscopeUncalibrated;
  static MotionSensorInfo get significantMotion => notifier.value.significantMotion;
  static MotionSensorInfo get magnetometer => notifier.value.magnetometer;
  static CompassInfo get compass => notifier.value.compass;

  /// Starts listening to continuous motion sensor updates (every 0.1s).
  static void startLiveUpdates() {
    _subscription?.cancel();
    _subscription = _eventChannel.receiveBroadcastStream().listen((data) {
      if (data is Map) {
        notifier.value = MotionSensorBundle.fromMap(data);
      }
    });
  }

  /// Stops stream updates to conserve battery when screen is closed.
  static void stopLiveUpdates() {
    _subscription?.cancel();
    _subscription = null;
  }

  static Future<MotionSensorBundle> refreshSensors() async {
    final Map<dynamic, dynamic>? data = await _channel.invokeMethod('refreshSensors');
    notifier.value = MotionSensorBundle.fromMap(data ?? {});
    return notifier.value;
  }
}