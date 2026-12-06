import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qithara/core/db/app_database.dart';
import 'package:qithara/core/di/providers.dart';
import 'package:qithara/core/error/app_exception.dart';
import 'package:qithara/core/network/connectivity_service.dart';
import 'package:qithara/features/hymns/data/datasources/hymn_local_data_source.dart';
import 'package:qithara/features/hymns/data/repositories/hymn_repository_impl.dart';
import 'package:qithara/features/hymns/domain/entities/hymn.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// A remote data source that always throws, simulating no API configured
/// (the default state before the admin panel backend is deployed).
class _OfflineRemote implements HymnRemoteDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw const NetworkException('offline test');
}

class _FakeConnectivity implements ConnectivityService {
  @override
  bool get isOnline => false;
  @override
  Stream<bool> get onStatusChange => const Stream<bool>.empty();
  @override
  void dispose() {}
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late ProviderContainer container;
  late HymnLocalDataSource local;

  setUp(() async {
    final db = await databaseFactory.openDatabase(inMemoryDatabasePath);
    await db.execute('''
      CREATE TABLE hymns (
        id TEXT PRIMARY KEY, title_ar TEXT NOT NULL, title_en TEXT,
        description_ar TEXT, description_en TEXT, category_id TEXT NOT NULL,
        thumbnail_url TEXT, image_url TEXT, featured INTEGER NOT NULL DEFAULT 0,
        status TEXT NOT NULL DEFAULT 'published', cached_at TEXT NOT NULL)''');
    await db.execute('''
      CREATE TABLE media_assets (
        id TEXT PRIMARY KEY, hymn_id TEXT NOT NULL, type TEXT NOT NULL,
        title TEXT, url TEXT NOT NULL, mime_type TEXT, size_bytes INTEGER,
        page_number INTEGER, sort_order INTEGER NOT NULL DEFAULT 0)''');
    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY, name_ar TEXT NOT NULL, name_en TEXT, icon TEXT,
        sort_order INTEGER NOT NULL DEFAULT 0, updated_at TEXT NOT NULL)''');
    AppDatabase.debugInject(db);

    local = HymnLocalDataSource(Future.value(db));
    await local.upsertHymns([
      const Hymn(
        id: 'h1',
        titleAr: 'بيك اثرونوس',
        categoryId: 'c1',
        assets: [
          MediaAsset(id: 'a1', hymnId: 'h1', type: MediaType.audio, url: 'https://example.com/a1.mp3'),
        ],
      ),
    ]);
    await local.upsertCategories([
      const Category(id: 'c1', nameAr: 'القداس'),
    ]);

    container = ProviderContainer(overrides: [
      hymnRepositoryProvider.overrideWith((ref) => HymnRepositoryImpl(
            _OfflineRemote(),
            local,
            _FakeConnectivity(),
          )),
    ]);
  });

  tearDown(() => container.dispose());

  test('offline search matches normalized Arabic titles', () async {
    final repo = container.read(hymnRepositoryProvider);
    final result = await repo.search('بيك اثرونوس');
    expect(result.items, hasLength(1));
    expect(result.items.first.id, 'h1');

    final diacritics = await repo.search('بِيك أَثرونوس');
    expect(diacritics.items, hasLength(1));
  });

  test('offline detail falls back to cache', () async {
    final repo = container.read(hymnRepositoryProvider);
    final hymn = await repo.getHymn('h1');
    expect(hymn.audioAssets, hasLength(1));
    expect(hymn.title(isArabic: true), 'بيك اثرونوس');
  });

  test('unknown hymn raises a typed cache error', () async {
    final repo = container.read(hymnRepositoryProvider);
    expect(() => repo.getHymn('missing'), throwsA(isA<CacheException>()));
  });

  test('categories come from cache offline', () async {
    final repo = container.read(hymnRepositoryProvider);
    final categories = await repo.getCategories();
    expect(categories.single.nameAr, 'القداس');
  });
}
