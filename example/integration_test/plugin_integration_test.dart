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
              'type': 1,
              'stringType': 'android.sensor.accelerometer',
              'resolution': 0.001,
              'maximumRange': 78.4,
              'power': 0.25,
              'minDelay': 10000,
              'maxDelay': 200000,
              'reportingMode': 0,
              'isDirectChannelTypeSupported': false,
              'isDynamicSensor': false,
            },
            'reading': {
              'values': [0.12, 9.81, 0.05],
              'accuracy': 3,
              'timestamp': 1234567890,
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

  test('getAllSensors parses accelerometer parameters correctly', () async {
    final bundle = await MotionSensorAllGgez.getAllSensors();
    
    expect(bundle.accelerometer.isAvailable, true);
    expect(bundle.accelerometer.capabilities?.vendor, 'GGEZ Tech');
    expect(bundle.accelerometer.reading?.x, 0.12);
    expect(bundle.accelerometer.reading?.y, 9.81);
    expect(bundle.accelerometer.reading?.z, 0.05);
  });

  test('refreshSensors executes and updates bundle', () async {
    final bundle = await MotionSensorAllGgez.refreshSensors();
    
    expect(bundle.accelerometer.isAvailable, true);
    expect(bundle.accelerometer.capabilities?.name, 'Mock Accelerometer');
  });
}