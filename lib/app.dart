import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/router/app_router.dart';
import 'core/settings/settings_controller.dart';
import 'core/theme/app_theme.dart';
import 'shared/widgets/common.dart';

/// Root widget: themes, AR/EN locales with RTL support, the router,
/// and the global offline indicator + auto-refresh-on-reconnect.
class QitharaApp extends ConsumerWidget {
  const QitharaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GoRouter router = ref.watch(routerProvider);
    final SettingsState? settings =
        ref.watch(settingsProvider).valueOrNull;

    return MaterialApp.router(
      title: 'QITHARA - قيثارة',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings?.themeMode ?? ThemeMode.system,
      locale: settings?.locale ?? const Locale('ar'),
      supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
      builder: (BuildContext context, Widget? child) =>
          ConnectivityBanner(child: child ?? const SizedBox.shrink()),
    );
  }
}
