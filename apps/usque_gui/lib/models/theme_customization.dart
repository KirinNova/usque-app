import 'dart:convert';

import 'package:flutter/material.dart';

/// The 15 preset seed colors matching SukiSU-Nova's palette (`Colors.kt`).
const List<int> kSukiSuKeyColors = <int>[
  0xFFF44336,
  0xFFE91E63,
  0xFF9C27B0,
  0xFF673AB7,
  0xFF3F51B5,
  0xFF2196F3,
  0xFF00BCD4,
  0xFF009688,
  0xFF4FAF50,
  0xFFFFEB3B,
  0xFFFFC107,
  0xFFFF9800,
  0xFF795548,
  0xFF607D8F,
  0xFFFF9CA8,
];

/// Palette generation style, matching SukiSU-Nova's `PaletteStyle` choices.
enum ThemePaletteStyle {
  tonalSpot,
  vibrant,
  expressive,
  neutral,
  monochrome,
  rainbow,
  fidelity,
  content,
  fruitSalad;

  DynamicSchemeVariant toDynamicSchemeVariant() => switch (this) {
    ThemePaletteStyle.tonalSpot => DynamicSchemeVariant.tonalSpot,
    ThemePaletteStyle.vibrant => DynamicSchemeVariant.vibrant,
    ThemePaletteStyle.expressive => DynamicSchemeVariant.expressive,
    ThemePaletteStyle.neutral => DynamicSchemeVariant.neutral,
    ThemePaletteStyle.monochrome => DynamicSchemeVariant.monochrome,
    ThemePaletteStyle.rainbow => DynamicSchemeVariant.rainbow,
    ThemePaletteStyle.fidelity => DynamicSchemeVariant.fidelity,
    ThemePaletteStyle.content => DynamicSchemeVariant.content,
    ThemePaletteStyle.fruitSalad => DynamicSchemeVariant.fruitSalad,
  };

  static ThemePaletteStyle fromName(String? value) {
    for (final style in values) {
      if (style.name == value) return style;
    }
    return ThemePaletteStyle.tonalSpot;
  }
}

/// Corner radius preset for cards and containers.
enum ThemeCardRadius {
  compact(12),
  classic(18),
  expressive(24);

  const ThemeCardRadius(this.radius);
  final double radius;

  static ThemeCardRadius fromName(String? value) {
    for (final preset in values) {
      if (preset.name == value) return preset;
    }
    return ThemeCardRadius.expressive;
  }
}

/// Persisted appearance and theme customization settings modeled after
/// SukiSU-Nova's theme system.
@immutable
class ThemeCustomization {
  const ThemeCustomization({
    this.amoledDark = false,
    this.seedColorArgb,
    this.paletteStyle = ThemePaletteStyle.tonalSpot,
    this.cardOpacity = 1.0,
    this.cardRadius = ThemeCardRadius.expressive,
    this.ambientBackground = false,
    this.floatingBottomBar = false,
    this.floatingBottomBarBlur = true,
    this.customHomeTitle = '',
    this.pageScale = 1.0,
  });

  final bool amoledDark;

  /// Custom seed color ARGB value, or `null` to keep AetherLink's default
  /// brand palette.
  final int? seedColorArgb;

  final ThemePaletteStyle paletteStyle;

  /// Card surface opacity between 0.40 and 1.00.
  final double cardOpacity;

  final ThemeCardRadius cardRadius;

  /// Soft primary/tertiary gradient wash behind pages.
  final bool ambientBackground;

  /// Enables the SukiSU-Nova floating capsule bottom navigation bar.
  final bool floatingBottomBar;

  /// Applies backdrop blur behind the floating bottom navigation bar.
  final bool floatingBottomBarBlur;

  /// Optional custom title shown in the Home header; empty uses `AetherLink`.
  final String customHomeTitle;

  /// UI text/density scale multiplier between 0.85 and 1.15.
  final double pageScale;

  String get effectiveHomeTitle {
    final trimmed = customHomeTitle.trim();
    return trimmed.isEmpty ? 'AetherLink' : trimmed;
  }

  bool get usesCustomPalette =>
      seedColorArgb != null || amoledDark || cardOpacity < 0.999;

