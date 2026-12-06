import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_strings.dart';
import '../../../core/settings/settings_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/common.dart';

/// Profile: settings entry, saved content, downloads, history.
/// Sign-in is optional; the profile works fully without an account
/// until a real account backend is configured.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final L10n l10n = L10n.of(context);
    final SettingsState settings =
        ref.watch(settingsProvider).valueOrNull ?? const SettingsState();

    return Directionality(
      textDirection: l10n.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.profile)),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            Card(
              child: ListTile(
                leading: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.burgundy,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.person_rounded, color: Colors.white),
                ),
                title: Text(l10n.welcome),
                subtitle: Text(
                  l10n.isArabic
                      ? 'التسجيل اختياري — يعمل التطبيق بالكامل بدون حساب.'
                      : 'Sign-in is optional — the app works fully without an account.',
                ),
              ),
            ),
            const SizedBox(height: 16),
            _Tile(icon: Icons.favorite_rounded, label: l10n.favorites,
                onTap: () => context.go('/favorites')),
            _Tile(icon: Icons.download_rounded, label: l10n.downloads,
                onTap: () => context.go('/downloads')),
            _Tile(icon: Icons.history_rounded, label: l10n.history,
                onTap: () => context.go('/profile')),
            _Tile(icon: Icons.notifications_outlined, label: l10n.notifications,
                onTap: () => context.go('/notifications')),
            _Tile(icon: Icons.settings_outlined, label: l10n.settings,
                onTap: () => context.go('/settings')),
            _Tile(icon: Icons.info_outline_rounded, label: l10n.aboutQithara,
                onTap: () => context.go('/about')),
            const SizedBox(height: 8),
            Card(
              child: SwitchListTile(
                title: Text(l10n.themeDark),
                secondary: Icon(
                  settings.themeMode == ThemeMode.dark
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
                ),
                value: settings.themeMode == ThemeMode.dark,
                onChanged: (bool dark) => ref
                    .read(settingsProvider.notifier)
                    .setThemeMode(
                        dark ? ThemeMode.dark : ThemeMode.light),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: AppColors.burgundy),
        title: Text(label),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    );
  }
}
