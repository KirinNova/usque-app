import 'package:flutter/services.dart';

/// Opens the platform's native image picker and returns a persisted local file
/// path for the custom theme background, or `null` if cancelled or unavailable.
class ThemeBackgroundPicker {
  const ThemeBackgroundPicker._();

  static const MethodChannel _channel = MethodChannel(
    'io.github.kirinnova.aetherlink/engine',
  );

  static Future<String?> pickImagePath() async {
    try {
      final path = await _channel.invokeMethod<String>(
        'pickThemeBackgroundImage',
      );
      final trimmed = path?.trim();
      return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}
