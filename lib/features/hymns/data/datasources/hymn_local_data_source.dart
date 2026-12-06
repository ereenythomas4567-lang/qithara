import 'package:sqflite/sqflite.dart';

import '../../../../core/db/app_database.dart';
import '../../../../core/utils/text_normalizer.dart';
import '../../domain/entities/hymn.dart';
import '../models/hymn_models.dart';

/// SQLite cache. The app serves content from here when offline and
/// refreshes it whenever the network is available.
class HymnLocalDataSource {
  HymnLocalDataSource(this._db);

  final Future<Database> _db;

  Future<void> upsertCategories(List<Category> categories) async {
    final Database db = await _db;
    final Batch batch = db.batch();
    for (final Category c in categories) {
      batch.insert('categories', CategoryModel.toDb(c),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<void> upsertHymns(List<Hymn> hymns) async {
    final Database db = await _db;
    final Batch batch = db.batch();
    for (final Hymn h in hymns) {
      batch.insert('hymns', HymnModel.toDb(h),
          conflictAlgorithm: ConflictAlgorithm.replace);
      batch.delete('media_assets',
          where: 'hymn_id = ?', whereArgs: <Object>[h.id]);
      for (final MediaAsset a in h.assets) {
        batch.insert('media_assets', MediaAssetModel.toDb(a),
            conflictAlgorithm: ConflictAlgorithm.replace);
      }
    }
    await batch.commit(noResult: true);
  }

  Future<List<Category>> getCategories() async {
    final Database db = await _db;
    final List<Map<String, Object?>> rows = await db
        .query('categories', orderBy: 'sort_order ASC');
    return rows.map(CategoryModel.fromDb).toList();
  }

  Future<List<Hymn>> getHymns({String? categoryId}) async {
    final Database db = await _db;
    final List<Map<String, Object?>> rows = await db.query('hymns',
        where: categoryId != null ? 'category_id = ?' : null,
        whereArgs: categoryId != null ? <Object>[categoryId] : null,
        orderBy: 'cached_at DESC');
    return _attachAssets(rows);
  }

  Future<List<Hymn>> getFeaturedHymns() async {
    final Database db = await _db;
    final List<Map<String, Object?>> rows = await db.query('hymns',
        where: 'featured = 1', orderBy: 'cached_at DESC');
    return _attachAssets(rows);
  }

  Future<Hymn?> getHymn(String id) async {
    final Database db = await _db;
    final List<Map<String, Object?>> rows = await db.query('hymns',
        where: 'id = ?', whereArgs: <Object>[id], limit: 1);
    if (rows.isEmpty) return null;
    final List<Hymn> hymns = await _attachAssets(rows);
    return hymns.first;
  }

  /// Local search with Arabic normalization (works fully offline).
  Future<List<Hymn>> search(String query) async {
    if (query.trim().isEmpty) return <Hymn>[];
    final List<Hymn> all = await getHymns();
    return all
        .where((Hymn h) =>
            matchesNormalized(h.titleAr, query) ||
            matchesNormalized(h.titleEn ?? '', query))
        .toList();
  }

  Future<List<Hymn>> _attachAssets(List<Map<String, Object?>> hymnRows) async {
    if (hymnRows.isEmpty) return <Hymn>[];
    final Database db = await _db;
    final List<Map<String, Object?>> assetRows =
        await db.query('media_assets');
    final Map<String, List<MediaAsset>> byHymn = <String, List<MediaAsset>>{};
    for (final Map<String, Object?> row in assetRows) {
      byHymn
          .putIfAbsent(row['hymn_id'] as String, () => <MediaAsset>[])
          .add(MediaAssetModel.fromDb(row));
    }
    return hymnRows
        .map((Map<String, Object?> row) => HymnModel.fromDb(
              row,
              assets: byHymn[row['id'] as String] ?? const <MediaAsset>[],
            ))
        .toList();
  }
}
