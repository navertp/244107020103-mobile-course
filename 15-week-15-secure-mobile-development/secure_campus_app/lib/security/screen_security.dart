import 'package:flutter/services.dart';

abstract interface class ScreenSecurityController {
  Future<bool> setFlagSecure(bool enabled);
}

class PlatformScreenSecurity implements ScreenSecurityController {
  PlatformScreenSecurity([MethodChannel? channel])
    : _channel =
          channel ??
          const MethodChannel('com.example.secure_campus_app/screen_security');

  final MethodChannel _channel;

  @override
  Future<bool> setFlagSecure(bool enabled) async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'setFlagSecure',
        <String, Object>{'enabled': enabled},
      );
      return result ?? false;
    } on MissingPluginException {
      return false;
    }
  }
}
