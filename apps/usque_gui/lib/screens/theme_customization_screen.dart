import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/theme_strings.dart';
import '../core/usque_motion.dart';
import '../core/usque_theme.dart';
import '../models/app_models.dart';
import '../models/theme_customization.dart';
import '../services/theme_background_picker.dart';
import '../state/app_controller.dart';
import '../widgets/common.dart';
import '../widgets/controller_selector.dart';
import '../widgets/theme_image_crop_dialog.dart';
import '../widgets/tv_text_input.dart';

enum _ThemeCategory { colors, background, cards, home, navigation, package }

typedef _ThemeView = ({
  ThemePreference theme,
  ThemeCustomization custom,
  String catalogId,
});

/// SukiSU-Nova inspired Material 3 Expressive theme customization screen.
class ThemeCustomizationScreen extends StatefulWidget {
  const ThemeCustomizationScreen({required this.controller, super.key});

  final AppController controller;

  @override
  State<ThemeCustomizationScreen> createState() =>
      _ThemeCustomizationScreenState();
}

class _ThemeCustomizationScreenState extends State<ThemeCustomizationScreen> {
  _ThemeCategory _category = _ThemeCategory.colors;
  late final TextEditingController _homeTitleController;

  @override
  void initState() {
    super.initState();
    _homeTitleController = TextEditingController(
      text: widget.controller.themeCustomization.customHomeTitle,
    );
  }

  @override
  void dispose() {
    _homeTitleController.dispose();
    super.dispose();
  }

  AppController get controller => widget.controller;

