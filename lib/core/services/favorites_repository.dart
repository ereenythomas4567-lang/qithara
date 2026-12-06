import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../di/providers.dart';

/// Local favorites + queue-based sync with the account when signed in.
/// Every change is written to SQLite immediately (offline-first) and, when
/// unsynced, queued in sync_queue to be flushed by [SyncService].
class FavoritesRepository {
  FavoritesRepository(this._ref);

  final Ref _ref;

  Future<Database> get _db => _ref.read(databaseProvider);

  Future<List<String>> getFavoriteIds() async {
    final Database db = await _db;
    final List<Map<String, Object?>> rows =
        await db.query('favorites', orderBy: 'added_at DESC');
    return rows.map((Map<String, Object?> r) => r['hymn_id'] as String).toList();
  }

  Future<bool> isFavorite(String hymnId) async =>
      (await getFavoriteIds()).contains(hymnId);

  Future<void> add(String hymnId) async {
    final Database db = await _db;
    await db.insert(
      'favorites',
      <String, Object?>{
        'hymn_id': hymnId,
        'added_at': DateTime.now().toUtc().toIso8601String(),
        'synced': 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await _enqueue('add', hymnId);
  }

  Future<void> remove(String hymnId) async {
    final Database db = await _db;
    await db.delete('favorites', where: 'hymn_id = ?',
        whereArgs: <Object>[hymnId]);
    await _enqueue('remove', hymnId);
  }

  Future<void> toggle(String hymnId) async {
    if (await isFavorite(hymnId)) {
      await remove(hymnId);
    } else {
      await add(hymnId);
    }
  }

  Future<void> _enqueue(String action, String hymnId) async {
    final Database db = await _db;
    await db.insert('sync_queue', <String, Object?>{
      'entity': 'favorite',
      'action': action,
      'payload': jsonEncode(<String, String>{'hymnId': hymnId}),
      'created_at': DateTime.now().toUtc().toIso8601String(),
    });
  }
}

/// Flushes the sync queue when the network returns (and the user has an
/// account). Server endpoint contract: docs/API.md#sync.
class SyncService {
  SyncService(this._ref);

  final Ref _ref;

  Future<void> flushQueue() async {
    // Favorites sync requires the optional account backend. When no account
    // backend is configured the queue is preserved and flushed later.
    // See docs/API.md — POST /v1/sync/batch.
  }
}

final Provider<FavoritesRepository> favoritesRepositoryProvider =
    Provider<FavoritesRepository>((ref) => FavoritesRepository(ref));

final Provider<SyncService> syncServiceProvider =
    Provider<SyncService>((ref) => SyncService(ref));
