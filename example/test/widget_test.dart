import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionsensor_all_ggez/motionsensor_all_ggez.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel = MethodChannel('motionsensor_all_ggez');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      if (methodCall.method == 'getAllMotionSensors' || methodCall.method == 'refreshSensors') {
        return {
          'accelerometer': {
            'isAvailable': true,
            'capabilities': {
              'name': 'Mock Accelerometer',
              'vendor': 'GGEZ Tech',
              'power': 0.25,
            },
            'reading': {
              'values': [1.23, 9.81, -0.45],
              'accuracy': 3,
              'timestamp': 99999,
            }
          }
        };
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('Direct static property access works across any class', () async {
    await MotionSensorAllGgez.refreshSensors();

    // Access properties directly on MotionSensorAllGgez
    expect(MotionSensorAllGgez.accelerometer.isAvailable, true);
    expect(MotionSensorAllGgez.accelerometer.vendor, 'GGEZ Tech');
    expect(MotionSensorAllGgez.accelerometer.x, 1.23);
    expect(MotionSensorAllGgez.accelerometer.y, 9.81);
    expect(MotionSensorAllGgez.accelerometer.z, -0.45);
    expect(MotionSensorAllGgez.accelerometer.power, 0.25);
  });
}