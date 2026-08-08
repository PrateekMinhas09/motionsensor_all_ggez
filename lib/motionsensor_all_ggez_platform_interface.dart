import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'motionsensor_all_ggez_method_channel.dart';

abstract class MotionsensorAllGgezPlatform extends PlatformInterface {
  /// Constructs a MotionsensorAllGgezPlatform.
  MotionsensorAllGgezPlatform() : super(token: _token);

  static final Object _token = Object();

  static MotionsensorAllGgezPlatform _instance = MethodChannelMotionsensorAllGgez();

  /// The default instance of [MotionsensorAllGgezPlatform] to use.
  ///
  /// Defaults to [MethodChannelMotionsensorAllGgez].
  static MotionsensorAllGgezPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [MotionsensorAllGgezPlatform] when
  /// they register themselves.
  static set instance(MotionsensorAllGgezPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
