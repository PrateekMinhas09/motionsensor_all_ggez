import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'motionsensor_all_ggez_platform_interface.dart';

/// An implementation of [MotionsensorAllGgezPlatform] that uses method channels.
class MethodChannelMotionsensorAllGgez extends MotionsensorAllGgezPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('motionsensor_all_ggez');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>(
      'getPlatformVersion',
    );
    return version;
  }
}
