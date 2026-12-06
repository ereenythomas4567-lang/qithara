import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../di/providers.dart';

/// Watch/listen history, used for "Continue learning" and the profile page.
class HistoryRepository {
  HistoryRepository(this._ref);

  final Ref _ref;

  Future<Database> get _db => _ref.read(databaseProvider);

  /// Upserts a position. One row per (hymn, media, kind).
  Future<void> savePosition({
    required String hymnId,
    String? mediaId,
    required String kind, // listen | watch
    required int positionSeconds,
    int? durationSeconds,
  }) async {
    final Database db = await _db;
    await db.insert(
      'history',
      <String, Object?>{
        'hymn_id': hymnId,
        'media_id': mediaId,
        'kind': kind,
        'position_seconds': positionSeconds,
        'duration_seconds': durationSeconds,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int?> getPosition({
    required String hymnId,
    String? mediaId,
    required String kind,
  }) async {
    final Database db = await _db;
    final List<String> where = <String>['hymn_id = ?', 'kind = ?'];
    final List<Object> args = <Object>[hymnId, kind];
    if (mediaId != null) {
      where.add('media_id = ?');
      args.add(mediaId);
    }
    final List<Map<String, Object?>> rows = await db.query('history',
        where: where.join(' AND '),
        whereArgs: args,
        limit: 1);
    if (rows.isEmpty) return null;
    return rows.first['position_seconds'] as int?;
  }

  /// Recently touched hymn ids, newest first (Continue Learning section).
  Future<List<String>> recentHymnIds({int limit = 10}) async {
    final Database db = await _db;
    final List<Map<String, Object?>> rows = await db.rawQuery('''
      SELECT hymn_id, MAX(updated_at) AS last FROM history
      GROUP BY hymn_id ORDER BY last DESC LIMIT ?
    ''', <Object>[limit]);
    return rows.map((Map<String, Object?> r) => r['hymn_id'] as String).toList();
  }

  Future<void> clear() async {
    final Database db = await _db;
    await db.delete('history');
  }
}

final Provider<HistoryRepository> historyRepositoryProvider =
    Provider<HistoryRepository>((ref) => HistoryRepository(ref));
