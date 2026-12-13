import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/theme_strings.dart';
import '../core/usque_theme.dart';
import '../models/app_models.dart';
import '../models/theme_customization.dart';
import '../state/app_controller.dart';
import '../widgets/common.dart';
import '../widgets/controller_selector.dart';
import '../widgets/tv_text_input.dart';
import '../widgets/usque_dialog.dart';
import '../widgets/usque_logo.dart';

enum _ThemeCategory { colors, surface, navigation, package }

/// SukiSU-Nova inspired theme and appearance customization screen.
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

  AppController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _homeTitleController = TextEditingController(
      text: controller.themeCustomization.customHomeTitle,
    );
  }

  @override
  void dispose() {
    _homeTitleController.dispose();
    super.dispose();
  }

  Future<void> _update(ThemeCustomization next) =>
      controller.setThemeCustomization(next);

  Future<void> _setColorMode(int index) async {
    final current = controller.themeCustomization;
    switch (index) {
      case 0:
        await controller.setTheme(ThemePreference.system);
        if (current.amoledDark) {
          await _update(current.copyWith(amoledDark: false));
        }
      case 1:
        await controller.setTheme(ThemePreference.light);
        if (current.amoledDark) {
          await _update(current.copyWith(amoledDark: false));
        }
      case 2:
        await controller.setTheme(ThemePreference.dark);
        if (current.amoledDark) {
          await _update(current.copyWith(amoledDark: false));
        }
      case 3:
        await controller.setTheme(ThemePreference.dark);
        await _update(current.copyWith(amoledDark: true));
    }
  }

  Future<void> _openCustomColorDialog(
    BuildContext context,
    ThemeStrings labels,
    ThemeCustomization custom,
  ) async {
    final initial = Color(custom.seedColorArgb ?? UsqueColors.ember.toARGB32());
    final selected = await showDialog<int>(
      context: context,
      builder: (_) => _CustomColorDialog(labels: labels, initial: initial),
    );
    if (selected != null && mounted) {
      await _update(custom.copyWith(seedColorArgb: selected));
    }
  }

  Future<void> _exportTheme(BuildContext context, ThemeStrings labels) async {
    final json = controller.themeCustomization.toJsonString();
    await Clipboard.setData(ClipboardData(text: json));
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(labels.exportCopied)));
  }

  Future<void> _importTheme(BuildContext context, ThemeStrings labels) async {
    final input = TextEditingController();
    String? error;
    final imported = await showDialog<ThemeCustomization>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => UsqueDialog(
          icon: Icons.content_paste_rounded,
          title: labels.importThemeTitle,
          width: 440,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              tvTextField(
                key: const ValueKey('theme-import-input'),
                controller: input,
                maxLines: 6,
                style: UsqueTheme.mono(dialogContext, size: 12.5),
                decoration: InputDecoration(
                  hintText: labels.importDialogHint,
                  errorText: error,
                ),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(labels.cancel),
            ),
            FilledButton(
              key: const ValueKey('theme-import-confirm'),
              onPressed: () {
                final parsed = ThemeCustomization.tryParseJsonString(
                  input.text,
                );
                if (parsed == null) {
                  setDialogState(() => error = labels.importInvalid);
                  return;
                }
                Navigator.pop(dialogContext, parsed);
              },
              child: Text(labels.apply),
            ),
          ],
        ),
      ),
    );
    input.dispose();
    if (imported == null || !context.mounted) return;
    await _update(imported);
    _homeTitleController.text = imported.customHomeTitle;
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(labels.importSuccess)));
  }

  Future<void> _resetTheme(BuildContext context, ThemeStrings labels) async {
    await controller.setTheme(ThemePreference.system);
    await controller.resetThemeCustomization();
    _homeTitleController.clear();
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(labels.resetDone)));
  }

  @override
  Widget build(BuildContext context) {
    return ControllerSelector<
      ({ThemePreference theme, ThemeCustomization custom, String catalogId})
    >(
      controller: controller,
      selector: (app) => (
        theme: app.themePreference,
        custom: app.themeCustomization,
        catalogId: app.strings.catalogId,
      ),
      builder: (context, view) {
        final labels = ThemeStrings(view.catalogId);
        final strings = controller.strings;
        final custom = view.custom;
        final modeIndex = switch (view.theme) {
          ThemePreference.system => 0,
          ThemePreference.light => 1,
          ThemePreference.dark => custom.amoledDark ? 3 : 2,
        };

        return SubPage(
          contentWidth: 880,
          title: labels.entryTitle,
          subtitle: labels.entrySubtitle,
          backLabel: strings.get('back'),
          child: PanelStack(
            spacing: 20,
            children: <Widget>[
              _ThemeLivePreviewCard(
                labels: labels,
                title: custom.effectiveHomeTitle,
                floatingBar: custom.floatingBottomBar,
              ),
              _CategoryBar(
                labels: labels,
                selected: _category,
                onSelected: (next) => setState(() => _category = next),
              ),
              switch (_category) {
                _ThemeCategory.colors => _ColorsCategory(
                  labels: labels,
                  modeIndex: modeIndex,
                  custom: custom,
                  onModeSelected: _setColorMode,
                  onSelectSeed: (argb) => argb == null
                      ? _update(custom.copyWith(clearSeedColor: true))
                      : _update(custom.copyWith(seedColorArgb: argb)),
                  onOpenCustomPicker: () =>
                      _openCustomColorDialog(context, labels, custom),
                  onSelectPalette: (style) =>
                      _update(custom.copyWith(paletteStyle: style)),
                ),
                _ThemeCategory.surface => _SurfaceCategory(
                  labels: labels,
                  custom: custom,
                  onUpdate: _update,
                ),
                _ThemeCategory.navigation => _NavigationCategory(
                  labels: labels,
                  custom: custom,
                  homeTitleController: _homeTitleController,
                  onUpdate: _update,
                ),
                _ThemeCategory.package => _PackageCategory(
                  labels: labels,
                  onExport: () => _exportTheme(context, labels),
                  onImport: () => _importTheme(context, labels),
                  onReset: () => _resetTheme(context, labels),
                ),
              },
            ],
          ),
        );
      },
    );
  }
}

