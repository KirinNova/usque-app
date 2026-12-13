import 'package:flutter/services.dart';

typedef ThemeImagePickResult = ({bool available, String? path});

/// Opens the platform's native image picker and returns a persisted local file
/// path for a custom theme image, distinguishing user cancellation from an
/// unavailable native picker.
class ThemeBackgroundPicker {
  const ThemeBackgroundPicker._();

  static const MethodChannel _channel = MethodChannel(
    'io.github.kirinnova.aetherlink/engine',
  );

  static Future<ThemeImagePickResult> pickImagePath() async {
    try {
      final path = await _channel.invokeMethod<String>(
        'pickThemeBackgroundImage',
      );
      final trimmed = path?.trim();
      return (
        available: true,
        path: (trimmed == null || trimmed.isEmpty) ? null : trimmed,
      );
    } on MissingPluginException {
      return (available: false, path: null);
    } on PlatformException {
      return (available: false, path: null);
    }
  }
}
