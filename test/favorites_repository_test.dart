import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qithara/core/db/app_database.dart';
import 'package:qithara/core/di/providers.dart';
import 'package:qithara/core/services/favorites_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late ProviderContainer container;

  setUp(() async {
    final db = await databaseFactory.openDatabase(
      inMemoryDatabasePath,
      version: 1,
      onCreate: (db, version) async {
        // Reuse the production schema by creating through AppDatabase logic.
      },
    );
    await _createSchema(db);
    AppDatabase.debugInject(db);
    container = ProviderContainer();
  });

  tearDown(() {
    container.dispose();
  });

  test('add/remove/toggle favorites persist locally', () async {
    final repo = container.read(favoritesRepositoryProvider);

    expect(await repo.isFavorite('hymn-1'), isFalse);

    await repo.add('hymn-1');
    expect(await repo.isFavorite('hymn-1'), isTrue);
    expect(await repo.getFavoriteIds(), contains('hymn-1'));

    await repo.remove('hymn-1');
    expect(await repo.isFavorite('hymn-1'), isFalse);
  });

  test('toggle switches state', () async {
    final repo = container.read(favoritesRepositoryProvider);
    await repo.toggle('hymn-2');
    expect(await repo.isFavorite('hymn-2'), isTrue);
    await repo.toggle('hymn-2');
    expect(await repo.isFavorite('hymn-2'), isFalse);
  });

  test('every favorite change enqueues a sync item', () async {
    final repo = container.read(favoritesRepositoryProvider);
    await repo.add('hymn-3');
    final db = await container.read(databaseProvider);
    final rows = await db.query('sync_queue',
        where: 'entity = ?', whereArgs: ['favorite']);
    expect(rows, isNotEmpty);
    expect(rows.last['action'], 'add');
  });
}

Future<void> _createSchema(dynamic db) async {
  await db.execute('''
    CREATE TABLE favorites (
      hymn_id TEXT PRIMARY KEY,
      added_at TEXT NOT NULL,
      synced INTEGER NOT NULL DEFAULT 0
    )''');
  await db.execute('''
    CREATE TABLE sync_queue (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      entity TEXT NOT NULL,
      action TEXT NOT NULL,
      payload TEXT NOT NULL,
      created_at TEXT NOT NULL
    )''');
}
