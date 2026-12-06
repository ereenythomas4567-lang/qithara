import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/download_manager.dart';

/// Backing state for the downloads screen: live tasks, totals and actions.
class DownloadsState {
  const DownloadsState({
    this.tasks = const <DownloadTask>[],
    this.totalBytes = 0,
  });

  final List<DownloadTask> tasks;
  final int totalBytes;

  List<DownloadTask> get active => tasks
      .where((DownloadTask t) =>
          t.status == DownloadStatus.downloading ||
          t.status == DownloadStatus.queued)
      .toList();

  List<DownloadTask> get completed => tasks
      .where((DownloadTask t) => t.status == DownloadStatus.completed)
      .toList();

  List<DownloadTask> get stopped => tasks
      .where((DownloadTask t) =>
          t.status == DownloadStatus.failed ||
          t.status == DownloadStatus.canceled ||
          t.status == DownloadStatus.paused)
      .toList();
}

class DownloadsController extends StateNotifier<DownloadsState> {
  DownloadsController(this._ref) : super(const DownloadsState()) {
    _sub = _ref.read(downloadManagerProvider).updates.listen((DownloadTask _) {
      refresh();
    });
    refresh();
  }

  final Ref _ref;
  StreamSubscription<DownloadTask>? _sub;

  Future<void> refresh() async {
    final DownloadManager manager = _ref.read(downloadManagerProvider);
    final List<DownloadTask> tasks = await manager.allTasks();
    final int total = await manager.totalStorageBytes();
    state = DownloadsState(tasks: tasks, totalBytes: total);
  }

  Future<void> cancel(String mediaId) async {
    await _ref.read(downloadManagerProvider).cancel(mediaId);
    await refresh();
  }

  Future<void> remove(String mediaId) async {
    await _ref.read(downloadManagerProvider).remove(mediaId);
    await refresh();
  }

  Future<void> clearAll() async {
    await _ref.read(downloadManagerProvider).clearAll();
    await refresh();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

final StateNotifierProvider<DownloadsController, DownloadsState>
    downloadsControllerProvider =
    StateNotifierProvider<DownloadsController, DownloadsState>(
        (ref) => DownloadsController(ref));