class _ThemeLivePreviewCard extends StatelessWidget {
  const _ThemeLivePreviewCard({
    required this.labels,
    required this.title,
    required this.floatingBar,
  });

  final ThemeStrings labels;
  final String title;
  final bool floatingBar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tokens = UsqueTokens.of(context);
    final swatches = <Color>[
      scheme.primary,
      scheme.primaryContainer,
      scheme.secondary,
      scheme.tertiary,
      scheme.surfaceContainerHighest,
    ];

    return Container(
      key: const ValueKey('theme-live-preview'),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow.withValues(alpha: tokens.cardOpacity),
        borderRadius: BorderRadius.circular(tokens.cardRadius),
        border: Border.all(color: tokens.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                labels.previewTitle,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  for (final color in swatches)
                    Container(
                      width: 18,
                      height: 18,
                      margin: const EdgeInsetsDirectional.only(start: 6),
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: scheme.outlineVariant.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(
                (tokens.cardRadius - 4).clamp(10, 24).toDouble(),
              ),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: scheme.surface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: const UsqueLogo(size: 32),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        labels.previewConnected,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onPrimaryContainer.withValues(
                            alpha: 0.85,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    labels.previewReady,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (floatingBar) ...<Widget>[
            const SizedBox(height: 12),
            Center(
              child: Container(
                height: 30,
                width: 180,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: <Widget>[
                    Container(
                      width: 40,
                      height: 20,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Icon(
                        LucideIcons.house,
                        size: 13,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    Icon(
                      LucideIcons.layers3,
                      size: 13,
                      color: scheme.onSurfaceVariant,
                    ),
                    Icon(
                      LucideIcons.waypoints,
                      size: 13,
                      color: scheme.onSurfaceVariant,
                    ),
                    Icon(
                      LucideIcons.settings,
                      size: 13,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  final ThemeStrings labels;
  final _ThemeCategory selected;
  final ValueChanged<_ThemeCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    final entries = <(_ThemeCategory, IconData, String)>[
      (_ThemeCategory.colors, Icons.colorize_rounded, labels.categoryColors),
      (_ThemeCategory.surface, Icons.wallpaper_rounded, labels.categorySurface),
      (
        _ThemeCategory.navigation,
        Icons.view_carousel_rounded,
        labels.categoryNavigation,
      ),
      (_ThemeCategory.package, Icons.palette_rounded, labels.categoryPackage),
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        for (final (category, icon, label) in entries)
          ChoiceChip(
            key: ValueKey('theme-category-${category.name}'),
            avatar: Icon(icon, size: 17),
            label: Text(label),
            selected: selected == category,
            onSelected: (_) => onSelected(category),
          ),
      ],
    );
  }
}

class _ColorsCategory extends StatelessWidget {
  const _ColorsCategory({
    required this.labels,
    required this.modeIndex,
    required this.custom,
    required this.onModeSelected,
    required this.onSelectSeed,
    required this.onOpenCustomPicker,
    required this.onSelectPalette,
  });

  final ThemeStrings labels;
  final int modeIndex;
  final ThemeCustomization custom;
  final ValueChanged<int> onModeSelected;
  final ValueChanged<int?> onSelectSeed;
  final VoidCallback onOpenCustomPicker;
  final ValueChanged<ThemePaletteStyle> onSelectPalette;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isPresetSelected =
        custom.seedColorArgb != null &&
        kSukiSuKeyColors.contains(custom.seedColorArgb);
    final hasCustomColor = custom.seedColorArgb != null && !isPresetSelected;

    return PanelStack(
      spacing: 16,
      children: <Widget>[
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SectionTitle(
                icon: LucideIcons.sunMoon,
                title: labels.colorModeTitle,
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final (index, icon, text) in <(int, IconData, String)>[
                    (0, Icons.brightness_auto_rounded, labels.modeSystem),
                    (1, Icons.light_mode_rounded, labels.modeLight),
                    (2, Icons.dark_mode_rounded, labels.modeDark),
                    (3, Icons.contrast_rounded, labels.modeAmoled),
                  ])
                    ChoiceChip(
                      key: ValueKey('theme-mode-$index'),
                      avatar: Icon(icon, size: 17),
                      label: Text(text),
                      selected: modeIndex == index,
                      onSelected: (_) => onModeSelected(index),
                    ),
                ],
              ),
            ],
          ),
        ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SectionTitle(
                icon: Icons.palette_rounded,
                title: labels.keyColorTitle,
                subtitle: labels.keyColorSubtitle,
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: <Widget>[
                  _ColorDotButton(
                    key: const ValueKey('theme-seed-default'),
                    color: UsqueColors.ember,
                    selected: custom.seedColorArgb == null,
                    tooltip: labels.defaultColor,
                    badgeIcon: Icons.auto_awesome_rounded,
                    onTap: () => onSelectSeed(null),
                  ),
                  for (final argb in kSukiSuKeyColors)
                    _ColorDotButton(
                      key: ValueKey(
                        'theme-seed-${ThemeCustomization.formatHexColor(argb)}',
                      ),
                      color: Color(argb),
                      selected: custom.seedColorArgb == argb,
                      tooltip: ThemeCustomization.formatHexColor(argb),
                      onTap: () => onSelectSeed(argb),
                    ),
                  ActionChip(
                    key: const ValueKey('theme-seed-custom'),
                    avatar: hasCustomColor
                        ? Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: Color(custom.seedColorArgb!),
                              shape: BoxShape.circle,
                              border: Border.all(color: scheme.outline),
                            ),
                          )
                        : const Icon(Icons.colorize_rounded, size: 17),
                    label: Text(
                      hasCustomColor
                          ? ThemeCustomization.formatHexColor(
                              custom.seedColorArgb!,
                            )
                          : labels.customColor,
                    ),
                    onPressed: onOpenCustomPicker,
                  ),
                ],
              ),
            ],
          ),
        ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SectionTitle(
                icon: Icons.tune_rounded,
                title: labels.paletteStyleTitle,
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final style in ThemePaletteStyle.values)
                    ChoiceChip(
                      key: ValueKey('theme-palette-${style.name}'),
                      label: Text(labels.paletteStyleLabel(style)),
                      selected: custom.paletteStyle == style,
                      onSelected: (_) => onSelectPalette(style),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ColorDotButton extends StatelessWidget {
  const _ColorDotButton({
    required this.color,
    required this.selected,
    required this.tooltip,
    required this.onTap,
    this.badgeIcon,
    super.key,
  });

  final Color color;
  final bool selected;
  final String tooltip;
  final VoidCallback onTap;
  final IconData? badgeIcon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final foreground = color.computeLuminance() > 0.55
        ? Colors.black87
        : Colors.white;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        selected: selected,
        label: tooltip,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected
                    ? scheme.onSurface
                    : scheme.outlineVariant.withValues(alpha: 0.6),
                width: selected ? 3 : 1,
              ),
            ),
            alignment: Alignment.center,
            child: selected
                ? Icon(LucideIcons.check, size: 18, color: foreground)
                : badgeIcon != null
                ? Icon(badgeIcon, size: 16, color: foreground)
                : null,
          ),
        ),
      ),
    );
  }
}

