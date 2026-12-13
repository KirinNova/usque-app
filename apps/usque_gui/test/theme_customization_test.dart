import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:usque/core/usque_theme.dart';
import 'package:usque/models/theme_customization.dart';
import 'package:usque/screens/about_screen.dart';
import 'package:usque/screens/theme_customization_screen.dart';
import 'package:usque/state/app_controller.dart';
import 'package:usque/widgets/suki_floating_bottom_bar.dart';

import 'ui_workflow_test.dart' show WorkflowEngine;

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('ThemeCustomization model', () {
    test('serializes and deserializes all fields cleanly', () {
      const original = ThemeCustomization(
        amoledDark: true,
        seedColorArgb: 0xFF2196F3,
        paletteStyle: ThemePaletteStyle.expressive,
        cardOpacity: 0.35,
        cardRadius: ThemeCardRadius.compact,
        borderlessCards: true,
        ambientBackground: true,
        backgroundImagePath: '/tmp/wallpaper.png',
        backgroundCropX: -0.25,
        backgroundCropY: 0.4,
        backgroundCropScale: 1.6,
        backgroundBlur: 0.45,
        backgroundDim: 0.35,
        homeCardImagePath: '/tmp/card.jpg',
        homeCardCropX: 0.15,
        homeCardCropY: -0.3,
        homeCardCropScale: 1.4,
        customIconImagePath: '/tmp/icon.png',
        customIconCropX: 0.2,
        customIconCropY: -0.1,
        customIconCropScale: 1.5,
        customIconQuarterTurns: 1,
        floatingBottomBar: true,
        floatingBottomBarBlur: false,
        navigationBadge: false,
        showHomeHeroDecoration: false,
        customHomeTitle: 'My AetherLink',
        pageScale: 1.1,
      );

      final parsed = ThemeCustomization.tryParseJsonString(
        original.toJsonString(),
      );
      expect(parsed, equals(original));
      expect(parsed!.effectiveHomeTitle, equals('My AetherLink'));
      expect(parsed.hasBackgroundImage, isTrue);
      expect(parsed.hasHomeCardImage, isTrue);
      expect(parsed.hasCustomIcon, isTrue);
    });

    test('parses HEX color strings and rejects invalid input', () {
      expect(ThemeCustomization.parseHexColor('#2196F3'), 0xFF2196F3);
      expect(ThemeCustomization.parseHexColor('2196f3'), 0xFF2196F3);
      expect(ThemeCustomization.parseHexColor('0xFF009688'), 0xFF009688);
      expect(ThemeCustomization.parseHexColor('not-a-color'), isNull);
      expect(ThemeCustomization.formatHexColor(0xFF2196F3), '#2196F3');
    });

    test('contains all 15 SukiSU-Nova preset key colors', () {
      expect(kSukiSuKeyColors, hasLength(15));
    });
  });

  group('UsqueTheme customization', () {
    test(
      'applies custom seed color, AMOLED pure black, and background flags',
      () {
        const custom = ThemeCustomization(
          amoledDark: true,
          seedColorArgb: 0xFF2196F3,
          paletteStyle: ThemePaletteStyle.vibrant,
          cardRadius: ThemeCardRadius.compact,
          cardOpacity: 0.65,
          borderlessCards: true,
          backgroundImagePath: '/tmp/bg.jpg',
        );
        final dark = UsqueTheme.dark(customization: custom);
        final tokens = dark.extension<UsqueTokens>()!;

        expect(tokens.canvas, const Color(0xFF000000));
        expect(tokens.cardRadius, ThemeCardRadius.compact.radius);
        expect(tokens.cardOpacity, closeTo(0.65, 0.001));
        expect(tokens.borderlessCards, isTrue);
        expect(tokens.hasCustomBackground, isTrue);
        expect(dark.scaffoldBackgroundColor, Colors.transparent);
        expect(dark.colorScheme.primary, isNot(UsqueColors.emberLight));
      },
    );
  });

  group('Theme widgets', () {
    testWidgets(
      'ThemeCustomizationScreen renders preview, 2x4 grid, and updates state',
      (tester) async {
        final controller = AppController(WorkflowEngine());
        await controller.initialize();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          MaterialApp(
            theme: UsqueTheme.light(
              customization: controller.themeCustomization,
            ),
            home: ThemeCustomizationScreen(controller: controller),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ThemeCustomizationScreen), findsOneWidget);
        expect(
          find.byKey(const ValueKey('theme-preview-card')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('theme-category-grid')),
          findsOneWidget,
        );

        await controller.setThemeCustomization(
          controller.themeCustomization.copyWith(
            seedColorArgb: kSukiSuKeyColors.first,
            floatingBottomBar: true,
            backgroundBlur: 0.5,
          ),
        );
        await tester.pumpAndSettle();
        expect(
          controller.themeCustomization.seedColorArgb,
          kSukiSuKeyColors.first,
        );
        expect(controller.themeCustomization.floatingBottomBar, isTrue);
        expect(
          controller.themeCustomization.backgroundBlur,
          closeTo(0.5, 0.01),
        );
      },
    );

    testWidgets(
      'SukiFloatingBottomBar expands active tab label and switches tabs',
      (tester) async {
        var selected = 0;
        await tester.pumpWidget(
          MaterialApp(
            theme: UsqueTheme.light(),
            home: Scaffold(
              bottomNavigationBar: StatefulBuilder(
                builder: (context, setState) => SukiFloatingBottomBar(
                  selectedIndex: selected,
                  onSelected: (index) => setState(() => selected = index),
                  items: const <SukiBottomBarItem>[
                    SukiBottomBarItem(
                      icon: Icons.home_outlined,
                      label: 'Home',
                      tooltip: 'Home',
                    ),
                    SukiBottomBarItem(
                      icon: Icons.layers_outlined,
                      label: 'Profiles',
                      tooltip: 'Profiles',
                      badgeCount: 2,
                    ),
                    SukiBottomBarItem(
                      icon: Icons.hub_outlined,
                      label: 'Proxy',
                      tooltip: 'Proxy',
                    ),
                    SukiBottomBarItem(
                      icon: Icons.settings_outlined,
                      label: 'Settings',
                      tooltip: 'Settings',
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Only the active tab displays its text label (matching SukiSU-Nova).
        expect(find.text('Home'), findsOneWidget);
        expect(find.text('Settings'), findsNothing);

        await tester.tap(find.byTooltip('Settings'));
        await tester.pumpAndSettle();
        expect(selected, 3);
        expect(find.text('Settings'), findsOneWidget);
        expect(find.text('Home'), findsNothing);
      },
    );

    testWidgets('AboutScreen renders Expressive AetherLink hero card', (
      tester,
    ) async {
      final controller = AppController(WorkflowEngine());
      await controller.initialize();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: UsqueTheme.light(),
          home: AboutScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('about-hero-card')), findsOneWidget);
      expect(find.text('AetherLink'), findsWidgets);
    });
  });
}
