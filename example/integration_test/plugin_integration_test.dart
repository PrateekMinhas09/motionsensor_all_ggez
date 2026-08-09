import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionsensor_all_ggez/motionsensor_all_ggez.dart'; // Adjust path according to your package structure

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel methodChannel = MethodChannel('motionsensor_all_ggez');
  const EventChannel eventChannel = EventChannel('motionsensor_all_ggez/stream');

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(methodChannel, null);
    MotionSensorAllGgez.stopLiveUpdates();
    MotionSensorAllGgez.notifier.value = MotionSensorBundle.empty();
  });

  group('Model Unit Tests', () {
    test('SensorCapabilities.fromMap creates correct object', () {
      final map = {
        'name': 'Accelerometer',
        'vendor': 'Bosch',
        'type': 1,
        'stringType': 'android.sensor.accelerometer',
        'resolution': 0.01,
        'maximumRange': 19.6,
        'power': 0.2,
        'minDelay': 10000,
        'maxDelay': 200000,
        'reportingMode': 0,
        'isDirectChannelTypeSupported': true,
        'isDynamicSensor': false,
      };

      final caps = SensorCapabilities.fromMap(map);

      expect(caps.name, 'Accelerometer');
      expect(caps.vendor, 'Bosch');
      expect(caps.type, 1);
      expect(caps.resolution, 0.01);
      expect(caps.maximumRange, 19.6);
      expect(caps.power, 0.2);
      expect(caps.isDirectChannelTypeSupported, isTrue);
      expect(caps.isDynamicSensor, isFalse);
    });

    test('SensorReading extracts x, y, z, w correctly', () {
      final map = {
        'values': [1.2, 3.4, 5.6, 7.8],
        'accuracy': 3,
        'timestamp': 1000000,
      };

      final reading = SensorReading.fromMap(map);

      expect(reading.x, 1.2);
      expect(reading.y, 3.4);
      expect(reading.z, 5.6);
      expect(reading.w, 7.8);
      expect(reading.accuracy, 3);
      expect(reading.timestamp, 1000000);
    });

    test('CompassInfo parses heading and availability correctly', () {
      final map = {
        'isAvailable': true,
        'heading': 180.5,
        'accuracy': 2,
      };

      final compass = CompassInfo.fromMap(map);

      expect(compass.isAvailable, isTrue);
      expect(compass.heading, 180.5);
      expect(compass.accuracy, 2);
    });

    test('CompassInfo returns fallback defaults when map is null or unavailable', () {
      final compassNull = CompassInfo.fromMap(null);
      expect(compassNull.isAvailable, isFalse);
      expect(compassNull.heading, 0.0);

      final compassDisabled = CompassInfo.fromMap({'isAvailable': false});
      expect(compassDisabled.isAvailable, isFalse);
      expect(compassDisabled.heading, 0.0);
    });

    test('MotionSensorBundle.empty() returns default structure', () {
      final emptyBundle = MotionSensorBundle.empty();

      expect(emptyBundle.accelerometer.isAvailable, isFalse);
      expect(emptyBundle.magnetometer.isAvailable, isFalse);
      expect(emptyBundle.compass.isAvailable, isFalse);
      expect(emptyBundle.compass.heading, 0.0);
    });
  });

  group('MotionSensorAllGgez Controller Tests', () {
    test('Static getters reflect current ValueNotifier bundle', () {
      final mockBundleMap = {
        'magnetometer': {
          'isAvailable': true,
          'reading': {
            'values': [12.5, -4.0, 45.2],
            'accuracy': 3,
            'timestamp': 123456
          }
        },
        'compass': {
          'isAvailable': true,
          'heading': 90.0,
          'accuracy': 3
        }
      };

      MotionSensorAllGgez.notifier.value = MotionSensorBundle.fromMap(mockBundleMap);

      expect(MotionSensorAllGgez.magnetometer.isAvailable, isTrue);
      expect(MotionSensorAllGgez.magnetometer.x, 12.5);
      expect(MotionSensorAllGgez.magnetometer.y, -4.0);
      expect(MotionSensorAllGgez.magnetometer.z, 45.2);
      expect(MotionSensorAllGgez.compass.isAvailable, isTrue);
      expect(MotionSensorAllGgez.compass.heading, 90.0);
    });

    test('refreshSensors invokes method channel and updates notifier', () async {
      final mockData = {
        'compass': {
          'isAvailable': true,
          'heading': 270.0,
          'accuracy': 3
        },
        'magnetometer': {
          'isAvailable': true,
          'reading': {
            'values': [0.1, 0.2, 0.3],
            'accuracy': 3,
            'timestamp': 55555
          }
        }
      };

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(methodChannel, (MethodCall call) async {
        if (call.method == 'refreshSensors') {
          return mockData;
        }
        return null;
      });

      final result = await MotionSensorAllGgez.refreshSensors();

      expect(result.compass.heading, 270.0);
      expect(MotionSensorAllGgez.compass.heading, 270.0);
      expect(MotionSensorAllGgez.magnetometer.x, 0.1);
    });
  });
}