  void _update(ThemeCustomization next) {
    unawaited(controller.setThemeCustomization(next));
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _setColorMode({
    required ThemePreference mode,
    required bool amoled,
  }) async {
    await controller.setTheme(mode);
    if (controller.themeCustomization.amoledDark != amoled) {
      await controller.setThemeCustomization(
        controller.themeCustomization.copyWith(amoledDark: amoled),
      );
    }
  }

  Future<ThemeImageCropResult?> _openCropper(
    ThemeStrings ts, {
    required String imagePath,
    required ThemeCropRatio initialRatio,
    bool circularPreview = false,
  }) {
    return showThemeImageCropDialog(
      context,
      imagePath: imagePath,
      initialRatio: initialRatio,
      circularPreview: circularPreview,
      title: circularPreview ? ts.cropIconTitle : ts.cropDialogTitle,
      hint: circularPreview ? ts.cropDialogHintIcon : ts.cropDialogHint,
      screenRatioLabel: ts.cropRatioScreen,
      useOriginalLabel: ts.cropUseOriginal,
      rotateLabel: ts.cropRotateLabel,
      zoomLabel: ts.cropZoomLabel,
      resetLabel: ts.cropResetLabel,
      cancelLabel: ts.cancel,
      applyLabel: ts.cropDone,
    );
  }

  Future<void> _applyBackgroundWithCrop(
    ThemeStrings ts,
    String imagePath,
  ) async {
    final crop = await _openCropper(
      ts,
      imagePath: imagePath,
      initialRatio: ThemeCropRatio.screen,
    );
    if (crop == null || !mounted) return;
    final current = controller.themeCustomization;
    await controller.setThemeCustomization(
      current.copyWith(
        backgroundImagePath: imagePath,
        backgroundCropX: crop.cropX,
        backgroundCropY: crop.cropY,
        backgroundCropScale: crop.cropScale,
        backgroundQuarterTurns: crop.quarterTurns,
        cardOpacity: current.cardOpacity > 0.95 ? 0.85 : current.cardOpacity,
      ),
    );
    _showSnack(ts.customBgApplied);
  }

  Future<void> _applyHomeCardWithCrop(ThemeStrings ts, String imagePath) async {
    final crop = await _openCropper(
      ts,
      imagePath: imagePath,
      initialRatio: ThemeCropRatio.landscape16x9,
    );
    if (crop == null || !mounted) return;
    await controller.setThemeCustomization(
      controller.themeCustomization.copyWith(
        homeCardImagePath: imagePath,
        homeCardCropX: crop.cropX,
        homeCardCropY: crop.cropY,
        homeCardCropScale: crop.cropScale,
        homeCardQuarterTurns: crop.quarterTurns,
      ),
    );
    _showSnack(ts.homeCardBgApplied);
  }

  Future<void> _applyCustomIconWithCrop(
    ThemeStrings ts,
    String imagePath,
  ) async {
    final crop = await _openCropper(
      ts,
      imagePath: imagePath,
      initialRatio: ThemeCropRatio.square,
      circularPreview: true,
    );
    if (crop == null || !mounted) return;
    await controller.setThemeCustomization(
      controller.themeCustomization.copyWith(
        customIconImagePath: imagePath,
        customIconCropX: crop.cropX,
        customIconCropY: crop.cropY,
        customIconCropScale: crop.cropScale,
        customIconQuarterTurns: crop.quarterTurns,
      ),
    );
    _showSnack(ts.customIconApplied);
  }

  Future<void> _pickBackgroundImage(
    ThemeStrings ts,
    ThemeCustomization custom,
  ) async {
    final picked = await ThemeBackgroundPicker.pickImagePath();
    if (!mounted) return;
    if (!picked.available) {
      await _openBackgroundPathDialog(ts, custom);
      return;
    }
    if (picked.path == null) return;
    await _applyBackgroundWithCrop(ts, picked.path!);
  }

  Future<void> _pickHomeCardImage(
    ThemeStrings ts,
    ThemeCustomization custom,
  ) async {
    final picked = await ThemeBackgroundPicker.pickImagePath();
    if (!mounted) return;
    if (!picked.available) {
      await _openHomeCardPathDialog(ts, custom);
      return;
    }
    if (picked.path == null) return;
    await _applyHomeCardWithCrop(ts, picked.path!);
  }

  Future<void> _pickCustomIconImage(
    ThemeStrings ts,
    ThemeCustomization custom,
  ) async {
    final picked = await ThemeBackgroundPicker.pickImagePath();
    if (!mounted) return;
    if (!picked.available) {
      await _openCustomIconPathDialog(ts, custom);
      return;
    }
    if (picked.path == null) return;
    await _applyCustomIconWithCrop(ts, picked.path!);
  }

  Future<String?> _showImagePathDialog(
    ThemeStrings ts, {
    required String title,
    required String initialPath,
  }) async {
    final textController = TextEditingController(text: initialPath);
    final applied = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: tvTextField(
          controller: textController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: ts.customBgPathHint,
            prefixIcon: const Icon(LucideIcons.image, size: 18),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(ts.cancel),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(textController.text.trim()),
            child: Text(ts.apply),
          ),
        ],
      ),
    );
    textController.dispose();
    return applied;
  }

  Future<void> _openBackgroundPathDialog(
    ThemeStrings ts,
    ThemeCustomization custom,
  ) async {
    final applied = await _showImagePathDialog(
      ts,
      title: ts.customBgPathDialogTitle,
      initialPath: custom.backgroundImagePath,
    );
    if (applied == null || !mounted) return;
    if (applied.isEmpty) {
      await controller.setThemeCustomization(
        custom.copyWith(clearBackgroundImage: true),
      );
      _showSnack(ts.customBgCleared);
      return;
    }
    await _applyBackgroundWithCrop(ts, applied);
  }

  Future<void> _openHomeCardPathDialog(
    ThemeStrings ts,
    ThemeCustomization custom,
  ) async {
    final applied = await _showImagePathDialog(
      ts,
      title: ts.homeCardBgTitle,
      initialPath: custom.homeCardImagePath,
    );
    if (applied == null || !mounted) return;
    if (applied.isEmpty) {
      await controller.setThemeCustomization(
        custom.copyWith(clearHomeCardImage: true),
      );
      _showSnack(ts.homeCardBgCleared);
      return;
    }
    await _applyHomeCardWithCrop(ts, applied);
  }

  Future<void> _openCustomIconPathDialog(
    ThemeStrings ts,
    ThemeCustomization custom,
  ) async {
    final applied = await _showImagePathDialog(
      ts,
      title: ts.customIconTitle,
      initialPath: custom.customIconImagePath,
    );
    if (applied == null || !mounted) return;
    if (applied.isEmpty) {
      await controller.setThemeCustomization(
        custom.copyWith(clearCustomIconImage: true),
      );
      _showSnack(ts.customIconCleared);
      return;
    }
    await _applyCustomIconWithCrop(ts, applied);
  }

  Future<void> _openCustomColorDialog(
    ThemeStrings ts,
    ThemeCustomization custom,
  ) async {
    var activeArgb = custom.seedColorArgb ?? 0xFFFF9800;
    final hexController = TextEditingController(
      text: ThemeCustomization.formatHexColor(activeArgb),
    );
    String? errorText;

    final int? selected = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final r = (activeArgb >> 16) & 0xFF;
            final g = (activeArgb >> 8) & 0xFF;
            final b = activeArgb & 0xFF;
            void updateRgb(int nr, int ng, int nb) {
              activeArgb = 0xFF000000 | (nr << 16) | (ng << 8) | nb;
              hexController.text = ThemeCustomization.formatHexColor(
                activeArgb,
              );
              errorText = null;
            }

            return AlertDialog(
              title: Text(ts.customColorDialogTitle),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        _ThreeToneSwatchCircle(
                          seedColor: Color(activeArgb),
                          isDark:
                              Theme.of(context).brightness == Brightness.dark,
                          paletteStyle: custom.paletteStyle,
                          size: 48,
                          selected: false,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: tvTextField(
                            controller: hexController,
                            autofocus: true,
                            decoration: InputDecoration(
                              labelText: ts.hexLabel,
                              errorText: errorText,
                            ),
                            onChanged: (text) => setDialogState(() {
                              errorText = null;
                              final parsed = ThemeCustomization.parseHexColor(
                                text,
                              );
                              if (parsed != null) activeArgb = parsed;
                            }),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _RgbSliderRow(
                      label: 'R',
                      value: r,
                      activeColor: Colors.redAccent,
                      onChanged: (v) =>
                          setDialogState(() => updateRgb(v, g, b)),
                    ),
                    _RgbSliderRow(
                      label: 'G',
                      value: g,
                      activeColor: Colors.green,
                      onChanged: (v) =>
                          setDialogState(() => updateRgb(r, v, b)),
                    ),
                    _RgbSliderRow(
                      label: 'B',
                      value: b,
                      activeColor: Colors.blueAccent,
                      onChanged: (v) =>
                          setDialogState(() => updateRgb(r, g, v)),
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(ts.cancel),
                ),
                FilledButton(
                  onPressed: () {
                    final parsed = ThemeCustomization.parseHexColor(
                      hexController.text,
                    );
                    if (parsed == null) {
                      setDialogState(() => errorText = ts.invalidHex);
                      return;
                    }
                    Navigator.of(dialogContext).pop(parsed);
                  },
                  child: Text(ts.apply),
                ),
              ],
            );
          },
        );
      },
    );
    hexController.dispose();

    if (selected != null && mounted) {
      _update(custom.copyWith(seedColorArgb: selected));
    }
  }

  Future<void> _openPaletteStyleDialog(
    ThemeStrings ts,
    ThemeCustomization custom,
  ) async {
    final chosen = await showDialog<ThemePaletteStyle>(
      context: context,
      builder: (dialogContext) {
        final scheme = Theme.of(dialogContext).colorScheme;
        final isDark = scheme.brightness == Brightness.dark;
        final seedColor = custom.seedColorArgb != null
            ? Color(custom.seedColorArgb!)
            : scheme.primary;
        return AlertDialog(
          title: Text(ts.paletteStyleTitle),
          content: SizedBox(
            width: 340,
            child: ListView(
              shrinkWrap: true,
              children: <Widget>[
                for (final style in ThemePaletteStyle.values)
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                    leading: _ThreeToneSwatchCircle(
                      seedColor: seedColor,
                      isDark: isDark,
                      paletteStyle: style,
                      size: 32,
                      selected: custom.paletteStyle == style,
                    ),
                    title: Text(ts.paletteStyleLabel(style)),
                    trailing: custom.paletteStyle == style
                        ? Icon(
                            LucideIcons.check,
                            size: 18,
                            color: scheme.primary,
                          )
                        : null,
                    onTap: () => Navigator.of(dialogContext).pop(style),
                  ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(ts.cancel),
            ),
          ],
        );
      },
    );
    if (chosen != null && mounted) {
      _update(custom.copyWith(paletteStyle: chosen));
    }
  }

  Future<void> _openFullscreenPreview(
    ThemeStrings ts,
    ThemeCustomization custom,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        insetPadding: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        ts.previewFullscreenTitle,
                        style: Theme.of(dialogContext).textTheme.titleMedium,
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: Text(ts.previewClose),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _MiniPhonePreview(
                  custom: custom,
                  ts: ts,
                  width: 240,
                  height: 430,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _exportTheme(ThemeStrings ts, ThemeCustomization custom) async {
    await Clipboard.setData(ClipboardData(text: custom.toJsonString()));
    _showSnack(ts.exportCopied);
  }

  Future<void> _importTheme(ThemeStrings ts) async {
    final textController = TextEditingController();
    String? errorText;

    final ThemeCustomization? imported = await showDialog<ThemeCustomization>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(ts.importThemeTitle),
              content: SizedBox(
                width: 420,
                child: tvTextField(
                  controller: textController,
                  maxLines: 7,
                  minLines: 4,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: ts.importDialogHint,
                    errorText: errorText,
                  ),
                  onChanged: (_) => setDialogState(() => errorText = null),
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(ts.cancel),
                ),
                FilledButton(
                  onPressed: () {
                    final parsed = ThemeCustomization.tryParseJsonString(
                      textController.text,
                    );
                    if (parsed == null) {
                      setDialogState(() => errorText = ts.importInvalid);
                      return;
                    }
                    Navigator.of(dialogContext).pop(parsed);
                  },
                  child: Text(ts.apply),
                ),
              ],
            );
          },
        );
      },
    );
    textController.dispose();

    if (imported != null && mounted) {
      _homeTitleController.text = imported.customHomeTitle;
      await controller.setThemeCustomization(imported);
      _showSnack(ts.importSuccess);
    }
  }

  Future<void> _resetTheme(ThemeStrings ts) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(ts.resetConfirmTitle),
        content: Text(ts.resetConfirmBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(ts.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(ts.resetConfirmAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    _homeTitleController.text = '';
    await controller.resetThemeCustomization();
    await controller.setTheme(ThemePreference.system);
    _showSnack(ts.resetDone);
  }

  String _modeLabel(ThemeStrings ts, ThemePreference theme, bool amoled) {
    if (theme == ThemePreference.dark && amoled) return ts.modeAmoled;
    return switch (theme) {
      ThemePreference.system => ts.modeSystem,
      ThemePreference.light => ts.modeLight,
      ThemePreference.dark => ts.modeDark,
    };
  }

  @override
  Widget build(BuildContext context) {
    return ControllerSelector<_ThemeView>(
      controller: controller,
      selector: (app) => (
        theme: app.themePreference,
        custom: app.themeCustomization,
        catalogId: app.strings.catalogId,
      ),
      builder: (context, view) {
        final ts = ThemeStrings(view.catalogId);
        return SubPage(
          title: ts.entryTitle,
          backLabel: controller.strings.get('back'),
          contentWidth: 720,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _SukiCompactPreviewCard(
                custom: view.custom,
                modeLabel: _modeLabel(ts, view.theme, view.custom.amoledDark),
                paletteLabel: ts.paletteStyleLabel(view.custom.paletteStyle),
                ts: ts,
                onTap: () => unawaited(_openFullscreenPreview(ts, view.custom)),
              ),
              const SizedBox(height: 14),
              _SukiCategoryGrid(
                selected: _category,
                ts: ts,
                onSelected: (next) => setState(() => _category = next),
              ),
              const SizedBox(height: 14),
              AnimatedSwitcher(
                duration: UsqueMotion.of(context, UsqueMotion.fast),
                switchInCurve: UsqueMotion.standard,
                switchOutCurve: UsqueMotion.exit,
                child: KeyedSubtree(
                  key: ValueKey<_ThemeCategory>(_category),
                  child: switch (_category) {
                    _ThemeCategory.colors => _buildColorsSection(
                      context,
                      ts,
                      view.theme,
                      view.custom,
                    ),
                    _ThemeCategory.background => _buildBackgroundSection(
                      context,
                      ts,
                      view.custom,
                    ),
                    _ThemeCategory.cards => _buildCardsSection(
                      context,
                      ts,
                      view.custom,
                    ),
                    _ThemeCategory.home => _buildHomeSection(
                      context,
                      ts,
                      view.custom,
                    ),
                    _ThemeCategory.navigation => _buildNavigationSection(
                      context,
                      ts,
                      view.custom,
                    ),
                    _ThemeCategory.package => _buildPackageSection(
                      context,
                      ts,
                      view.custom,
                    ),
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildColorsSection(
    BuildContext context,
    ThemeStrings ts,
    ThemePreference theme,
    ThemeCustomization custom,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final int activeModeIndex = switch (theme) {
      ThemePreference.system => 0,
      ThemePreference.light => 1,
      ThemePreference.dark => custom.amoledDark ? 3 : 2,
    };

    return _TonalSegmentedColumn(
      children: <Widget>[
        _CategoryHeaderTile(
          icon: LucideIcons.pipette,
          title: ts.categoryColors,
          subtitle: ts.categoryColorsSummary,
        ),
        // 4-icon segmented pill mode bar matching SukiSU-Nova
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: <Widget>[
              _ModePillSegment(
                icon: Icons.brightness_4_rounded,
                tooltip: ts.modeSystem,
                selected: activeModeIndex == 0,
                isFirst: true,
                onTap: () => unawaited(
                  _setColorMode(mode: ThemePreference.system, amoled: false),
                ),
              ),
              const SizedBox(width: 4),
              _ModePillSegment(
                icon: Icons.wb_sunny_rounded,
                tooltip: ts.modeLight,
                selected: activeModeIndex == 1,
                onTap: () => unawaited(
                  _setColorMode(mode: ThemePreference.light, amoled: false),
                ),
              ),
              const SizedBox(width: 4),
              _ModePillSegment(
                icon: Icons.nightlight_round,
                tooltip: ts.modeDark,
                selected: activeModeIndex == 2,
                onTap: () => unawaited(
                  _setColorMode(mode: ThemePreference.dark, amoled: false),
                ),
              ),
              const SizedBox(width: 4),
              _ModePillSegment(
                icon: Icons.brightness_1_rounded,
                tooltip: ts.modeAmoled,
                selected: activeModeIndex == 3,
                isLast: true,
                onTap: () => unawaited(
                  _setColorMode(mode: ThemePreference.dark, amoled: true),
                ),
              ),
            ],
          ),
        ),
        // Horizontal 3-tone split-circle color swatches inside rounded squares
        SizedBox(
          height: 82,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            children: <Widget>[
              _ColorSwatchSquare(
                key: const ValueKey('theme-swatch-default'),
                tooltip: ts.defaultColor,
                seedColor: UsqueColors.ember,
                isDark: isDark,
                paletteStyle: custom.paletteStyle,
                selected: custom.seedColorArgb == null,
                onTap: () => _update(custom.copyWith(clearSeedColor: true)),
              ),
              for (final argb in kSukiSuKeyColors) ...<Widget>[
                const SizedBox(width: 10),
                _ColorSwatchSquare(
                  tooltip: ThemeCustomization.formatHexColor(argb),
                  seedColor: Color(argb),
                  isDark: isDark,
                  paletteStyle: custom.paletteStyle,
                  selected: custom.seedColorArgb == argb,
                  onTap: () => _update(custom.copyWith(seedColorArgb: argb)),
                ),
              ],
            ],
          ),
        ),
        _TonalActionTile(
          icon: LucideIcons.swatchBook,
          title: ts.paletteStyleTitle,
          trailingText: ts.paletteStyleLabel(custom.paletteStyle),
          onTap: () => unawaited(_openPaletteStyleDialog(ts, custom)),
        ),
        _TonalActionTile(
          icon: LucideIcons.palette,
          title: ts.customColor,
          subtitle: ts.customColorSubtitle,
          trailingText: custom.seedColorArgb != null
              ? ThemeCustomization.formatHexColor(custom.seedColorArgb!)
              : null,
          showChevron: true,
          onTap: () => unawaited(_openCustomColorDialog(ts, custom)),
        ),
      ],
    );
  }

  Widget _buildBackgroundSection(
    BuildContext context,
    ThemeStrings ts,
    ThemeCustomization custom,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final hasBg = custom.hasBackgroundImage;
    final blurPercent = (custom.backgroundBlur * 100).round();
    final dimPercent = (custom.backgroundDim * 100).round();

    return _TonalSegmentedColumn(
      children: <Widget>[
        _CategoryHeaderTile(
          icon: LucideIcons.image,
          title: ts.categoryBackground,
          subtitle: ts.categoryBackgroundSummary,
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  _BackgroundThumbnail(
                    path: custom.backgroundImagePath,
                    cropX: custom.backgroundCropX,
                    cropY: custom.backgroundCropY,
                    cropScale: custom.backgroundCropScale,
                    quarterTurns: custom.backgroundQuarterTurns,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          ts.customBgTitle,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          hasBg
                              ? _basename(custom.backgroundImagePath)
                              : ts.customBgNotSet,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  FilledButton.icon(
                    key: const ValueKey('theme-pick-bg-button'),
                    onPressed: () =>
                        unawaited(_pickBackgroundImage(ts, custom)),
                    icon: const Icon(LucideIcons.imagePlus, size: 17),
                    label: Text(
                      hasBg ? ts.customBgReplaceButton : ts.customBgPickButton,
                    ),
                  ),
                  if (hasBg)
                    OutlinedButton.icon(
                      key: const ValueKey('theme-clear-bg-button'),
                      onPressed: () {
                        _update(custom.copyWith(clearBackgroundImage: true));
                        _showSnack(ts.customBgCleared);
                      },
                      icon: const Icon(LucideIcons.trash2, size: 17),
                      label: Text(ts.customBgClearButton),
                    ),
                ],
              ),
            ],
          ),
        ),
        _SliderTile(
          icon: LucideIcons.droplets,
          title: ts.customBgBlurTitle,
          valueLabel: '$blurPercent%',
          value: custom.backgroundBlur,
          min: 0.0,
          max: 1.0,
          divisions: 20,
          onChanged: (v) => _update(custom.copyWith(backgroundBlur: v)),
        ),
        _SliderTile(
          icon: LucideIcons.contrast,
          title: ts.customBgDimTitle,
          valueLabel: '${dimPercent >= 0 ? '+' : ''}$dimPercent%',
          value: custom.backgroundDim,
          min: -0.8,
          max: 0.8,
          divisions: 32,
          onChanged: (v) => _update(custom.copyWith(backgroundDim: v)),
        ),
        _TonalSwitchTile(
          icon: LucideIcons.sparkles,
          title: ts.ambientBackgroundTitle,
          subtitle: ts.ambientBackgroundSubtitle,
          value: custom.ambientBackground,
          onChanged: (v) => _update(custom.copyWith(ambientBackground: v)),
        ),
      ],
    );
  }

  Widget _buildCardsSection(
    BuildContext context,
    ThemeStrings ts,
    ThemeCustomization custom,
  ) {
    final opacityPercent = (custom.cardOpacity * 100).round();
    return _TonalSegmentedColumn(
      children: <Widget>[
        _CategoryHeaderTile(
          icon: LucideIcons.layers,
          title: ts.categoryCards,
          subtitle: ts.categoryCardsSummary,
        ),
        _SliderTile(
          icon: LucideIcons.blend,
          title: ts.cardOpacityTitle,
          valueLabel: '$opacityPercent%',
          value: custom.cardOpacity,
          min: 0.15,
          max: 1.0,
          divisions: 17,
          onChanged: (v) => _update(custom.copyWith(cardOpacity: v)),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                ts.cardRadiusTitle,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 10),
              SegmentedButton<ThemeCardRadius>(
                segments: ThemeCardRadius.values
                    .map(
                      (r) => ButtonSegment<ThemeCardRadius>(
                        value: r,
                        label: Text(ts.cardRadiusLabel(r)),
                      ),
                    )
                    .toList(),
                selected: <ThemeCardRadius>{custom.cardRadius},
                onSelectionChanged: (sel) {
                  if (sel.isEmpty) return;
                  _update(custom.copyWith(cardRadius: sel.first));
                },
              ),
            ],
          ),
        ),
        _TonalSwitchTile(
          icon: LucideIcons.square,
          title: ts.borderlessCardsTitle,
          subtitle: ts.borderlessCardsSubtitle,
          value: custom.borderlessCards,
          onChanged: (v) => _update(custom.copyWith(borderlessCards: v)),
        ),
      ],
    );
  }

  Widget _buildHomeSection(
    BuildContext context,
    ThemeStrings ts,
    ThemeCustomization custom,
  ) {
    return _TonalSegmentedColumn(
      children: <Widget>[
        _CategoryHeaderTile(
          icon: LucideIcons.house,
          title: ts.categoryHome,
          subtitle: ts.categoryHomeSummary,
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                ts.customHomeTitleLabel,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 10),
              tvTextField(
                controller: _homeTitleController,
                decoration: InputDecoration(
                  hintText: ts.customHomeTitleHint,
                  prefixIcon: const Icon(LucideIcons.type, size: 18),
                  suffixIcon: custom.customHomeTitle.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _homeTitleController.clear();
                            _update(custom.copyWith(customHomeTitle: ''));
                          },
                          icon: const Icon(LucideIcons.x, size: 16),
                        ),
                ),
                onChanged: (value) =>
                    _update(custom.copyWith(customHomeTitle: value)),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  _BackgroundThumbnail(
                    path: custom.homeCardImagePath,
                    cropX: custom.homeCardCropX,
                    cropY: custom.homeCardCropY,
                    cropScale: custom.homeCardCropScale,
                    quarterTurns: custom.homeCardQuarterTurns,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          ts.homeCardBgTitle,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          custom.hasHomeCardImage
                              ? _basename(custom.homeCardImagePath)
                              : ts.homeCardBgNotSet,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  FilledButton.icon(
                    onPressed: () => unawaited(_pickHomeCardImage(ts, custom)),
                    icon: const Icon(LucideIcons.imagePlus, size: 17),
                    label: Text(
                      custom.hasHomeCardImage
                          ? ts.customBgReplaceButton
                          : ts.customBgPickButton,
                    ),
                  ),
                  if (custom.hasHomeCardImage)
                    OutlinedButton.icon(
                      onPressed: () {
                        _update(custom.copyWith(clearHomeCardImage: true));
                        _showSnack(ts.homeCardBgCleared);
                      },
                      icon: const Icon(LucideIcons.trash2, size: 17),
                      label: Text(ts.homeCardBgClearButton),
                    ),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  _BackgroundThumbnail(
                    path: custom.customIconImagePath,
                    cropX: custom.customIconCropX,
                    cropY: custom.customIconCropY,
                    cropScale: custom.customIconCropScale,
                    quarterTurns: custom.customIconQuarterTurns,
                    circular: true,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          ts.customIconTitle,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          custom.hasCustomIcon
                              ? _basename(custom.customIconImagePath)
                              : ts.customIconNotSet,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  FilledButton.icon(
                    onPressed: () =>
                        unawaited(_pickCustomIconImage(ts, custom)),
                    icon: const Icon(LucideIcons.imagePlus, size: 17),
                    label: Text(
                      custom.hasCustomIcon
                          ? ts.customBgReplaceButton
                          : ts.customBgPickButton,
                    ),
                  ),
                  if (custom.hasCustomIcon)
                    OutlinedButton.icon(
                      onPressed: () {
                        _update(custom.copyWith(clearCustomIconImage: true));
                        _showSnack(ts.customIconCleared);
                      },
                      icon: const Icon(LucideIcons.rotateCcw, size: 17),
                      label: Text(ts.customIconClearButton),
                    ),
                ],
              ),
            ],
          ),
        ),
        _TonalSwitchTile(
          icon: LucideIcons.circleDot,
          title: ts.heroDecorationTitle,
          subtitle: ts.heroDecorationSubtitle,
          value: custom.showHomeHeroDecoration,
          onChanged: (v) => _update(custom.copyWith(showHomeHeroDecoration: v)),
        ),
      ],
    );
  }

  Widget _buildNavigationSection(
    BuildContext context,
    ThemeStrings ts,
    ThemeCustomization custom,
  ) {
    return _TonalSegmentedColumn(
      children: <Widget>[
        _CategoryHeaderTile(
          icon: LucideIcons.panelBottom,
          title: ts.categoryNavigation,
          subtitle: ts.categoryNavigationSummary,
        ),
        _TonalSwitchTile(
          icon: LucideIcons.dock,
          title: ts.floatingBarTitle,
          subtitle: ts.floatingBarSubtitle,
          value: custom.floatingBottomBar,
          onChanged: (v) => _update(custom.copyWith(floatingBottomBar: v)),
        ),
        _TonalSwitchTile(
          icon: LucideIcons.droplets,
          title: ts.floatingBarBlurTitle,
          subtitle: ts.floatingBarBlurSubtitle,
          value: custom.floatingBottomBarBlur,
          onChanged: custom.floatingBottomBar
              ? (v) => _update(custom.copyWith(floatingBottomBarBlur: v))
              : null,
        ),
        _TonalSwitchTile(
          icon: LucideIcons.bellDot,
          title: ts.navBadgeTitle,
          subtitle: ts.navBadgeSubtitle,
          value: custom.navigationBadge,
          onChanged: custom.floatingBottomBar
              ? (v) => _update(custom.copyWith(navigationBadge: v))
              : null,
        ),
      ],
    );
  }

  Widget _buildPackageSection(
    BuildContext context,
    ThemeStrings ts,
    ThemeCustomization custom,
  ) {
    final scalePercent = (custom.pageScale * 100).round();
    return _TonalSegmentedColumn(
      children: <Widget>[
        _CategoryHeaderTile(
          icon: LucideIcons.slidersHorizontal,
          title: ts.categoryPackage,
          subtitle: ts.categoryPackageSummary,
        ),
        _SliderTile(
          icon: LucideIcons.zoomIn,
          title: ts.pageScaleTitle,
          valueLabel: '$scalePercent%',
          value: custom.pageScale,
          min: 0.85,
          max: 1.15,
          divisions: 6,
          onChanged: (v) => _update(custom.copyWith(pageScale: v)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final preset in <double>[0.90, 1.00, 1.10])
                ChoiceChip(
                  label: Text('${(preset * 100).round()}%'),
                  selected: (custom.pageScale - preset).abs() < 0.01,
                  onSelected: (_) =>
                      _update(custom.copyWith(pageScale: preset)),
                ),
            ],
          ),
        ),
        _TonalActionTile(
          icon: LucideIcons.copy,
          title: ts.exportThemeTitle,
          subtitle: ts.exportThemeSubtitle,
          showChevron: true,
          onTap: () => unawaited(_exportTheme(ts, custom)),
        ),
        _TonalActionTile(
          icon: LucideIcons.download,
          title: ts.importThemeTitle,
          subtitle: ts.importThemeSubtitle,
          showChevron: true,
          onTap: () => unawaited(_importTheme(ts)),
        ),
        _TonalActionTile(
          icon: LucideIcons.rotateCcw,
          title: ts.resetThemeTitle,
          subtitle: ts.resetThemeSubtitle,
          destructive: true,
          onTap: () => unawaited(_resetTheme(ts)),
        ),
      ],
    );
  }
}