class _SurfaceCategory extends StatelessWidget {
  const _SurfaceCategory({
    required this.labels,
    required this.custom,
    required this.onUpdate,
  });

  final ThemeStrings labels;
  final ThemeCustomization custom;
  final ValueChanged<ThemeCustomization> onUpdate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PanelStack(
      spacing: 16,
      children: <Widget>[
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: SwitchListTile(
            key: const ValueKey('theme-ambient-background'),
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.wallpaper_rounded),
            title: Text(labels.ambientBackgroundTitle),
            subtitle: Text(labels.ambientBackgroundSubtitle),
            value: custom.ambientBackground,
            onChanged: (value) =>
                onUpdate(custom.copyWith(ambientBackground: value)),
          ),
        ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      labels.cardOpacityTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  Text(
                    '${(custom.cardOpacity * 100).round()}%',
                    style: UsqueTheme.readout(context),
                  ),
                ],
              ),
              Slider(
                key: const ValueKey('theme-card-opacity-slider'),
                value: custom.cardOpacity,
                min: 0.4,
                max: 1.0,
                divisions: 12,
                onChanged: (value) =>
                    onUpdate(custom.copyWith(cardOpacity: value)),
              ),
              const SizedBox(height: 12),
              Text(labels.cardRadiusTitle, style: theme.textTheme.titleMedium),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final preset in ThemeCardRadius.values)
                    ChoiceChip(
                      key: ValueKey('theme-radius-${preset.name}'),
                      label: Text(
                        '${labels.cardRadiusLabel(preset)} (${preset.radius.round()})',
                      ),
                      selected: custom.cardRadius == preset,
                      onSelected: (_) =>
                          onUpdate(custom.copyWith(cardRadius: preset)),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NavigationCategory extends StatelessWidget {
  const _NavigationCategory({
    required this.labels,
    required this.custom,
    required this.homeTitleController,
    required this.onUpdate,
  });

  final ThemeStrings labels;
  final ThemeCustomization custom;
  final TextEditingController homeTitleController;
  final ValueChanged<ThemeCustomization> onUpdate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PanelStack(
      spacing: 16,
      children: <Widget>[
        Panel(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: <Widget>[
              SwitchListTile(
                key: const ValueKey('theme-floating-bar-switch'),
                contentPadding: EdgeInsets.zero,
                secondary: const Icon(Icons.view_carousel_rounded),
                title: Text(labels.floatingBarTitle),
                subtitle: Text(labels.floatingBarSubtitle),
                value: custom.floatingBottomBar,
                onChanged: (value) =>
                    onUpdate(custom.copyWith(floatingBottomBar: value)),
              ),
              if (custom.floatingBottomBar)
                SwitchListTile(
                  key: const ValueKey('theme-floating-bar-blur-switch'),
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(Icons.blur_on_rounded),
                  title: Text(labels.floatingBarBlurTitle),
                  subtitle: Text(labels.floatingBarBlurSubtitle),
                  value: custom.floatingBottomBarBlur,
                  onChanged: (value) =>
                      onUpdate(custom.copyWith(floatingBottomBarBlur: value)),
                ),
            ],
          ),
        ),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                labels.customHomeTitleLabel,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              tvTextField(
                key: const ValueKey('theme-custom-home-title'),
                controller: homeTitleController,
                maxLength: 32,
                decoration: InputDecoration(
                  hintText: labels.customHomeTitleHint,
                  counterText: '',
                ),
                onChanged: (value) =>
                    onUpdate(custom.copyWith(customHomeTitle: value)),
              ),
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      labels.pageScaleTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  Text(
                    '${(custom.pageScale * 100).round()}%',
                    style: UsqueTheme.readout(context),
                  ),
                ],
              ),
              Slider(
                key: const ValueKey('theme-page-scale-slider'),
                value: custom.pageScale,
                min: 0.85,
                max: 1.15,
                divisions: 6,
                onChanged: (value) =>
                    onUpdate(custom.copyWith(pageScale: value)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PackageCategory extends StatelessWidget {
  const _PackageCategory({
    required this.labels,
    required this.onExport,
    required this.onImport,
    required this.onReset,
  });

  final ThemeStrings labels;
  final VoidCallback onExport;
  final VoidCallback onImport;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Panel(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ContentList(
        children: <Widget>[
          LinkRow(
            key: const ValueKey('theme-export-json'),
            icon: Icons.content_copy_rounded,
            title: labels.exportThemeTitle,
            subtitle: labels.exportThemeSubtitle,
            onTap: onExport,
          ),
          LinkRow(
            key: const ValueKey('theme-import-json'),
            icon: Icons.content_paste_rounded,
            title: labels.importThemeTitle,
            subtitle: labels.importThemeSubtitle,
            onTap: onImport,
          ),
          LinkRow(
            key: const ValueKey('theme-reset-default'),
            icon: Icons.restart_alt_rounded,
            title: labels.resetThemeTitle,
            subtitle: labels.resetThemeSubtitle,
            onTap: onReset,
          ),
        ],
      ),
    );
  }
}

class _CustomColorDialog extends StatefulWidget {
  const _CustomColorDialog({required this.labels, required this.initial});

  final ThemeStrings labels;
  final Color initial;

  @override
  State<_CustomColorDialog> createState() => _CustomColorDialogState();
}

class _CustomColorDialogState extends State<_CustomColorDialog> {
  late int _r;
  late int _g;
  late int _b;
  late final TextEditingController _hexController;
  String? _error;

  @override
  void initState() {
    super.initState();
    final argb = widget.initial.toARGB32();
    _r = (argb >> 16) & 0xFF;
    _g = (argb >> 8) & 0xFF;
    _b = argb & 0xFF;
    _hexController = TextEditingController(
      text: ThemeCustomization.formatHexColor(argb),
    );
  }

  @override
  void dispose() {
    _hexController.dispose();
    super.dispose();
  }

  int get _currentArgb => 0xFF000000 | (_r << 16) | (_g << 8) | _b;

  void _syncHex() {
    _hexController.text = ThemeCustomization.formatHexColor(_currentArgb);
    _error = null;
  }

  void _onHexChanged(String text) {
    final parsed = ThemeCustomization.parseHexColor(text);
    if (parsed == null) {
      setState(() => _error = widget.labels.invalidHex);
      return;
    }
    setState(() {
      _r = (parsed >> 16) & 0xFF;
      _g = (parsed >> 8) & 0xFF;
      _b = parsed & 0xFF;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final current = Color(_currentArgb);
    return UsqueDialog(
      icon: Icons.colorize_rounded,
      title: widget.labels.customColorDialogTitle,
      width: 400,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            height: 56,
            decoration: BoxDecoration(
              color: current,
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: Text(
              ThemeCustomization.formatHexColor(_currentArgb),
              style: UsqueTheme.mono(
                context,
                size: 14,
                weight: FontWeight.w600,
                color: current.computeLuminance() > 0.55
                    ? Colors.black87
                    : Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 14),
          tvTextField(
            key: const ValueKey('theme-custom-hex-input'),
            controller: _hexController,
            style: UsqueTheme.mono(context),
            decoration: InputDecoration(
              labelText: widget.labels.hexLabel,
              errorText: _error,
            ),
            onChanged: _onHexChanged,
          ),
          const SizedBox(height: 10),
          _ChannelSlider(
            label: 'R',
            value: _r,
            activeColor: Colors.red,
            onChanged: (v) => setState(() {
              _r = v;
              _syncHex();
            }),
          ),
          _ChannelSlider(
            label: 'G',
            value: _g,
            activeColor: Colors.green,
            onChanged: (v) => setState(() {
              _g = v;
              _syncHex();
            }),
          ),
          _ChannelSlider(
            label: 'B',
            value: _b,
            activeColor: Colors.blue,
            onChanged: (v) => setState(() {
              _b = v;
              _syncHex();
            }),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(widget.labels.cancel),
        ),
        FilledButton(
          key: const ValueKey('theme-custom-color-apply'),
          onPressed: _error == null
              ? () => Navigator.pop(context, _currentArgb)
              : null,
          child: Text(widget.labels.apply),
        ),
      ],
    );
  }
}

class _ChannelSlider extends StatelessWidget {
  const _ChannelSlider({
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
    return Row(
      children: <Widget>[
        SizedBox(
          width: 20,
          child: Text(label, style: UsqueTheme.mono(context, size: 12)),
        ),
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
          width: 32,
          child: Text(
            '$value',
            textAlign: TextAlign.end,
            style: UsqueTheme.mono(context, size: 12),
          ),
        ),
      ],
    );
  }
}
