import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/services/download_manager.dart';
import '../../../core/settings/settings_controller.dart';
import '../../../core/utils/formatters.dart';

/// Download settings + storage management (used by the Settings screen and
/// the Downloads screen).
class DownloadSettingsTile extends ConsumerWidget {
  const DownloadSettingsTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final L10n l10n = L10n.of(context);
    final SettingsState settings =
        ref.watch(settingsProvider).valueOrNull ?? const SettingsState();

    return SwitchListTile(
      secondary: const Icon(Icons.wifi_rounded),
      title: Text(
        l10n.isArabic ? 'التنزيل عبر Wi-Fi فقط' : 'Download over Wi-Fi only',
      ),
      value: settings.downloadOverWifiOnly,
      onChanged: (bool v) =>
          ref.read(settingsProvider.notifier).setDownloadOverWifiOnly(v),
    );
  }
}

class StorageManagementTile extends ConsumerStatefulWidget {
  const StorageManagementTile({super.key});

  @override
  ConsumerState<StorageManagementTile> createState() =>
      _StorageManagementTileState();
}

class _StorageManagementTileState
    extends ConsumerState<StorageManagementTile> {
  int _bytes = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final int bytes = await ref.read(downloadManagerProvider).totalStorageBytes();
    if (mounted) setState(() => _bytes = bytes);
  }

  @override
  Widget build(BuildContext context) {
    final L10n l10n = L10n.of(context);
    return ListTile(
      leading: const Icon(Icons.storage_rounded),
      title: Text(l10n.storageUsed),
      subtitle: Text(formatBytes(_bytes)),
      trailing: TextButton(
        onPressed: _bytes == 0
            ? null
            : () async {
                final bool? confirmed = await showDialog<bool>(
                  context: context,
                  builder: (BuildContext _) => AlertDialog(
                    content: Text(
                      l10n.isArabic
                          ? 'حذف جميع الملفات المنزّلة؟'
                          : 'Delete all downloaded files?',
                    ),
                    actions: <Widget>[
                      TextButton(
                        onPressed: () => Navigator.of(_).pop(false),
                        child: Text(l10n.isArabic ? 'إلغاء' : 'Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.of(_).pop(true),
                        child: Text(l10n.isArabic ? 'حذف' : 'Delete'),
                      ),
                    ],
                  ),
                );
                if (confirmed ?? false) {
                  await ref.read(downloadManagerProvider).clearAll();
                  await _load();
                }
              },
        child: Text(l10n.isArabic ? 'إخلاء' : 'Clear'),
      ),
    );
  }
}
