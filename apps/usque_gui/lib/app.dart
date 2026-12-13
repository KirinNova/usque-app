import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/app_strings.dart';
import 'core/usque_theme.dart';
import 'models/app_models.dart';
import 'models/theme_customization.dart';
import 'screens/onboarding_screen.dart';
import 'screens/shell_screen.dart';
import 'services/engine_client.dart';
import 'services/engine_client_factory.dart';
import 'services/gui_startup_observation.dart';
import 'services/platform_shell_bridge.dart';
import 'services/update_downloader.dart';
import 'state/app_controller.dart';
import 'state/window_frame.dart';
import 'widgets/controller_selector.dart';
import 'widgets/setup_handoff.dart';
import 'widgets/theme_image_crop_dialog.dart';
import 'widgets/tv_input_scope.dart';
import 'widgets/window_titlebar.dart';

typedef _BootstrapView = ({
  bool initialized,
  bool onboardingComplete,
  ThemePreference theme,
  ThemeCustomization themeCustomization,
  LocalePreference locale,
  String catalogId,
  bool onboardingBusy,
  String? onboardingError,
  String? startupError,
  bool uiVisible,
});

class UsqueBootstrap extends StatefulWidget {
  const UsqueBootstrap({
    super.key,
    this.engine,
    this.updateDownloader,
    this.builder,
  });

  final EngineClient? engine;
  final UpdateDownloader? updateDownloader;
  final TransitionBuilder? builder;

  @override
  State<UsqueBootstrap> createState() => _UsqueBootstrapState();
}

