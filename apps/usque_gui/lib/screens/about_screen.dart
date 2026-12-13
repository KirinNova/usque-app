import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../core/legal_links.dart';
import '../core/theme_strings.dart';
import '../core/usque_theme.dart';
import '../state/app_controller.dart';
import '../widgets/clear_data_panel.dart';
import '../widgets/common.dart';
import '../widgets/external_link.dart';
import '../widgets/theme_image_crop_dialog.dart';
import '../widgets/usque_logo.dart';

/// AetherLink About screen styled after SukiSU-Nova's Material 3 Expressive
/// hero card layout while preserving all AetherLink legal, source, license,
/// technical details, and data-reset controls.
class AboutScreen extends StatelessWidget {
  const AboutScreen({required this.controller, super.key});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final strings = controller.strings;
    final themeStrings = ThemeStrings(strings.catalogId);
    final material = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    void open(String url) => openExternalLink(context, strings, url);

    final heroTextColor = scheme.onPrimary;

    return SubPage(
      contentWidth: 880,
      title: material.aboutListTileTitle('AetherLink'),
      backLabel: strings.get('back'),
      child: PanelStack(
        spacing: 20,
        children: <Widget>[
          Material(
            key: const ValueKey('about-hero-card'),
            color: scheme.primary,
            borderRadius: BorderRadius.circular(28),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: <Widget>[
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: ConcentricRingsPainter(
                        color: heroTextColor.withValues(alpha: 0.16),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        clipBehavior: Clip.antiAlias,
                        alignment: Alignment.center,
                        child: const UsqueLogo(size: 50),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'AetherLink',
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: heroTextColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        strings.get('app_version'),
                        style: UsqueTheme.mono(
                          context,
                          size: 13.5,
                          color: heroTextColor.withValues(alpha: 0.92),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        themeStrings.aboutTagline,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: heroTextColor.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(strings.get('unofficial')),
                const SizedBox(height: 8),
                HintText(strings.get('trademark_attribution')),
              ],
            ),
          ),
          Panel(
            key: const ValueKey('about-disclaimer-panel'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      LucideIcons.shieldAlert,
                      size: 18,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        themeStrings.aboutDisclaimerTitle,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                for (final (idx, item)
                    in themeStrings.aboutDisclaimerItems.indexed) ...<Widget>[
                  if (idx > 0) const SizedBox(height: 8),
                  Text(
                    '${idx + 1}. $item',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.45,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Panel(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: ContentList(
              children: <Widget>[
                for (final (index, (labelKey, url))
                    in kCloudflareLegalLinks.indexed)
                  LinkRow(
                    key: ValueKey('about-$labelKey'),
                    icon: const <IconData>[
                      LucideIcons.fileText,
                      LucideIcons.shieldCheck,
                      LucideIcons.building2,
                    ][index],
                    title: strings.get(labelKey),
                    external: true,
                    onTap: () => open(url),
                  ),
                LinkRow(
                  key: const ValueKey('about-source-code'),
                  icon: LucideIcons.code2,
                  title: strings.get('source_code'),
                  external: true,
                  onTap: () => open(kSourceCodeUrl),
                ),
                LinkRow(
                  key: const ValueKey('about-licenses'),
                  icon: LucideIcons.scrollText,
                  title: material.licensesPageTitle,
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: 'AetherLink',
                  ),
                ),
              ],
            ),
          ),
          Panel(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Theme(
              data: theme.copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                key: const ValueKey('about-technical-details'),
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(bottom: 12),
                title: Text(
                  strings.get('technical_details'),
                  style: theme.textTheme.titleMedium,
                ),
                expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const SelectableText(
                    'IPC API: usque.v1',
                    key: PageStorageKey<String>('app-ipc-api'),
                  ),
                  const SizedBox(height: 10),
                  ReadoutRow(
                    label: strings.get('about_engine_label'),
                    value: Text(
                      'Usque Rust Core (MASQUE / HTTP/3)',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ReadoutRow(
                    label: strings.get('about_license_label'),
                    value: Text(
                      'MIT License',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
          ClearDataPanel(controller: controller),
        ],
      ),
    );
  }
}
