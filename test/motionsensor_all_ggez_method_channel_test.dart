import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motionsensor_all_ggez/motionsensor_all_ggez_method_channel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  MethodChannelMotionsensorAllGgez platform = MethodChannelMotionsensorAllGgez();
  const MethodChannel channel = MethodChannel('motionsensor_all_ggez');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          return '42';
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('getPlatformVersion', () async {
    expect(await platform.getPlatformVersion(), '42');
  });
}
