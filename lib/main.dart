import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoApp;
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_ui/shadcn_ui.dart' show ShadApp;
import 'package:vossken_core/vossken_core.dart';

import 'config/dependencies.dart';
import 'data/repositories/settings/settings_repository.dart';
import 'data/services/window_service.dart';
import 'domain/models/settings/app_theme_mode.dart';
import 'l10n/l10n.dart';
import 'routing/router.dart';
import 'ui/auto_lock/view_models/auto_lock_viewmodel.dart';
import 'ui/auto_lock/widgets/auto_lock_listener.dart';
import 'ui/core/themes/android_theme.dart';
import 'ui/core/themes/desktop_theme.dart';
import 'ui/core/themes/fonts.dart';
import 'ui/core/themes/ios_theme.dart';
import 'ui/core/ui/android/error_snack_bar_android.dart';
import 'ui/core/ui/desktop/error_toast_desktop.dart';
import 'ui/core/ui/ios/error_dialog_ios.dart';
import 'ui/core/ui/ios/keyboard_inset_guard_ios.dart';
import 'ui/core/ui/unfocus_on_tap_outside.dart';
import 'ui/import_foreign/view_models/import_offer_viewmodel.dart';
import 'ui/import_foreign/widgets/import_offer_listener.dart';
import 'ui/sync/view_models/sync_listener_viewmodel.dart';
import 'ui/sync/widgets/sync_listener.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  VosskenFonts.registerLicense();
  final core = await FfiVosskenCore.load();
  runApp(
    MultiProvider(
      providers: providersLocal(core: core),
      child: const MainApp(),
    ),
  );
}

/// Uses a [CupertinoApp] on iOS, a [ShadApp] on desktop and a [MaterialApp]
/// everywhere else.
class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  static const _window = WindowService();

  late final _router = router(context.read());
  AppThemeMode? _themeMode;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final themeMode = Provider.of<SettingsRepository>(
      context,
    ).settings.themeMode;
    if (themeMode == _themeMode) return;
    _themeMode = themeMode;
    unawaited(_window.setThemeMode(themeMode));
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = switch (_themeMode!) {
      AppThemeMode.system => ThemeMode.system,
      AppThemeMode.light => ThemeMode.light,
      AppThemeMode.dark => ThemeMode.dark,
    };
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return CupertinoApp.router(
          onGenerateTitle: (context) => context.l10n.appTitle,
          localizationsDelegates: localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          debugShowCheckedModeBanner: false,
          theme: IosTheme.data.copyWith(
            // Null follows the device.
            brightness: switch (themeMode) {
              ThemeMode.system => null,
              ThemeMode.light => Brightness.light,
              ThemeMode.dark => Brightness.dark,
            },
          ),
          routerConfig: _router,
          builder: (context, child) =>
              KeyboardInsetGuardIos(child: _builder(context, child)),
        );
      case TargetPlatform.macOS ||
          TargetPlatform.linux ||
          TargetPlatform.windows:
        return ShadApp.router(
          onGenerateTitle: (context) => context.l10n.appTitle,
          localizationsDelegates: localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: DesktopTheme.light,
          darkTheme: DesktopTheme.dark,
          themeMode: themeMode,
          materialThemeBuilder: DesktopTheme.material,
          routerConfig: _router,
          builder: _builder,
        );
      case TargetPlatform.android || TargetPlatform.fuchsia:
        return MaterialApp.router(
          onGenerateTitle: (context) => context.l10n.appTitle,
          localizationsDelegates: localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          debugShowCheckedModeBanner: false,
          theme: AndroidTheme.light,
          darkTheme: AndroidTheme.dark,
          themeMode: themeMode,
          routerConfig: _router,
          builder: _builder,
        );
    }
  }

  Widget _builder(BuildContext context, Widget? child) => MultiProvider(
    providers: [
      ChangeNotifierProvider(
        create: (context) => AutoLockViewModel(
          sessionRepository: context.read(),
          autoLockRepository: context.read(),
        ),
      ),
      ChangeNotifierProvider(
        create: (context) => SyncListenerViewModel(
          syncRepository: context.read(),
          serverLinkRepository: context.read(),
          sessionRepository: context.read(),
        ),
      ),
      ChangeNotifierProvider(
        create: (context) => ImportOfferViewModel(
          importForeignRepository: context.read(),
          sessionRepository: context.read(),
          autoLockRepository: context.read(),
        ),
      ),
    ],
    builder: (context, child) => AutoLockListener(
      viewModel: context.read(),
      child: SyncListener(
        viewModel: context.read(),
        router: _router,
        onError: _onError,
        child: ImportOfferListener(
          viewModel: context.read(),
          router: _router,
          onError: _onError,
          child: UnfocusOnTapOutside(child: child!),
        ),
      ),
    ),
    child: child,
  );

  static void _onError(BuildContext context, Exception error) =>
      switch (defaultTargetPlatform) {
        TargetPlatform.iOS => showErrorIos(context, error),
        TargetPlatform.android ||
        TargetPlatform.fuchsia => showErrorAndroid(context, error),
        _ => showErrorDesktop(context, error),
      };

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }
}
