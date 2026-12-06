import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/localization/app_strings.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/settings/settings_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/common.dart';
import 'notifications_controller.dart';

/// Notification Center: history, unread markers, mark as read,
/// delete and deep-link navigation to the linked content.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  late Future<List<Map<String, Object?>>> _future;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _future = ref.read(notificationHistoryProvider).all();
  }

  @override
  Widget build(BuildContext context) {
    final L10n l10n = L10n.of(context);
    return Directionality(
      textDirection: l10n.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.notifications),
          actions: <Widget>[
            IconButton(
              icon: const Icon(Icons.done_all_rounded),
              tooltip: l10n.markAllRead,
              onPressed: () async {
                await ref.read(notificationHistoryProvider).markAllRead();
                ref.read(notificationRefreshTickProvider.state).state++;
                setState(_reload);
              },
            ),
          ],
        ),
        body: FutureBuilder<List<Map<String, Object?>>>(
          future: _future,
          builder: (BuildContext _,
              AsyncSnapshot<List<Map<String, Object?>>> snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final List<Map<String, Object?>> items =
                snapshot.data ?? <Map<String, Object?>>[];
            if (items.isEmpty) {
              return EmptyState(message: l10n.emptyNotifications);
            }
            return RefreshIndicator(
              onRefresh: () async => setState(_reload),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                itemBuilder: (BuildContext _, int i) =>
                    _NotificationTile(
                  data: items[i],
                  l10n: l10n,
                  onOpen: () async {
                    final String id = items[i]['id'] as String;
                    await ref.read(notificationHistoryProvider).markRead(id);
                    ref.read(notificationRefreshTickProvider.state).state++;
                    final String? link =
                        items[i]['deep_link'] as String?;
                    if (link != null && mounted) context.go(link);
                  },
                  onDelete: () async {
                    final String id = items[i]['id'] as String;
                    await ref
                        .read(notificationHistoryProvider)
                        .delete(id);
                    ref.read(notificationRefreshTickProvider.state).state++;
                    setState(_reload);
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.data,
    required this.l10n,
    required this.onOpen,
    required this.onDelete,
  });

  final Map<String, Object?> data;
  final L10n l10n;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final bool unread = (data['is_read'] as int? ?? 0) == 0;
    final String title = (data['title_ar'] as String?) ?? '';
    final String body = (data['body_ar'] as String?) ?? '';
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onOpen,
        leading: Icon(
          switch (data['type']) {
            'new_hymns' => Icons.music_note_rounded,
            'new_videos' => Icons.smart_display_rounded,
            'new_hazzat' => Icons.auto_stories_rounded,
            'app_updates' => Icons.system_update_rounded,
            _ => Icons.campaign_rounded,
          },
          color: unread ? AppColors.deepRed : AppColors.textSecondary,
        ),
        title: Text(
          title,
          style: unread
              ? const TextStyle(fontWeight: FontWeight.w700)
              : null,
        ),
        subtitle: body.isEmpty ? null : Text(body, maxLines: 2),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (unread)
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.deepRed,
                  shape: BoxShape.circle,
                ),
              ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, size: 20),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

/// Notification preferences (topics) rendered inside settings.
class NotificationPreferences extends ConsumerWidget {
  const NotificationPreferences({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final L10n l10n = L10n.of(context);
    final SettingsState settings =
        ref.watch(settingsProvider).valueOrNull ?? const SettingsState();

    return Column(
      children: <Widget>[
        SwitchListTile(
          title: Text(l10n.notifications),
          value: settings.notificationsEnabled,
          onChanged: (bool v) => ref
              .read(settingsProvider.notifier)
              .setNotificationsEnabled(v),
        ),
        ...NotificationService.topics.map(
          (String t) => CheckboxListTile(
            title: Text(_topicLabel(t, l10n.isArabic)),
            value: settings.enabledTopics.contains(t),
            onChanged: (_) => ref
                .read(settingsProvider.notifier)
                .toggleTopic(t),
          ),
        ),
      ],
    );
  }

  String _topicLabel(String topic, bool isArabic) {
    final Map<String, List<String>> labels = <String, List<String>>{
      'news': <String>['أخبار قيثارة', 'QITHARA news'],
      'new_hymns': <String>['إضافة ألحان جديدة', 'New hymns'],
      'new_videos': <String>['فيديوهات تعليمية', 'New videos'],
      'new_hazzat': <String>['أوراق هزات', 'New hazzat sheets'],
      'app_updates': <String>['تحديثات التطبيق', 'App updates'],
      'admin_messages': <String>['رسائل إدارية', 'Admin messages'],
    };
    final List<String> pair = labels[topic] ??
        <String>[topic, topic];
    return isArabic ? pair.first : pair.last;
  }
}
