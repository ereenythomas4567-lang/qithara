import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../../features/hymns/domain/entities/hymn.dart';
import '../db/app_database.dart';
import '../di/providers.dart';
import '../error/app_exception.dart';

enum DownloadStatus { queued, downloading, paused, completed, failed, canceled }

class DownloadTask {
  const DownloadTask({
    required this.mediaId,
    required this.hymnId,
    required this.type,
    required this.remoteUrl,
    required this.localPath,
    this.sizeBytes = 0,
    this.progress = 0,
    this.status = DownloadStatus.queued,
  });

  final String mediaId;
  final String hymnId;
  final MediaType type;
  final String remoteUrl;
  final String localPath;
  final int sizeBytes;
  final double progress;
  final DownloadStatus status;

  DownloadTask copyWith({
    int? sizeBytes,
    double? progress,
    DownloadStatus? status,
    String? localPath,
  }) =>
      DownloadTask(
        mediaId: mediaId,
        hymnId: hymnId,
        type: type,
        remoteUrl: remoteUrl,
        localPath: localPath ?? this.localPath,
        sizeBytes: sizeBytes ?? this.sizeBytes,
        progress: progress ?? this.progress,
        status: status ?? this.status,
      );
}

/// Central download manager with progress, cancel, pause, delete and
/// persistence in SQLite. Files live in <app docs>/downloads/<mediaId><ext>.
class DownloadManager {
  DownloadManager(this._ref);

  final Ref _ref;

  final Map<String, CancelToken> _cancelTokens = <String, CancelToken>{};
  final Map<String, DownloadTask> _tasks = <String, DownloadTask>{};

  final StreamController<DownloadTask> _updates =
      StreamController<DownloadTask>.broadcast();

  /// Emits every task state change (for the downloads screen and players).
  Stream<DownloadTask> get updates => _updates.stream;

  Future<Database> get _db => _ref.read(databaseProvider);

  List<DownloadTask> get activeTasks =>
      _tasks.values.where((DownloadTask t) => !t.status.isTerminal).toList();

  static Future<String> downloadsDir() async {
    final Directory docs = await getApplicationDocumentsDirectory();
    final Directory dir = Directory(p.join(docs.path, 'downloads'));
    if (!dir.existsSync()) dir.createSync(recursive: true);
    return dir.path;
  }

  Future<bool> isDownloaded(String mediaId) async {
    final Database db = await _db;
    final List<Map<String, Object?>> rows = await db.query('downloads',
        where: 'media_id = ? AND status = ?',
        whereArgs: <Object>[mediaId, 'completed'],
        limit: 1);
    return rows.isNotEmpty && File((rows.first['local_path'] as String)).existsSync();
  }

  Future<String?> localPathFor(String mediaId) async {
    final Database db = await _db;
    final List<Map<String, Object?>> rows = await db.query('downloads',
        columns: <String>['local_path'],
        where: 'media_id = ? AND status = ?',
        whereArgs: <Object>[mediaId, 'completed'],
        limit: 1);
    if (rows.isEmpty) return null;
    final String path = rows.first['local_path'] as String;
    return File(path).existsSync() ? path : null;
  }

  Future<List<DownloadTask>> allTasks() async {
    final Database db = await _db;
    final List<Map<String, Object?>> rows = await db.query('downloads',
        orderBy: 'updated_at DESC');
    return rows.map(_fromRow).toList();
  }

  Future<int> totalStorageBytes() async {
    final Database db = await _db;
    final result = await db.rawQuery(
        'SELECT SUM(size_bytes) AS total FROM downloads WHERE status = ?',
        <Object>['completed']);
    return (result.first['total'] as int?) ?? 0;
  }