String _basename(String path) {
  final normalized = path.replaceAll('\\', '/');
  final index = normalized.lastIndexOf('/');
  return index >= 0 ? normalized.substring(index + 1) : normalized;
}

/// Top compact preview card matching SukiSU-Nova's `MaterialCompactPreviewCard`:
/// mini-phone mockup on the left, Material 3 Expressive summary & 4 color dots
/// on the right. Tapping opens a full-screen preview.
class _SukiCompactPreviewCard extends StatelessWidget {
  const _SukiCompactPreviewCard({
    required this.custom,
    required this.modeLabel,
    required this.paletteLabel,
    required this.ts,
    required this.onTap,
  });

  final ThemeCustomization custom;
  final String modeLabel;
  final String paletteLabel;
  final ThemeStrings ts;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final effectiveAlpha = custom.hasBackgroundImage
        ? custom.cardOpacity.clamp(0.60, 1.0)
        : custom.cardOpacity;
    final cardColor = effectiveAlpha < 0.999
        ? scheme.surfaceContainerLow.withValues(alpha: effectiveAlpha)
        : scheme.surfaceContainerLow;

    return RepaintBoundary(
      child: Material(
        key: const ValueKey('theme-preview-card'),
        color: cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: custom.borderlessCards
              ? BorderSide.none
              : BorderSide(
                  color: scheme.outlineVariant.withValues(alpha: 0.28),
                ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                _MiniPhonePreview(
                  custom: custom,
                  ts: ts,
                  width: 96,
                  height: 178,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        ts.previewHeader,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$modeLabel · $paletteLabel',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: <Widget>[
                          _ColorDot(color: scheme.primary),
                          _ColorDot(color: scheme.secondaryContainer),
                          _ColorDot(color: scheme.tertiaryContainer),
                          _ColorDot(color: scheme.surfaceContainerHighest),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        ts.previewHint,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: Theme.of(
            context,
          ).colorScheme.outlineVariant.withValues(alpha: 0.4),
        ),
      ),
    );
  }
}

