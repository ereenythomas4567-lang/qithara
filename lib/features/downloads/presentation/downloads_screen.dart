import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/app_strings.dart';
import '../../../core/services/download_manager.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/common.dart';
import 'downloads_controller.dart';

/// Independent download manager: active, completed and stopped files,
/// per-file size, total storage, cancel and delete.
class DownloadsScreen extends ConsumerWidget {
  const DownloadsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final L10n l10n = L10n.of(context);
    final DownloadsState state = ref.watch(downloadsControllerProvider);

    return Directionality(
      textDirection: l10n.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.downloads),
          actions: <Widget>[
            if (state.tasks.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.delete_sweep_rounded),
                onPressed: () async {
                  final bool? confirmed = await showDialog<bool>(
                    context: context,
                    builder: (BuildContext _) => AlertDialog(
                      content: Text(
                          l10n.isArabic
                              ? 'حذف جميع الملفات المنز\u0651لة؟'
                              : 'Delete all downloaded files?'),
                      actions: <Widget>[
                        TextButton(
                          onPressed: () => Navigator.of(_).pop(false),
                          child: Text(l10n.isArabic ? 'إلغاء' : 'Cancel'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.of(_).pop(true),
                          child: Text(l10n.isArabic ? 'حذف الكل' : 'Delete all'),
                        ),
                      ],
                    ),
                  );
                  if (confirmed ?? false) {
                    await ref
                        .read(downloadsControllerProvider.notifier)
                        .clearAll();
                  }
                },
              ),
          ],
        ),
        body: state.tasks.isEmpty
            ? EmptyState(message: l10n.emptyDownloads)
            : ListView(
                padding: const EdgeInsets.all(16),
                children: <Widget>[
                  _StorageCard(totalBytes: state.totalBytes),
                  if (state.active.isNotEmpty)
                    _Section(
                        title: l10n.downloading,
                        tasks: state.active,
                        ref: ref,
                        l10n: l10n),
                  if (state.completed.isNotEmpty)
                    _Section(
                        title: l10n.downloaded,
                        tasks: state.completed,
                        ref: ref,
                        l10n: l10n),
                  if (state.stopped.isNotEmpty)
                    _Section(
                        title: l10n.isArabic ? 'متوقفة' : 'Stopped',
                        tasks: state.stopped,
                        ref: ref,
                        l10n: l10n),
                ],
              ),
      ),
    );
  }
}

class _StorageCard extends StatelessWidget {
  const _StorageCard({required this.totalBytes});

  final int totalBytes;

  @override
  Widget build(BuildContext context) {
    final L10n l10n = L10n.of(context);
    return Card(
      child: ListTile(
        leading: const Icon(Icons.storage_rounded),
        title: Text(l10n.storageUsed),
        trailing: Text(
          formatBytes(totalBytes),
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.tasks,
    required this.ref,
    required this.l10n,
  });

  final String title;
  final List<DownloadTask> tasks;
  final WidgetRef ref;
  final L10n l10n;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(
            title,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        ...tasks.map((DownloadTask t) => _DownloadTile(
              task: t,
              ref: ref,
              l10n: l10n,
            )),
      ],
    );
  }
}

class _DownloadTile extends StatelessWidget {
  const _DownloadTile({required this.task, required this.ref, required this.l10n});

  final DownloadTask task;
  final WidgetRef ref;
  final L10n l10n;

  @override
  Widget build(BuildContext context) {
    final bool isActive = task.status == DownloadStatus.downloading;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(
          switch (task.type.name) {
            'audio' => Icons.headphones_rounded,
            'video' => Icons.smart_display_rounded,
            'hazzat_image' => Icons.image_rounded,
            _ => Icons.picture_as_pdf_rounded,
          },
        ),
        title: Text(
          task.mediaId,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: isActive
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  LinearProgressIndicator(value: task.progress),
                  const SizedBox(height: 4),
                  Text(
                    '${(task.progress * 100).toStringAsFixed(0)}% • ${formatBytes(task.sizeBytes)}',
                  ),
                ],
              )
            : Text(
                switch (task.status) {
                  DownloadStatus.completed =>
                    l10n.isArabic ? 'مكتمل • ${formatBytes(task.sizeBytes)}' : 'Completed • ${formatBytes(task.sizeBytes)}',
                  DownloadStatus.failed =>
                    l10n.isArabic ? 'فشل التنزيل' : 'Download failed',
                  DownloadStatus.canceled =>
                    l10n.isArabic ? 'أُلغي' : 'Canceled',
                  _ => task.status.name,
                },
              ),
        trailing: isActive
            ? IconButton(
                icon: const Icon(Icons.close_rounded),
                tooltip: l10n.cancelDownload,
                onPressed: () => ref
                    .read(downloadsControllerProvider.notifier)
                    .cancel(task.mediaId),
              )
            : IconButton(
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: () => ref
                    .read(downloadsControllerProvider.notifier)
                    .remove(task.mediaId),
              ),
      ),
    );
  }
}