  /// Starts (or resumes) a download for [asset].
  Future<void> enqueue(MediaAsset asset, {String? overrideUrl}) async {
    if (_tasks[asset.id]?.status == DownloadStatus.downloading) return;

    final String dir = await downloadsDir();
    final String ext = _extensionFor(asset);
    final String localPath = p.join(dir, '${asset.id}$ext');

    final DownloadTask task = DownloadTask(
      mediaId: asset.id,
      hymnId: asset.hymnId,
      type: asset.type,
      remoteUrl: overrideUrl ?? asset.url,
      localPath: localPath,
      status: DownloadStatus.downloading,
    );
    _tasks[asset.id] = task;
    _emit(task);
    await _persist(task);

    final CancelToken token = CancelToken();
    _cancelTokens[asset.id] = token;

    try {
      await _dio.download<List<int>>(
        task.remoteUrl,
        localPath,
        cancelToken: token,
        onReceiveProgress: (int received, int? total) {
          final DownloadTask t = _tasks[asset.id];
          if (t == null) return;
          final DownloadTask updated = t.copyWith(
            progress: total != null && total > 0 ? received / total : 0,
            sizeBytes: total ?? received,
          );
          _tasks[asset.id] = updated;
          _emit(updated);
        },
      );
      final int size = await File(localPath).length();
      final DownloadTask done = (_tasks[asset.id] ?? task).copyWith(
        status: DownloadStatus.completed,
        progress: 1,
        sizeBytes: size,
      );
      _tasks[asset.id] = done;
      _emit(done);
      await _persist(done);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        final DownloadTask canceled =
            (_tasks[asset.id] ?? task).copyWith(status: DownloadStatus.canceled);
        _tasks[asset.id] = canceled;
        _emit(canceled);
        await _persist(canceled);
      } else {
        await _fail(task, const NetworkException());
      }
    } on Exception {
      await _fail(task, const NetworkException('Download failed.'));
    } finally {
      _cancelTokens.remove(asset.id);
    }
  }

  Future<void> cancel(String mediaId) async {
    _cancelTokens[mediaId]?.cancel();
  }

  Future<void> remove(String mediaId) async {
    final Database db = await _db;
    final List<Map<String, Object?>> rows = await db.query('downloads',
        where: 'media_id = ?', whereArgs: <Object>[mediaId], limit: 1);
    if (rows.isNotEmpty) {
      final File file = File(rows.first['local_path'] as String);
      if (file.existsSync()) file.deleteSync();
    }
    await db.delete('downloads', where: 'media_id = ?',
        whereArgs: <Object>[mediaId]);
    _tasks.remove(mediaId);
  }

  Future<void> clearAll() async {
    final Database db = await _db;
    final List<Map<String, Object?>> rows = await db.query('downloads');
    for (final Map<String, Object?> row in rows) {
      final File file = File(row['local_path'] as String);
      if (file.existsSync()) file.deleteSync();
    }
    await db.delete('downloads');
    _tasks.clear();
  }

  Future<void> _fail(DownloadTask task, AppException reason) async {
    final DownloadTask failed = (_tasks[task.mediaId] ?? task)
        .copyWith(status: DownloadStatus.failed);
    _tasks[task.mediaId] = failed;
    _emit(failed);
    await _persist(failed);
  }

  void _emit(DownloadTask task) => _updates.add(task);

  Future<void> _persist(DownloadTask t) async {
    final Database db = await _db;
    await db.insert(
      'downloads',
      <String, Object?>{
        'media_id': t.mediaId,
        'hymn_id': t.hymnId,
        'type': t.type.name,
        'remote_url': t.remoteUrl,
        'local_path': t.localPath,
        'size_bytes': t.sizeBytes,
        'progress': t.progress,
        'status': t.status.name,
        'created_at': DateTime.now().toUtc().toIso8601String(),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  DownloadTask _fromRow(Map<String, Object?> row) => DownloadTask(
        mediaId: row['media_id'] as String,
        hymnId: row['hymn_id'] as String,
        type: MediaType.values.firstWhere(
          (MediaType t) => t.name == row['type'],
          orElse: () => MediaType.audio,
        ),
        remoteUrl: row['remote_url'] as String,
        localPath: row['local_path'] as String,
        sizeBytes: row['size_bytes'] as int? ?? 0,
        progress: row['progress'] as double? ?? 0,
        status: DownloadStatus.values.firstWhere(
          (DownloadStatus s) => s.name == row['status'],
          orElse: () => DownloadStatus.failed,
        ),
      );

  String _extensionFor(MediaAsset asset) {
    final String fromUrl = p.extension(asset.url.split('?').first);
    if (fromUrl.isNotEmpty && fromUrl.length <= 6) return fromUrl;
    return switch (asset.type) {
      MediaType.audio => '.mp3',
      MediaType.video => '.mp4',
      MediaType.hazzatImage => '.jpg',
      MediaType.document => '.pdf',
    };
  }
}

extension on DownloadStatus {
  bool get isTerminal =>
      this == DownloadStatus.completed ||
      this == DownloadStatus.failed ||
      this == DownloadStatus.canceled;
}

final Provider<DownloadManager> downloadManagerProvider =
    Provider<DownloadManager>((ref) => DownloadManager(ref));

extension DownloadManagerDio on DownloadManager {
  Dio get _dio => _ref.read(dioProvider);
}