  ThemeCustomization copyWith({
    bool? amoledDark,
    int? seedColorArgb,
    bool clearSeedColor = false,
    ThemePaletteStyle? paletteStyle,
    double? cardOpacity,
    ThemeCardRadius? cardRadius,
    bool? ambientBackground,
    bool? floatingBottomBar,
    bool? floatingBottomBarBlur,
    String? customHomeTitle,
    double? pageScale,
  }) {
    return ThemeCustomization(
      amoledDark: amoledDark ?? this.amoledDark,
      seedColorArgb: clearSeedColor
          ? null
          : (seedColorArgb ?? this.seedColorArgb),
      paletteStyle: paletteStyle ?? this.paletteStyle,
      cardOpacity: (cardOpacity ?? this.cardOpacity).clamp(0.4, 1.0).toDouble(),
      cardRadius: cardRadius ?? this.cardRadius,
      ambientBackground: ambientBackground ?? this.ambientBackground,
      floatingBottomBar: floatingBottomBar ?? this.floatingBottomBar,
      floatingBottomBarBlur:
          floatingBottomBarBlur ?? this.floatingBottomBarBlur,
      customHomeTitle: customHomeTitle ?? this.customHomeTitle,
      pageScale: (pageScale ?? this.pageScale).clamp(0.85, 1.15).toDouble(),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'version': 1,
    'amoled_dark': amoledDark,
    'seed_color_argb': seedColorArgb,
    'palette_style': paletteStyle.name,
    'card_opacity': double.parse(cardOpacity.toStringAsFixed(2)),
    'card_radius': cardRadius.name,
    'ambient_background': ambientBackground,
    'floating_bottom_bar': floatingBottomBar,
    'floating_bottom_bar_blur': floatingBottomBarBlur,
    'custom_home_title': customHomeTitle,
    'page_scale': double.parse(pageScale.toStringAsFixed(2)),
  };

  String toJsonString() => const JsonEncoder.withIndent('  ').convert(toJson());

  static ThemeCustomization fromJson(Map<String, Object?> json) {
    final rawSeed = json['seed_color_argb'];
    int? seed;
    if (rawSeed is int) {
      seed = rawSeed | 0xFF000000;
    } else if (rawSeed is String) {
      seed = parseHexColor(rawSeed);
    }
    final rawOpacity = json['card_opacity'];
    final double opacity = rawOpacity is num
        ? rawOpacity.toDouble().clamp(0.4, 1.0)
        : 1.0;
    final rawScale = json['page_scale'];
    final double scale = rawScale is num
        ? rawScale.toDouble().clamp(0.85, 1.15)
        : 1.0;
    final rawTitle = json['custom_home_title'];
    return ThemeCustomization(
      amoledDark: json['amoled_dark'] == true,
      seedColorArgb: seed,
      paletteStyle: ThemePaletteStyle.fromName(
        json['palette_style'] as String?,
      ),
      cardOpacity: opacity,
      cardRadius: ThemeCardRadius.fromName(json['card_radius'] as String?),
      ambientBackground: json['ambient_background'] == true,
      floatingBottomBar: json['floating_bottom_bar'] == true,
      floatingBottomBarBlur: json['floating_bottom_bar_blur'] != false,
      customHomeTitle: rawTitle is String ? rawTitle.trim() : '',
      pageScale: scale,
    );
  }

  static ThemeCustomization? tryParseJsonString(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<Object?, Object?>) return null;
      return fromJson(decoded.cast<String, Object?>());
    } on Object {
      return null;
    }
  }

  /// Parses `#RRGGBB`, `RRGGBB`, `#AARRGGBB`, or `0xFFRRGGBB` into opaque ARGB.
  static int? parseHexColor(String input) {
    var cleaned = input.trim();
    if (cleaned.startsWith('#')) {
      cleaned = cleaned.substring(1);
    } else if (cleaned.toLowerCase().startsWith('0x')) {
      cleaned = cleaned.substring(2);
    }
    if (cleaned.length == 6) {
      final value = int.tryParse(cleaned, radix: 16);
      return value == null ? null : (0xFF000000 | value);
    }
    if (cleaned.length == 8) {
      final value = int.tryParse(cleaned, radix: 16);
      return value == null ? null : (0xFF000000 | (value & 0x00FFFFFF));
    }
    return null;
  }

  static String formatHexColor(int argb) {
    final rgb = (argb & 0x00FFFFFF)
        .toRadixString(16)
        .toUpperCase()
        .padLeft(6, '0');
    return '#$rgb';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ThemeCustomization &&
        other.amoledDark == amoledDark &&
        other.seedColorArgb == seedColorArgb &&
        other.paletteStyle == paletteStyle &&
        (other.cardOpacity - cardOpacity).abs() < 0.001 &&
        other.cardRadius == cardRadius &&
        other.ambientBackground == ambientBackground &&
        other.floatingBottomBar == floatingBottomBar &&
        other.floatingBottomBarBlur == floatingBottomBarBlur &&
        other.customHomeTitle == customHomeTitle &&
        (other.pageScale - pageScale).abs() < 0.001;
  }

  @override
  int get hashCode => Object.hash(
    amoledDark,
    seedColorArgb,
    paletteStyle,
    (cardOpacity * 100).round(),
    cardRadius,
    ambientBackground,
    floatingBottomBar,
    floatingBottomBarBlur,
    customHomeTitle,
    (pageScale * 100).round(),
  );
}