class _UsqueBootstrapState extends State<UsqueBootstrap>
    with WidgetsBindingObserver {
  late final AppController controller;
  late final PlatformShellBridge shellBridge;

  @override
  void initState() {
    super.initState();
    controller = AppController(
      widget.engine ?? createDefaultEngineClient(),
      updateDownloader: widget.updateDownloader,
    );
    controller.noteSystemLocale(
      WidgetsBinding.instance.platformDispatcher.locale,
    );
    if (defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      // The native visibility query also covers an initially hidden --background
      // launch, before Flutter has received any window lifecycle transition.
      controller.setUiVisible(false);
    }
    WidgetsBinding.instance.addObserver(this);
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (lifecycle != null) didChangeAppLifecycleState(lifecycle);
    shellBridge = PlatformShellBridge(controller);
    if (defaultTargetPlatform == TargetPlatform.linux ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        GuiStartupObservation.instance.mark(2);
        controller.initialize();
      });
    } else {
      controller.initialize();
    }
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    controller.noteSystemLocale(
      locales?.firstOrNull ?? WidgetsBinding.instance.platformDispatcher.locale,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Desktop tray sessions keep observing while their window is hidden.
    if (defaultTargetPlatform != TargetPlatform.android) return;
    switch (state) {
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        controller.setObservationVisible(false);
      case AppLifecycleState.resumed:
        controller.setObservationVisible(true);
      case AppLifecycleState.inactive:
        // Focus loss (including permission dialogs) can leave the UI visible.
        break;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    shellBridge.dispose();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TvInputHost(
      child: ControllerSelector<_BootstrapView>(
        controller: controller,
        observeWhenHidden: true,
        selector: (controller) => (
          initialized: controller.initialized,
          startupError: controller.startupError,
          onboardingComplete: controller.onboardingComplete,
          theme: controller.themePreference,
          themeCustomization: controller.themeCustomization,
          locale: controller.localePreference,
          catalogId: controller.strings.catalogId,
          onboardingBusy: controller.onboardingComplete
              ? false
              : controller.busy,
          onboardingError: controller.onboardingComplete
              ? null
              : controller.lastError,
          uiVisible: controller.uiVisible,
        ),
        builder: (context, view) {
          final themeMode = switch (view.theme) {
            ThemePreference.system => ThemeMode.system,
            ThemePreference.light => ThemeMode.light,
            ThemePreference.dark => ThemeMode.dark,
          };
          final locale = view.locale == LocalePreference.system
              ? null
              : AppStrings(view.locale).locale;
          final customization = view.themeCustomization;
          return MaterialApp(
            title: 'AetherLink',
            debugShowCheckedModeBanner: false,
            theme: UsqueTheme.light(customization: customization),
            darkTheme: UsqueTheme.dark(customization: customization),
            themeMode: themeMode,
            locale: locale,
            localeListResolutionCallback: (locales, _) => AppStrings(
              view.locale,
              systemLocale: locales?.firstOrNull,
            ).locale,
            supportedLocales: const <Locale>[
              Locale('en'),
              Locale('zh', 'CN'),
              Locale('zh', 'HK'),
              Locale('zh', 'TW'),
              Locale('ja'),
              Locale('ko'),
              Locale('es'),
              Locale('pt', 'BR'),
              Locale('fr'),
              Locale('nl'),
              Locale('tr'),
              Locale('ru'),
              Locale('fa'),
              Locale('ar'),
              Locale('de'),
              Locale('id'),
              Locale('it'),
              Locale('pl'),
              Locale('th'),
              Locale('uk'),
              Locale('vi'),
            ],
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            builder: (context, child) {
              Widget content = WindowFrame.instance.enabled
                  ? _WindowChrome(
                      controller: controller,
                      child: child ?? const SizedBox.shrink(),
                    )
                  : child ?? const SizedBox.shrink();
              if (customization.hasBackgroundImage ||
                  customization.ambientBackground) {
                final scheme = Theme.of(context).colorScheme;
                final tokens = UsqueTokens.of(context);
                final isDark = scheme.brightness == Brightness.dark;
                content = Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    if (customization.hasBackgroundImage)
                      ColoredBox(color: tokens.canvas),
                    if (customization.hasBackgroundImage)
                      IgnorePointer(
                        child: CroppedThemeImage(
                          path: customization.backgroundImagePath,
                          cropX: customization.backgroundCropX,
                          cropY: customization.backgroundCropY,
                          cropScale: customization.backgroundCropScale,
                          quarterTurns: customization.backgroundQuarterTurns,
                          blur: customization.backgroundBlur,
                          dim: customization.backgroundDim,
                          cacheWidth: 1440,
                        ),
                      ),
                    content,
                    if (customization.ambientBackground)
                      IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              center: const Alignment(-0.85, -0.9),
                              radius: 1.35,
                              colors: <Color>[
                                scheme.primary.withValues(
                                  alpha: isDark ? 0.11 : 0.08,
                                ),
                                scheme.tertiary.withValues(
                                  alpha: isDark ? 0.05 : 0.04,
                                ),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              }
              if ((customization.pageScale - 1.0).abs() > 0.001) {
                final media = MediaQuery.of(context);
                content = MediaQuery(
                  data: media.copyWith(
                    textScaler: TextScaler.linear(
                      media.textScaler.scale(1.0) * customization.pageScale,
                    ),
                  ),
                  child: content,
                );
              }
              return TickerMode(
                enabled: view.uiVisible,
                child: widget.builder?.call(context, content) ?? content,
              );
            },
            home: !view.initialized
                ? _LoadingScreen(
                    controller: controller,
                    error: view.startupError,
                  )
                : SetupHandoff(
                    complete: view.onboardingComplete,
                    setup: (exit) =>
                        OnboardingScreen(controller: controller, exit: exit),
                    shell: ShellScreen(controller: controller),
                  ),
          );
        },
      ),
    );
  }
}

typedef _ChromeView = ({ConnectionPhase phase, LocalePreference locale});

/// Wraps every route in the Flutter-drawn desktop caption.
class _WindowChrome extends StatelessWidget {
  const _WindowChrome({required this.controller, required this.child});

  final AppController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ControllerSelector<_ChromeView>(
      controller: controller,
      selector: (controller) => (
        phase: controller.snapshot.phase,
        locale: controller.localePreference,
      ),
      builder: (context, view) => WindowFrameScaffold(
        strings: controller.strings,
        phase: view.phase,
        child: child,
      ),
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen({required this.controller, this.error});
  final AppController controller;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: error != null
            ? Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(error!, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: controller.initialize,
                      child: Text(controller.strings.get('retry')),
                    ),
                  ],
                ),
              )
            : Semantics(
                label: controller.strings.get('app_loading'),
                child: const SizedBox(
                  width: 34,
                  height: 34,
                  child: CircularProgressIndicator(strokeWidth: 3),
                ),
              ),
      ),
    );
  }
}
