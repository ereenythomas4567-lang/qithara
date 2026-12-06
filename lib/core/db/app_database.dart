import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

/// Local SQLite database (offline-first source of truth for metadata,
/// favorites, downloads, history, notifications and the sync queue).
class AppDatabase {
  AppDatabase._();

  static const int _version = 1;

  static Database? _db;

  static Future<Database> instance() async {
    if (_db != null) return _db!;
    final String dir = await getDatabasesPath();
    _db = await openDatabase(
      p.join(dir, 'qithara.db'),
      version: _version,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
    return _db!;
  }

  /// Test hook: inject an in-memory/temp-file database.
  static void debugInject(Database db) => _db = db;

  static Future<void> _onCreate(Database db, int version) async {
    final Batch batch = db.batch();
    batch.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        name_ar TEXT NOT NULL,
        name_en TEXT,
        icon TEXT,
        sort_order INTEGER NOT NULL DEFAULT 0,
        updated_at TEXT NOT NULL
      )''');
    batch.execute('''
      CREATE TABLE hymns (
        id TEXT PRIMARY KEY,
        title_ar TEXT NOT NULL,
        title_en TEXT,
        description_ar TEXT,
        description_en TEXT,
        category_id TEXT NOT NULL,
        thumbnail_url TEXT,
        image_url TEXT,
        featured INTEGER NOT NULL DEFAULT 0,
        status TEXT NOT NULL DEFAULT 'published',
        cached_at TEXT NOT NULL
      )''');
    batch.execute(
        'CREATE INDEX idx_hymns_category ON hymns(category_id)');
    batch.execute(
        'CREATE INDEX idx_hymns_title_ar ON hymns(title_ar)');

    batch.execute('''
      CREATE TABLE media_assets (
        id TEXT PRIMARY KEY,
        hymn_id TEXT NOT NULL,
        type TEXT NOT NULL, -- audio | video | hazzat_image | document
        title TEXT,
        url TEXT NOT NULL,
        mime_type TEXT,
        size_bytes INTEGER,
        page_number INTEGER,
        sort_order INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (hymn_id) REFERENCES hymns(id) ON DELETE CASCADE
      )''');
    batch.execute(
        'CREATE INDEX idx_media_hymn ON media_assets(hymn_id, type)');

    batch.execute('''
      CREATE TABLE downloads (
        media_id TEXT PRIMARY KEY,
        hymn_id TEXT NOT NULL,
        type TEXT NOT NULL,
        remote_url TEXT NOT NULL,
        local_path TEXT NOT NULL,
        size_bytes INTEGER NOT NULL DEFAULT 0,
        progress REAL NOT NULL DEFAULT 0,
        status TEXT NOT NULL, -- queued | downloading | paused | completed | failed | canceled
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )''');

    batch.execute('''
      CREATE TABLE favorites (
        hymn_id TEXT PRIMARY KEY,
        added_at TEXT NOT NULL,
        synced INTEGER NOT NULL DEFAULT 0
      )''');

    batch.execute('''
      CREATE TABLE history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        hymn_id TEXT NOT NULL,
        media_id TEXT,
        kind TEXT NOT NULL, -- listen | watch
        position_seconds INTEGER NOT NULL DEFAULT 0,
        duration_seconds INTEGER,
        updated_at TEXT NOT NULL,
        UNIQUE(hymn_id, media_id, kind)
      )''');

    batch.execute('''
      CREATE TABLE notifications (
        id TEXT PRIMARY KEY,
        title_ar TEXT,
        title_en TEXT,
        body_ar TEXT,
        body_en TEXT,
        type TEXT NOT NULL,
        deep_link TEXT,
        received_at TEXT NOT NULL,
        is_read INTEGER NOT NULL DEFAULT 0
      )''');

    batch.execute('''
      CREATE TABLE sync_queue (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        entity TEXT NOT NULL, -- favorite
        action TEXT NOT NULL, -- add | remove
        payload TEXT NOT NULL,
        created_at TEXT NOT NULL
      )''');

    await batch.commit(noResult: true);
  }

  static Future<void> _onUpgrade(
      Database db, int oldVersion, int newVersion) async {
    // Future migrations go here, one version at a time.
  }
}
