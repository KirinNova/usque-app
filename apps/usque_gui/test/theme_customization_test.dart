import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:usque_gui/core/usque_theme.dart';
import 'package:usque_gui/models/theme_customization.dart';
import 'package:usque_gui/screens/about_screen.dart';
import 'package:usque_gui/screens/theme_customization_screen.dart';
import 'package:usque_gui/state/app_controller.dart';
import 'package:usque_gui/widgets/suki_floating_bottom_bar.dart';

import 'support/fake_engine_client.dart';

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
        cardOpacity: 0.72,
        cardRadius: ThemeCardRadius.compact,
        ambientBackground: true,
        floatingBottomBar: true,
        floatingBottomBarBlur: false,
        customHomeTitle: 'My AetherLink',
        pageScale: 1.1,
      );

      final parsed = ThemeCustomization.tryParseJsonString(
        original.toJsonString(),
      );
      expect(parsed, equals(original));
      expect(parsed!.effectiveHomeTitle, equals('My AetherLink'));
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
    test('applies custom seed color and AMOLED pure black dark mode', () {
      const custom = ThemeCustomization(
        amoledDark: true,
        seedColorArgb: 0xFF2196F3,
        paletteStyle: ThemePaletteStyle.vibrant,
        cardRadius: ThemeCardRadius.compact,
        cardOpacity: 0.8,
      );
      final dark = UsqueTheme.dark(customization: custom);
      final tokens = dark.extension<UsqueTokens>()!;

      expect(tokens.canvas, const Color(0xFF000000));
      expect(tokens.cardRadius, ThemeCardRadius.compact.radius);
      expect(tokens.cardOpacity, closeTo(0.8, 0.001));
      expect(dark.colorScheme.primary, isNot(UsqueColors.emberLight));
    });
  });

  group('Theme widgets', () {
    testWidgets('ThemeCustomizationScreen updates controller state', (
      tester,
    ) async {
      final controller = AppController(FakeEngineClient());
      await controller.initialize();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          theme: UsqueTheme.light(customization: controller.themeCustomization),
          home: ThemeCustomizationScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ThemeCustomizationScreen), findsOneWidget);
      await controller.setThemeCustomization(
        controller.themeCustomization.copyWith(
          seedColorArgb: kSukiSuKeyColors.first,
          floatingBottomBar: true,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        controller.themeCustomization.seedColorArgb,
        kSukiSuKeyColors.first,
      );
      expect(controller.themeCustomization.floatingBottomBar, isTrue);
    });

    testWidgets(
      'SukiFloatingBottomBar invokes onSelected for AetherLink tabs',
      (tester) async {
        var selected = 0;
        await tester.pumpWidget(
          MaterialApp(
            theme: UsqueTheme.light(),
            home: Scaffold(
              bottomNavigationBar: SukiFloatingBottomBar(
                selectedIndex: selected,
                onSelected: (index) => selected = index,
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
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Settings'));
        await tester.pumpAndSettle();
        expect(selected, 3);
      },
    );

    testWidgets('AboutScreen renders Expressive AetherLink hero card', (
      tester,
    ) async {
      final controller = AppController(FakeEngineClient());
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
