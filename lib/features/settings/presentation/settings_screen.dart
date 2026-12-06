import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/config/app_config.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/settings/settings_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../notifications/presentation/notifications_screen.dart'
    show NotificationPreferences;
import 'downloads_prefs.dart' show StorageManagementTile;

/// Settings: language, theme, notifications, downloads, storage,
/// about, privacy, terms, contact.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final L10n l10n = L10n.of(context);
    final SettingsState settings =
        ref.watch(settingsProvider).valueOrNull ?? const SettingsState();

    return Directionality(
      textDirection: l10n.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.settings)),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            _SectionTitle(l10n.language),
            Card(
              child: Column(
                children: <Widget>[
                  RadioListTile<String>(
                    title: const Text('العربية'),
                    value: 'ar',
                    groupValue: settings.locale.languageCode,
                    onChanged: (String? v) => ref
                        .read(settingsProvider.notifier)
                        .setLocale(const Locale('ar')),
                  ),
                  RadioListTile<String>(
                    title: const Text('English'),
                    value: 'en',
                    groupValue: settings.locale.languageCode,
                    onChanged: (String? v) => ref
                        .read(settingsProvider.notifier)
                        .setLocale(const Locale('en')),
                  ),
                ],
              ),
            ),
            _SectionTitle(l10n.theme),
            Card(
              child: SegmentedButton<ThemeMode>(
                segments: <ButtonSegment<ThemeMode>>[
                  ButtonSegment<ThemeMode>(
                      value: ThemeMode.light,
                      label: Text(l10n.themeLight),
                      icon: const Icon(Icons.light_mode_outlined)),
                  ButtonSegment<ThemeMode>(
                      value: ThemeMode.dark,
                      label: Text(l10n.themeDark),
                      icon: const Icon(Icons.dark_mode_outlined)),
                  ButtonSegment<ThemeMode>(
                      value: ThemeMode.system,
                      label: Text(l10n.themeSystem),
                      icon: const Icon(Icons.settings_suggest_outlined)),
                ],
                selected: <ThemeMode>{settings.themeMode},
                onSelectionChanged: (Set<ThemeMode> s) => ref
                    .read(settingsProvider.notifier)
                    .setThemeMode(s.first),
              ),
            ),
            _SectionTitle(l10n.notificationPrefs),
            const Card(child: NotificationPreferences()),
            _SectionTitle(l10n.downloads),
            const Card(child: StorageManagementTile()),
            _SectionTitle(l10n.aboutQithara),
            Card(
              child: Column(
                children: <Widget>[
                  ListTile(
                    leading: const Icon(Icons.info_outline_rounded),
                    title: Text(l10n.aboutQithara),
                    onTap: () => context.go('/about'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: Text(l10n.privacyPolicy),
                    onTap: () => context.go('/legal/privacy'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.description_outlined),
                    title: Text(l10n.terms),
                    onTap: () => context.go('/legal/terms'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.mail_outline_rounded),
                    title: Text(l10n.contactUs),
                    onTap: () => context.go('/legal/contact'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.dns_outlined),
                    title: Text(
                      l10n.isArabic ? 'الخادم' : 'Server',
                    ),
                    subtitle: Text(
                      AppConfig.hasApi
                          ? AppConfig.apiBaseUrl
                          : (l10n.isArabic
                              ? 'غير مُعد — يعمل التطبيق دون إنترنت'
                              : 'Not configured — offline mode'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                'QITHARA • v1.0.0 • ${AppConfig.flavor}',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Text(
        title,
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}