/// Miniature phone mockup showing live SukiSU-Nova style AetherLink Home.
class _MiniPhonePreview extends StatelessWidget {
  const _MiniPhonePreview({
    required this.custom,
    required this.ts,
    required this.width,
    required this.height,
  });

  final ThemeCustomization custom;
  final ThemeStrings ts;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = UsqueTokens.of(context);
    final scale = width / 96.0;
    final effectiveAlpha = custom.hasBackgroundImage
        ? custom.cardOpacity.clamp(0.60, 1.0)
        : custom.cardOpacity;
    final miniRadius = (custom.cardRadius.radius * 0.45 * scale).clamp(
      4.0,
      20.0,
    );
    final heroRadius =
        ((custom.cardRadius.radius + 8).clamp(18.0, 30.0) * 0.42 * scale).clamp(
          6.0,
          22.0,
        );
    final cardBase = custom.hasBackgroundImage
        ? scheme.surfaceContainerLow
        : scheme.surface;
    final surfaceCard = effectiveAlpha < 0.999
        ? cardBase.withValues(alpha: effectiveAlpha)
        : cardBase;
    final cardBorder = custom.borderlessCards
        ? null
        : Border.all(
            color: custom.hasBackgroundImage
                ? scheme.outlineVariant.withValues(alpha: 0.28)
                : tokens.hairline,
            width: 0.75,
          );
    final hasCardImage = custom.hasHomeCardImage;
    final heroTextColor = hasCardImage
        ? Colors.white
        : scheme.onPrimaryContainer;
    final badgeBg = hasCardImage
        ? Colors.black.withValues(alpha: 0.42)
        : scheme.onPrimaryContainer.withValues(alpha: 0.14);
    final connectedColor = tokens.success;

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: tokens.canvas,
        borderRadius: BorderRadius.circular(20 * scale),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.7),
          width: 2.0,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (custom.hasBackgroundImage)
            CroppedThemeImage(
              path: custom.backgroundImagePath,
              cropX: custom.backgroundCropX,
              cropY: custom.backgroundCropY,
              cropScale: custom.backgroundCropScale,
              quarterTurns: custom.backgroundQuarterTurns,
              blur: custom.backgroundBlur,
              maxBlurSigma: 12.0,
              dim: custom.backgroundDim,
              cacheWidth: 512,
            ),
          if (custom.ambientBackground)
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-0.8, -0.9),
                  radius: 1.4,
                  colors: <Color>[
                    scheme.primary.withValues(alpha: 0.22),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    6 * scale,
                    8 * scale,
                    6 * scale,
                    custom.floatingBottomBar ? 4 * scale : 5 * scale,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      // Top header matching HomePhoneHeader (icon + title + account chip)
                      Row(
                        children: <Widget>[
                          ClipOval(
                            child: SizedBox(
                              width: 11 * scale,
                              height: 11 * scale,
                              child: custom.hasCustomIcon
                                  ? CroppedThemeImage(
                                      path: custom.customIconImagePath,
                                      cropX: custom.customIconCropX,
                                      cropY: custom.customIconCropY,
                                      cropScale: custom.customIconCropScale,
                                      quarterTurns:
                                          custom.customIconQuarterTurns,
                                      cacheWidth: 128,
                                    )
                                  : DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: scheme.primaryContainer,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: Container(
                                          width: 5 * scale,
                                          height: 5 * scale,
                                          decoration: BoxDecoration(
                                            color: scheme.primary,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                          SizedBox(width: 3 * scale),
                          Expanded(
                            child: Text(
                              custom.effectiveHomeTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 7.5 * scale,
                                fontWeight: FontWeight.w700,
                                color: scheme.onSurface,
                              ),
                            ),
                          ),
                          Container(
                            height: 9 * scale,
                            width: 22 * scale,
                            decoration: BoxDecoration(
                              color: scheme.surfaceContainerHigh.withValues(
                                alpha: 0.85,
                              ),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 5 * scale),
                      // Expressive hero card matching HomeConnectionHero
                      Container(
                        height: 60 * scale,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(heroRadius),
                          border: custom.borderlessCards
                              ? null
                              : Border.all(
                                  color: scheme.primary.withValues(alpha: 0.22),
                                  width: 0.75,
                                ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          children: <Widget>[
                            if (hasCardImage) ...<Widget>[
                              Positioned.fill(
                                child: CroppedThemeImage(
                                  path: custom.homeCardImagePath,
                                  cropX: custom.homeCardCropX,
                                  cropY: custom.homeCardCropY,
                                  cropScale: custom.homeCardCropScale,
                                  quarterTurns: custom.homeCardQuarterTurns,
                                  dim: 0.22,
                                  cacheWidth: 512,
                                ),
                              ),
                              Positioned.fill(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: <Color>[
                                        Colors.black.withValues(alpha: 0.14),
                                        Colors.black.withValues(alpha: 0.56),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ] else
                              Positioned.fill(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: <Color>[
                                        scheme.primaryContainer,
                                        Color.lerp(
                                          scheme.primaryContainer,
                                          scheme.tertiaryContainer,
                                          0.32,
                                        )!,
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            if (custom.showHomeHeroDecoration)
                              Positioned.fill(
                                child: CustomPaint(
                                  painter: ConcentricRingsPainter(
                                    color: heroTextColor.withValues(
                                      alpha: 0.18,
                                    ),
                                  ),
                                ),
                              ),
                            Padding(
                              padding: EdgeInsets.all(5 * scale),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  Align(
                                    alignment: AlignmentDirectional.centerStart,
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 4 * scale,
                                        vertical: 1.5 * scale,
                                      ),
                                      decoration: BoxDecoration(
                                        color: badgeBg,
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                      child: Text(
                                        ts.previewBadge,
                                        style: TextStyle(
                                          fontSize: 4.5 * scale,
                                          fontWeight: FontWeight.w700,
                                          color: heroTextColor,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Center(
                                      child: Container(
                                        width: 24 * scale,
                                        height: 24 * scale,
                                        decoration: BoxDecoration(
                                          color: scheme.surfaceContainerHighest
                                              .withValues(alpha: 0.92),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: connectedColor,
                                            width: 1.5 * scale,
                                          ),
                                        ),
                                        child: Icon(
                                          LucideIcons.power,
                                          size: 9 * scale,
                                          color: scheme.onSurface,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: <Widget>[
                                      Container(
                                        width: 3.5 * scale,
                                        height: 3.5 * scale,
                                        decoration: BoxDecoration(
                                          color: connectedColor,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      SizedBox(width: 2.5 * scale),
                                      Text(
                                        ts.previewConnected,
                                        style: TextStyle(
                                          fontSize: 6.5 * scale,
                                          fontWeight: FontWeight.w700,
                                          color: heroTextColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 5 * scale),
                      // Full-width traffic card matching HomeTrafficCard
                      Container(
                        height: 32 * scale,
                        padding: EdgeInsets.all(5 * scale),
                        decoration: BoxDecoration(
                          color: surfaceCard,
                          borderRadius: BorderRadius.circular(miniRadius),
                          border: cardBorder,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Container(
                                  width: 18 * scale,
                                  height: 3.2 * scale,
                                  decoration: BoxDecoration(
                                    color: scheme.onSurface.withValues(
                                      alpha: 0.7,
                                    ),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  width: 14 * scale,
                                  height: 2.5 * scale,
                                  decoration: BoxDecoration(
                                    color: scheme.onSurfaceVariant.withValues(
                                      alpha: 0.4,
                                    ),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ],
                            ),
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(top: 4 * scale),
                                child: CustomPaint(
                                  painter: _MiniSparklinePainter(
                                    color: tokens.inbound,
                                    secondary: tokens.outbound,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 5 * scale),
                      // Status details card matching HomeStatusCard
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: surfaceCard,
                            borderRadius: BorderRadius.circular(miniRadius),
                            border: cardBorder,
                          ),
                          padding: EdgeInsets.all(5 * scale),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: List<Widget>.generate(
                              3,
                              (_) => Row(
                                children: <Widget>[
                                  Expanded(
                                    flex: 2,
                                    child: Container(
                                      height: 2.8 * scale,
                                      decoration: BoxDecoration(
                                        color: scheme.onSurfaceVariant
                                            .withValues(alpha: 0.38),
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 8 * scale),
                                  Expanded(
                                    child: Container(
                                      height: 2.8 * scale,
                                      decoration: BoxDecoration(
                                        color: scheme.onSurface.withValues(
                                          alpha: 0.55,
                                        ),
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Bottom navigation bar matching actual floating vs standard style
              if (custom.floatingBottomBar)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    6 * scale,
                    0,
                    6 * scale,
                    6 * scale,
                  ),
                  child: Container(
                    height: 15 * scale,
                    padding: EdgeInsets.symmetric(horizontal: 3 * scale),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest.withValues(
                        alpha: 0.92,
                      ),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Container(
                          width: 24 * scale,
                          height: 9 * scale,
                          decoration: BoxDecoration(
                            color: scheme.primary,
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        for (var i = 0; i < 3; i++)
                          Container(
                            width: 5.5 * scale,
                            height: 5.5 * scale,
                            decoration: BoxDecoration(
                              color: scheme.onSurfaceVariant.withValues(
                                alpha: 0.5,
                              ),
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                  ),
                )
              else
                Container(
                  height: 18 * scale,
                  padding: EdgeInsets.symmetric(horizontal: 6 * scale),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainer.withValues(
                      alpha: custom.hasBackgroundImage ? 0.88 : 1.0,
                    ),
                    border: Border(
                      top: BorderSide(color: tokens.hairline, width: 0.5),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Container(
                        width: 18 * scale,
                        height: 9 * scale,
                        decoration: BoxDecoration(
                          color: scheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      for (var i = 0; i < 3; i++)
                        Container(
                          width: 5.5 * scale,
                          height: 5.5 * scale,
                          decoration: BoxDecoration(
                            color: scheme.onSurfaceVariant.withValues(
                              alpha: 0.5,
                            ),
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniSparklinePainter extends CustomPainter {
  const _MiniSparklinePainter({required this.color, required this.secondary});

  final Color color;
  final Color secondary;

  @override
  void paint(Canvas canvas, Size size) {
    final p1 = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    final p2 = Paint()
      ..color = secondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;

    final path1 = Path()
      ..moveTo(0, size.height * 0.82)
      ..lineTo(size.width * 0.25, size.height * 0.78)
      ..lineTo(size.width * 0.35, size.height * 0.18)
      ..lineTo(size.width * 0.45, size.height * 0.80)
      ..lineTo(size.width * 0.62, size.height * 0.45)
      ..lineTo(size.width * 0.75, size.height * 0.82)
      ..lineTo(size.width, size.height * 0.72);
    final path2 = Path()
      ..moveTo(0, size.height * 0.86)
      ..lineTo(size.width * 0.5, size.height * 0.84)
      ..lineTo(size.width * 0.62, size.height * 0.65)
      ..lineTo(size.width * 0.78, size.height * 0.86)
      ..lineTo(size.width, size.height * 0.80);

    canvas.drawPath(path1, p1);
    canvas.drawPath(path2, p2);
  }

  @override
  bool shouldRepaint(covariant _MiniSparklinePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.secondary != secondary;
}

class _RgbSliderRow extends StatelessWidget {
  const _RgbSliderRow({
    required this.label,
    required this.value,
    required this.activeColor,
    required this.onChanged,
  });

  final String label;
  final int value;
  final Color activeColor;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelMedium;
    return Row(
      children: <Widget>[
        SizedBox(width: 18, child: Text(label, style: style)),
        Expanded(
          child: Slider(
            value: value.toDouble(),
            min: 0,
            max: 255,
            activeColor: activeColor,
            onChanged: (v) => onChanged(v.round()),
          ),
        ),
        SizedBox(
          width: 30,
          child: Text('$value', textAlign: TextAlign.end, style: style),
        ),
      ],
    );
  }
}

/// 2x4 rounded category grid matching SukiSU-Nova's `MaterialCategoryGrid`.
class _SukiCategoryGrid extends StatelessWidget {
  const _SukiCategoryGrid({
    required this.selected,
    required this.ts,
    required this.onSelected,
  });

  final _ThemeCategory selected;
  final ThemeStrings ts;
  final ValueChanged<_ThemeCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final items = <(_ThemeCategory, IconData, String)>[
      (_ThemeCategory.colors, LucideIcons.pipette, ts.categoryColors),
      (_ThemeCategory.background, LucideIcons.image, ts.categoryBackground),
      (_ThemeCategory.cards, LucideIcons.layers, ts.categoryCards),
      (_ThemeCategory.home, LucideIcons.house, ts.categoryHome),
      (
        _ThemeCategory.navigation,
        LucideIcons.panelBottom,
        ts.categoryNavigation,
      ),
      (
        _ThemeCategory.package,
        LucideIcons.slidersHorizontal,
        ts.categoryPackage,
      ),
    ];

    Widget buildRow(List<(_ThemeCategory, IconData, String)> row) {
      return Row(
        children: <Widget>[
          for (var i = 0; i < row.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: _CategoryGridTile(
                icon: row[i].$2,
                label: row[i].$3,
                selected: selected == row[i].$1,
                onTap: () => onSelected(row[i].$1),
              ),
            ),
          ],
        ],
      );
    }

    final tokens = UsqueTokens.of(context);
    final gridAlpha = tokens.hasCustomBackground
        ? tokens.cardOpacity.clamp(0.60, 1.0)
        : tokens.cardOpacity;
    return Container(
      key: const ValueKey('theme-category-grid'),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: gridAlpha < 0.999
            ? scheme.surfaceContainerLow.withValues(alpha: gridAlpha)
            : scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: tokens.borderlessCards
            ? null
            : Border.all(color: scheme.outlineVariant.withValues(alpha: 0.28)),
      ),
      child: Column(
        children: <Widget>[
          buildRow(items.sublist(0, 3)),
          const SizedBox(height: 6),
          buildRow(items.sublist(3, 6)),
        ],
      ),
    );
  }
}

class _CategoryGridTile extends StatelessWidget {
  const _CategoryGridTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bg = selected ? scheme.primary : scheme.surfaceContainer;
    final fg = selected ? scheme.onPrimary : scheme.onSurface;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(selected ? 999 : 16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: AnimatedContainer(
            duration: UsqueMotion.of(context, UsqueMotion.fast),
            curve: UsqueMotion.standard,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(icon, size: 18, color: fg),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    letterSpacing: 0,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// SukiSU-Nova `SegmentedColumn` style tonal group with 2px gaps between
/// rounded list segments.
class _TonalSegmentedColumn extends StatelessWidget {
  const _TonalSegmentedColumn({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = UsqueTokens.of(context);
    final effectiveAlpha = tokens.hasCustomBackground
        ? tokens.cardOpacity.clamp(0.60, 1.0)
        : tokens.cardOpacity;
    final surface = effectiveAlpha < 0.999
        ? scheme.surfaceContainerLow.withValues(alpha: effectiveAlpha)
        : scheme.surfaceContainerLow;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: List<Widget>.generate(children.length, (index) {
        final isFirst = index == 0;
        final isLast = index == children.length - 1;
        final radius = BorderRadius.vertical(
          top: Radius.circular(isFirst ? 22 : 6),
          bottom: Radius.circular(isLast ? 22 : 6),
        );
        return Padding(
          padding: EdgeInsets.only(bottom: isLast ? 0 : 3),
          child: Material(
            color: surface,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: children[index],
          ),
        );
      }),
    );
  }
}

class _CategoryHeaderTile extends StatelessWidget {
  const _CategoryHeaderTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: <Widget>[
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 19, color: scheme.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModePillSegment extends StatelessWidget {
  const _ModePillSegment({
    required this.icon,
    required this.tooltip,
    required this.selected,
    required this.onTap,
    this.isFirst = false,
    this.isLast = false,
  });

  final IconData icon;
  final String tooltip;
  final bool selected;
  final VoidCallback onTap;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = selected
        ? BorderRadius.circular(999)
        : BorderRadius.horizontal(
            left: Radius.circular(isFirst ? 20 : 8),
            right: Radius.circular(isLast ? 20 : 8),
          );
    return Expanded(
      child: Tooltip(
        message: tooltip,
        child: Semantics(
          button: true,
          selected: selected,
          label: tooltip,
          child: Material(
            color: selected ? scheme.primary : scheme.surfaceContainerHigh,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: SizedBox(
                height: 44,
                child: Icon(
                  icon,
                  size: 20,
                  color: selected ? scheme.onPrimary : scheme.onSurface,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Material You 3-tone split-circle color swatch inside a rounded square,
/// matching SukiSU-Nova's `ColorButtonMaterial`.
class _ColorSwatchSquare extends StatelessWidget {
  const _ColorSwatchSquare({
    required this.tooltip,
    required this.seedColor,
    required this.isDark,
    required this.paletteStyle,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String tooltip;
  final Color seedColor;
  final bool isDark;
  final ThemePaletteStyle paletteStyle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        selected: selected,
        label: tooltip,
        child: Material(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              width: 62,
              height: 62,
              child: Center(
                child: _ThreeToneSwatchCircle(
                  seedColor: seedColor,
                  isDark: isDark,
                  paletteStyle: paletteStyle,
                  size: 46,
                  selected: selected,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

typedef _SwatchKey = (int, bool, ThemePaletteStyle);
typedef _SwatchPalette = ({
  Color top,
  Color bottom,
  Color center,
  Color onPrimary,
});

class _ThreeToneSwatchCircle extends StatelessWidget {
  const _ThreeToneSwatchCircle({
    required this.seedColor,
    required this.isDark,
    required this.paletteStyle,
    required this.size,
    required this.selected,
  });

  final Color seedColor;
  final bool isDark;
  final ThemePaletteStyle paletteStyle;
  final double size;
  final bool selected;

  static final Map<_SwatchKey, _SwatchPalette> _cache =
      <_SwatchKey, _SwatchPalette>{};

  @override
  Widget build(BuildContext context) {
    final key = (seedColor.toARGB32(), isDark, paletteStyle);
    final colors = _cache.putIfAbsent(key, () {
      if (_cache.length > 256) _cache.clear();
      final previewScheme = ColorScheme.fromSeed(
        seedColor: seedColor,
        brightness: isDark ? Brightness.dark : Brightness.light,
        dynamicSchemeVariant: paletteStyle.toDynamicSchemeVariant(),
      );
      return (
        top: previewScheme.secondaryContainer,
        bottom: previewScheme.tertiaryContainer,
        center: previewScheme.primary,
        onPrimary: previewScheme.onPrimary,
      );
    });
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          CustomPaint(
            size: Size.square(size),
            painter: _ThreeTonePainter(
              topColor: colors.top,
              bottomColor: colors.bottom,
              centerColor: colors.center,
              ringColor: selected ? colors.center : null,
            ),
          ),
          if (selected)
            Icon(
              Icons.check_rounded,
              size: size * 0.38,
              color: colors.onPrimary,
            ),
        ],
      ),
    );
  }
}

class _ThreeTonePainter extends CustomPainter {
  const _ThreeTonePainter({
    required this.topColor,
    required this.bottomColor,
    required this.centerColor,
    this.ringColor,
  });

  final Color topColor;
  final Color bottomColor;
  final Color centerColor;
  final Color? ringColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2;
    final innerRadius = ringColor != null ? outerRadius - 4.5 : outerRadius - 1;

    if (ringColor != null) {
      final ringPaint = Paint()
        ..color = ringColor!
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2;
      canvas.drawCircle(center, outerRadius - 1.2, ringPaint);
    }

    final rect = Rect.fromCircle(center: center, radius: innerRadius);
    canvas.drawArc(
      rect,
      3.14159265,
      3.14159265,
      true,
      Paint()..color = topColor,
    );
    canvas.drawArc(rect, 0, 3.14159265, true, Paint()..color = bottomColor);
    canvas.drawCircle(center, innerRadius * 0.48, Paint()..color = centerColor);
  }

  @override
  bool shouldRepaint(covariant _ThreeTonePainter oldDelegate) =>
      oldDelegate.topColor != topColor ||
      oldDelegate.bottomColor != bottomColor ||
      oldDelegate.centerColor != centerColor ||
      oldDelegate.ringColor != ringColor;
}

class _TonalActionTile extends StatelessWidget {
  const _TonalActionTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.trailingText,
    this.showChevron = false,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? trailingText;
  final bool showChevron;
  final bool destructive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final iconColor = destructive ? scheme.error : scheme.primary;
    final titleColor = destructive ? scheme.error : scheme.onSurface;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: <Widget>[
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: titleColor,
                    ),
                  ),
                  if (subtitle != null) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailingText != null) ...<Widget>[
              const SizedBox(width: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 132),
                child: Text(
                  trailingText!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.primary,
                  ),
                ),
              ),
            ],
            if (showChevron) ...<Widget>[
              const SizedBox(width: 6),
              Icon(
                LucideIcons.chevronRight,
                size: 18,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TonalSwitchTile extends StatelessWidget {
  const _TonalSwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      secondary: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 18, color: scheme.primary),
      ),
      title: Text(title, style: theme.textTheme.titleSmall),
      subtitle: Text(
        subtitle,
        style: theme.textTheme.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      value: value,
      onChanged: onChanged,
    );
  }
}

class _SliderTile extends StatelessWidget {
  const _SliderTile({
    required this.icon,
    required this.title,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 18, color: scheme.primary),
              const SizedBox(width: 10),
              Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
              Text(
                valueLabel,
                style: UsqueTheme.readout(
                  context,
                  size: 13.5,
                  color: scheme.primary,
                ),
              ),
            ],
          ),
          Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _BackgroundThumbnail extends StatelessWidget {
  const _BackgroundThumbnail({
    required this.path,
    this.cropX = 0.0,
    this.cropY = 0.0,
    this.cropScale = 1.0,
    this.quarterTurns = 0,
    this.circular = false,
  });

  final String path;
  final double cropX;
  final double cropY;
  final double cropScale;
  final int quarterTurns;
  final bool circular;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final trimmed = path.trim();
    return Container(
      width: 58,
      height: 58,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        shape: circular ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circular ? null : BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: trimmed.isEmpty
          ? Icon(LucideIcons.image, size: 22, color: scheme.onSurfaceVariant)
          : CroppedThemeImage(
              path: trimmed,
              cropX: cropX,
              cropY: cropY,
              cropScale: cropScale,
              quarterTurns: quarterTurns,
              cacheWidth: 256,
              fallback: Icon(
                LucideIcons.imageOff,
                size: 22,
                color: scheme.error,
              ),
            ),
    );
  }
}
