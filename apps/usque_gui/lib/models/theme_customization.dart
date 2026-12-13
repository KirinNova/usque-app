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
    this.borderlessCards = false,
    this.ambientBackground = false,
    this.backgroundImagePath = '',
    this.backgroundCropX = 0.0,
    this.backgroundCropY = 0.0,
    this.backgroundCropScale = 1.0,
    this.backgroundQuarterTurns = 0,
    this.backgroundBlur = 0.0,
    this.backgroundDim = 0.25,
    this.homeCardImagePath = '',
    this.homeCardCropX = 0.0,
    this.homeCardCropY = 0.0,
    this.homeCardCropScale = 1.0,
    this.homeCardQuarterTurns = 0,
    this.customIconImagePath = '',
    this.customIconCropX = 0.0,
    this.customIconCropY = 0.0,
    this.customIconCropScale = 1.0,
    this.customIconQuarterTurns = 0,
    this.floatingBottomBar = false,
    this.floatingBottomBarBlur = true,
    this.navigationBadge = true,
    this.showHomeHeroDecoration = true,
    this.customHomeTitle = '',
    this.pageScale = 1.0,
  });

  final bool amoledDark;

  /// Custom seed color ARGB value, or `null` to keep AetherLink's default
  /// brand palette.
  final int? seedColorArgb;

  final ThemePaletteStyle paletteStyle;

  /// Card surface opacity between 0.15 and 1.00.
  final double cardOpacity;

  final ThemeCardRadius cardRadius;

  /// Removes hairline borders on cards for SukiSU-Nova's tonal surface look.
  final bool borderlessCards;

  /// Soft primary/tertiary gradient wash behind pages.
  final bool ambientBackground;

  /// Local file path to a user-selected custom background image, or empty.
  final String backgroundImagePath;

  /// Horizontal crop alignment (-1.0 to 1.0) for the global background image.
  final double backgroundCropX;

  /// Vertical crop alignment (-1.0 to 1.0) for the global background image.
  final double backgroundCropY;

  /// Zoom scale (1.0 to 3.0) for the global background image.
  final double backgroundCropScale;

  /// Clockwise 90-degree rotations (0..3) for the global background image.
  final int backgroundQuarterTurns;

  /// Blur strength for the custom background image (0.0 to 1.0).
  final double backgroundBlur;

  /// Dim/brighten scrim for the custom background image (-0.80 to +0.80).
  final double backgroundDim;

  /// Local file path to a custom Home hero card background image, or empty.
  final String homeCardImagePath;

  /// Horizontal crop alignment (-1.0 to 1.0) for the Home card background.
  final double homeCardCropX;

  /// Vertical crop alignment (-1.0 to 1.0) for the Home card background.
  final double homeCardCropY;

  /// Zoom scale (1.0 to 3.0) for the Home card background.
  final double homeCardCropScale;

  /// Clockwise 90-degree rotations (0..3) for the Home card background.
  final int homeCardQuarterTurns;

  /// Local file path to a custom app/brand icon image, or empty.
  final String customIconImagePath;

  /// Horizontal crop alignment (-1.0 to 1.0) for the custom icon image.
  final double customIconCropX;

  /// Vertical crop alignment (-1.0 to 1.0) for the custom icon image.
  final double customIconCropY;

  /// Zoom scale (1.0 to 3.0) for the custom icon image.
  final double customIconCropScale;

  /// Clockwise 90-degree rotations (0..3) for the custom icon image.
  final int customIconQuarterTurns;

  /// Enables the SukiSU-Nova floating capsule bottom navigation bar.
  final bool floatingBottomBar;

  /// Applies backdrop blur behind the floating bottom navigation bar.
  final bool floatingBottomBarBlur;

  /// Shows compact status badges on the floating navigation bar.
  final bool navigationBadge;

  /// Shows concentric decorative rings on Expressive hero cards.
  final bool showHomeHeroDecoration;

  /// Optional custom title shown in the Home header; empty uses `AetherLink`.
  final String customHomeTitle;

  /// UI text/density scale multiplier between 0.85 and 1.15.
  final double pageScale;

  String get effectiveHomeTitle {
    final trimmed = customHomeTitle.trim();
    return trimmed.isEmpty ? 'AetherLink' : trimmed;
  }

  bool get hasBackgroundImage => backgroundImagePath.trim().isNotEmpty;

  bool get hasHomeCardImage => homeCardImagePath.trim().isNotEmpty;

  bool get hasCustomIcon => customIconImagePath.trim().isNotEmpty;

  bool get usesCustomPalette =>
      seedColorArgb != null ||
      amoledDark ||
      cardOpacity < 0.999 ||
      hasBackgroundImage ||
      hasHomeCardImage ||
      hasCustomIcon ||
      borderlessCards;

  ThemeCustomization copyWith({
    bool? amoledDark,
    int? seedColorArgb,
    bool clearSeedColor = false,
    ThemePaletteStyle? paletteStyle,
    double? cardOpacity,
    ThemeCardRadius? cardRadius,
    bool? borderlessCards,
    bool? ambientBackground,
    String? backgroundImagePath,
    bool clearBackgroundImage = false,
    double? backgroundCropX,
    double? backgroundCropY,
    double? backgroundCropScale,
    int? backgroundQuarterTurns,
    double? backgroundBlur,
    double? backgroundDim,
    String? homeCardImagePath,
    bool clearHomeCardImage = false,
    double? homeCardCropX,
    double? homeCardCropY,
    double? homeCardCropScale,
    int? homeCardQuarterTurns,
    String? customIconImagePath,
    bool clearCustomIconImage = false,
    double? customIconCropX,
    double? customIconCropY,
    double? customIconCropScale,
    int? customIconQuarterTurns,
    bool? floatingBottomBar,
    bool? floatingBottomBarBlur,
    bool? navigationBadge,
    bool? showHomeHeroDecoration,
    String? customHomeTitle,
    double? pageScale,
  }) {
    return ThemeCustomization(
      amoledDark: amoledDark ?? this.amoledDark,
      seedColorArgb: clearSeedColor
          ? null
          : (seedColorArgb ?? this.seedColorArgb),
      paletteStyle: paletteStyle ?? this.paletteStyle,
      cardOpacity: (cardOpacity ?? this.cardOpacity)
          .clamp(0.15, 1.0)
          .toDouble(),
      cardRadius: cardRadius ?? this.cardRadius,
      borderlessCards: borderlessCards ?? this.borderlessCards,
      ambientBackground: ambientBackground ?? this.ambientBackground,
      backgroundImagePath: clearBackgroundImage
          ? ''
          : (backgroundImagePath ?? this.backgroundImagePath),
      backgroundCropX: clearBackgroundImage
          ? 0.0
          : (backgroundCropX ?? this.backgroundCropX)
                .clamp(-1.0, 1.0)
                .toDouble(),
      backgroundCropY: clearBackgroundImage
          ? 0.0
          : (backgroundCropY ?? this.backgroundCropY)
                .clamp(-1.0, 1.0)
                .toDouble(),
      backgroundCropScale: clearBackgroundImage
          ? 1.0
          : (backgroundCropScale ?? this.backgroundCropScale)
                .clamp(1.0, 3.0)
                .toDouble(),
      backgroundQuarterTurns: clearBackgroundImage
          ? 0
          : (((backgroundQuarterTurns ?? this.backgroundQuarterTurns) % 4) +
                    4) %
                4,
      backgroundBlur: (backgroundBlur ?? this.backgroundBlur)
          .clamp(0.0, 1.0)
          .toDouble(),
      backgroundDim: (backgroundDim ?? this.backgroundDim)
          .clamp(-0.8, 0.8)
          .toDouble(),
      homeCardImagePath: clearHomeCardImage
          ? ''
          : (homeCardImagePath ?? this.homeCardImagePath),
      homeCardCropX: clearHomeCardImage
          ? 0.0
          : (homeCardCropX ?? this.homeCardCropX).clamp(-1.0, 1.0).toDouble(),
      homeCardCropY: clearHomeCardImage
          ? 0.0
          : (homeCardCropY ?? this.homeCardCropY).clamp(-1.0, 1.0).toDouble(),
      homeCardCropScale: clearHomeCardImage
          ? 1.0
          : (homeCardCropScale ?? this.homeCardCropScale)
                .clamp(1.0, 3.0)
                .toDouble(),
      homeCardQuarterTurns: clearHomeCardImage
          ? 0
          : (((homeCardQuarterTurns ?? this.homeCardQuarterTurns) % 4) + 4) % 4,
      customIconImagePath: clearCustomIconImage
          ? ''
          : (customIconImagePath ?? this.customIconImagePath),
      customIconCropX: clearCustomIconImage
          ? 0.0
          : (customIconCropX ?? this.customIconCropX)
                .clamp(-1.0, 1.0)
                .toDouble(),
      customIconCropY: clearCustomIconImage
          ? 0.0
          : (customIconCropY ?? this.customIconCropY)
                .clamp(-1.0, 1.0)
                .toDouble(),
      customIconCropScale: clearCustomIconImage
          ? 1.0
          : (customIconCropScale ?? this.customIconCropScale)
                .clamp(1.0, 3.0)
                .toDouble(),
      customIconQuarterTurns: clearCustomIconImage
          ? 0
          : (((customIconQuarterTurns ?? this.customIconQuarterTurns) % 4) +
                    4) %
                4,
      floatingBottomBar: floatingBottomBar ?? this.floatingBottomBar,
      floatingBottomBarBlur:
          floatingBottomBarBlur ?? this.floatingBottomBarBlur,
      navigationBadge: navigationBadge ?? this.navigationBadge,
      showHomeHeroDecoration:
          showHomeHeroDecoration ?? this.showHomeHeroDecoration,
      customHomeTitle: customHomeTitle ?? this.customHomeTitle,
      pageScale: (pageScale ?? this.pageScale).clamp(0.85, 1.15).toDouble(),
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'version': 3,
    'amoled_dark': amoledDark,
    'seed_color_argb': seedColorArgb,
    'palette_style': paletteStyle.name,
    'card_opacity': double.parse(cardOpacity.toStringAsFixed(2)),
    'card_radius': cardRadius.name,
    'borderless_cards': borderlessCards,
    'ambient_background': ambientBackground,
    'background_image_path': backgroundImagePath,
    'background_crop_x': double.parse(backgroundCropX.toStringAsFixed(3)),
    'background_crop_y': double.parse(backgroundCropY.toStringAsFixed(3)),
    'background_crop_scale': double.parse(
      backgroundCropScale.toStringAsFixed(2),
    ),
    'background_quarter_turns': backgroundQuarterTurns,
    'background_blur': double.parse(backgroundBlur.toStringAsFixed(2)),
    'background_dim': double.parse(backgroundDim.toStringAsFixed(2)),
    'home_card_image_path': homeCardImagePath,
    'home_card_crop_x': double.parse(homeCardCropX.toStringAsFixed(3)),
    'home_card_crop_y': double.parse(homeCardCropY.toStringAsFixed(3)),
    'home_card_crop_scale': double.parse(homeCardCropScale.toStringAsFixed(2)),
    'home_card_quarter_turns': homeCardQuarterTurns,
    'custom_icon_image_path': customIconImagePath,
    'custom_icon_crop_x': double.parse(customIconCropX.toStringAsFixed(3)),
    'custom_icon_crop_y': double.parse(customIconCropY.toStringAsFixed(3)),
    'custom_icon_crop_scale': double.parse(
      customIconCropScale.toStringAsFixed(2),
    ),
    'custom_icon_quarter_turns': customIconQuarterTurns,
    'floating_bottom_bar': floatingBottomBar,
    'floating_bottom_bar_blur': floatingBottomBarBlur,
    'navigation_badge': navigationBadge,
    'show_home_hero_decoration': showHomeHeroDecoration,
    'custom_home_title': customHomeTitle,
    'page_scale': double.parse(pageScale.toStringAsFixed(2)),
  };

  String toJsonString() => const JsonEncoder.withIndent('  ').convert(toJson());

  static double _numField(
    Map<String, Object?> json,
    String key,
    double fallback,
    double min,
    double max,
  ) {
    final raw = json[key];
    return raw is num ? raw.toDouble().clamp(min, max) : fallback;
  }

  static ThemeCustomization fromJson(Map<String, Object?> json) {
    final rawSeed = json['seed_color_argb'];
    int? seed;
    if (rawSeed is int) {
      seed = rawSeed | 0xFF000000;
    } else if (rawSeed is String) {
      seed = parseHexColor(rawSeed);
    }
    final rawTitle = json['custom_home_title'];
    final rawBgPath = json['background_image_path'];
    final rawHomeCardPath = json['home_card_image_path'];
    final rawCustomIconPath = json['custom_icon_image_path'];
    int turnsField(String key) {
      final v = json[key];
      return v is int ? ((v % 4) + 4) % 4 : 0;
    }

    return ThemeCustomization(
      amoledDark: json['amoled_dark'] == true,
      seedColorArgb: seed,
      paletteStyle: ThemePaletteStyle.fromName(
        json['palette_style'] as String?,
      ),
      cardOpacity: _numField(json, 'card_opacity', 1.0, 0.15, 1.0),
      cardRadius: ThemeCardRadius.fromName(json['card_radius'] as String?),
      borderlessCards: json['borderless_cards'] == true,
      ambientBackground: json['ambient_background'] == true,
      backgroundImagePath: rawBgPath is String ? rawBgPath.trim() : '',
      backgroundCropX: _numField(json, 'background_crop_x', 0.0, -1.0, 1.0),
      backgroundCropY: _numField(json, 'background_crop_y', 0.0, -1.0, 1.0),
      backgroundCropScale: _numField(
        json,
        'background_crop_scale',
        1.0,
        1.0,
        3.0,
      ),
      backgroundQuarterTurns: turnsField('background_quarter_turns'),
      backgroundBlur: _numField(json, 'background_blur', 0.0, 0.0, 1.0),
      backgroundDim: _numField(json, 'background_dim', 0.25, -0.8, 0.8),
      homeCardImagePath: rawHomeCardPath is String
          ? rawHomeCardPath.trim()
          : '',
      homeCardCropX: _numField(json, 'home_card_crop_x', 0.0, -1.0, 1.0),
      homeCardCropY: _numField(json, 'home_card_crop_y', 0.0, -1.0, 1.0),
      homeCardCropScale: _numField(json, 'home_card_crop_scale', 1.0, 1.0, 3.0),
      homeCardQuarterTurns: turnsField('home_card_quarter_turns'),
      customIconImagePath: rawCustomIconPath is String
          ? rawCustomIconPath.trim()
          : '',
      customIconCropX: _numField(json, 'custom_icon_crop_x', 0.0, -1.0, 1.0),
      customIconCropY: _numField(json, 'custom_icon_crop_y', 0.0, -1.0, 1.0),
      customIconCropScale: _numField(
        json,
        'custom_icon_crop_scale',
        1.0,
        1.0,
        3.0,
      ),
      customIconQuarterTurns: turnsField('custom_icon_quarter_turns'),
      floatingBottomBar: json['floating_bottom_bar'] == true,
      floatingBottomBarBlur: json['floating_bottom_bar_blur'] != false,
      navigationBadge: json['navigation_badge'] != false,
      showHomeHeroDecoration: json['show_home_hero_decoration'] != false,
      customHomeTitle: rawTitle is String ? rawTitle.trim() : '',
      pageScale: _numField(json, 'page_scale', 1.0, 0.85, 1.15),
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
        other.borderlessCards == borderlessCards &&
        other.ambientBackground == ambientBackground &&
        other.backgroundImagePath == backgroundImagePath &&
        (other.backgroundCropX - backgroundCropX).abs() < 0.001 &&
        (other.backgroundCropY - backgroundCropY).abs() < 0.001 &&
        (other.backgroundCropScale - backgroundCropScale).abs() < 0.001 &&
        other.backgroundQuarterTurns == backgroundQuarterTurns &&
        (other.backgroundBlur - backgroundBlur).abs() < 0.001 &&
        (other.backgroundDim - backgroundDim).abs() < 0.001 &&
        other.homeCardImagePath == homeCardImagePath &&
        (other.homeCardCropX - homeCardCropX).abs() < 0.001 &&
        (other.homeCardCropY - homeCardCropY).abs() < 0.001 &&
        (other.homeCardCropScale - homeCardCropScale).abs() < 0.001 &&
        other.homeCardQuarterTurns == homeCardQuarterTurns &&
        other.customIconImagePath == customIconImagePath &&
        (other.customIconCropX - customIconCropX).abs() < 0.001 &&
        (other.customIconCropY - customIconCropY).abs() < 0.001 &&
        (other.customIconCropScale - customIconCropScale).abs() < 0.001 &&
        other.customIconQuarterTurns == customIconQuarterTurns &&
        other.floatingBottomBar == floatingBottomBar &&
        other.floatingBottomBarBlur == floatingBottomBarBlur &&
        other.navigationBadge == navigationBadge &&
        other.showHomeHeroDecoration == showHomeHeroDecoration &&
        other.customHomeTitle == customHomeTitle &&
        (other.pageScale - pageScale).abs() < 0.001;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
    amoledDark,
    seedColorArgb,
    paletteStyle,
    (cardOpacity * 100).round(),
    cardRadius,
    borderlessCards,
    ambientBackground,
    backgroundImagePath,
    (backgroundCropX * 1000).round(),
    (backgroundCropY * 1000).round(),
    (backgroundCropScale * 100).round(),
    backgroundQuarterTurns,
    (backgroundBlur * 100).round(),
    (backgroundDim * 100).round(),
    homeCardImagePath,
    (homeCardCropX * 1000).round(),
    (homeCardCropY * 1000).round(),
    (homeCardCropScale * 100).round(),
    homeCardQuarterTurns,
    customIconImagePath,
    (customIconCropX * 1000).round(),
    (customIconCropY * 1000).round(),
    (customIconCropScale * 100).round(),
    customIconQuarterTurns,
    floatingBottomBar,
    floatingBottomBarBlur,
    navigationBadge,
    showHomeHeroDecoration,
    customHomeTitle,
    (pageScale * 100).round(),
  ]);
}
