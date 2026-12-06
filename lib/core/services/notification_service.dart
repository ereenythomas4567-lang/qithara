import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../config/app_config.dart';
import '../di/providers.dart';
import '../router/app_router.dart' show deepLinkNotifierProvider;

/// Firebase Cloud Messaging wrapper. Only active when
/// `QITHARA_FIREBASE_ENABLED=true` AND the platform Firebase config files
/// exist (see docs/FIREBASE_SETUP.md). Without configuration the app runs
/// normally and notifications are simply disabled — never a crash.
class NotificationService {
  NotificationService(this._ref);

  final Ref _ref;

  static const List<String> topics = <String>[
    'news', // أخبار قيثارة
    'new_hymns', // إضافة ألحان جديدة
    'new_videos', // إضافة فيديوهات تعليمية
    'new_hazzat', // إضافة أوراق هزات
    'app_updates', // تحديثات التطبيق
    'admin_messages', // رسائل إدارية
  ];

  bool _initialized = false;
  bool get isInitialized => _initialized;

  Future<bool> initialize() async {
    if (_initialized || !AppConfig.firebaseEnabled || kIsWeb) {
      return false;
    }
    try {
      // Requires google-services.json / GoogleService-Info.plist per
      // docs/FIREBASE_SETUP.md; a missing config is caught, never a crash.
      await Firebase.initializeApp();
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        _ref.read(deepLinkNotifierProvider.notifier).handleMessage(message);
      });
      _initialized = true;
      return true;
    } on Exception {
      return false;
    }
  }

  /// Persists an incoming message so history, unread badges and deep links
  /// survive app restarts (Notification Center).
  Future<void> storeIncoming({
    required String id,
    required String title,
    required String body,
    required String type,
    String? deepLink,
  }) async {
    final Database db = await _ref.read(databaseProvider);
    await db.insert(
      'notifications',
      <String, Object?>{
        'id': id,
        'title_ar': title,
        'title_en': title,
        'body_ar': body,
        'body_en': body,
        'type': type,
        'deep_link': deepLink,
        'received_at': DateTime.now().toUtc().toIso8601String(),
        'is_read': 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Requests topic subscriptions based on user preferences
  /// (Notification preferences in settings). No-op until Firebase is set up.
  Future<void> updateSubscriptions(Set<String> enabledTopics) async {
    if (!_initialized) return;
    final FirebaseMessaging messaging = FirebaseMessaging.instance;
    for (final String topic in topics) {
      if (enabledTopics.contains(topic)) {
        await messaging.subscribeToTopic(topic);
      } else {
        await messaging.unsubscribeFromTopic(topic);
      }
    }
  }

  Future<String?> deviceToken() async {
    if (!_initialized) return null;
    return FirebaseMessaging.instance.getToken();
  }
}

/// Local read/write access to the notification history stored in SQLite.
class NotificationHistoryRepository {
  NotificationHistoryRepository(this._ref);

  final Ref _ref;

  Future<Database> get _db => _ref.read(databaseProvider);

  Future<List<Map<String, Object?>>> all() async {
    final Database db = await _db;
    return db.query('notifications', orderBy: 'received_at DESC');
  }

  Future<int> unreadCount() async {
    final Database db = await _db;
    final List<Map<String, Object?>> result = await db.rawQuery(
        'SELECT COUNT(*) AS c FROM notifications WHERE is_read = 0');
    return (result.first['c'] as int?) ?? 0;
  }

  Future<void> markRead(String id) async {
    final Database db = await _db;
    await db.update('notifications', <String, Object?>{'is_read': 1},
        where: 'id = ?', whereArgs: <Object>[id]);
  }

  Future<void> markAllRead() async {
    final Database db = await _db;
    await db.update('notifications', <String, Object?>{'is_read': 1});
  }

  Future<void> delete(String id) async {
    final Database db = await _db;
    await db.delete('notifications', where: 'id = ?',
        whereArgs: <Object>[id]);
  }
}

final Provider<NotificationService> notificationServiceProvider =
    Provider<NotificationService>((ref) => NotificationService(ref));

final Provider<NotificationHistoryRepository> notificationHistoryProvider =
    Provider<NotificationHistoryRepository>(
        (ref) => NotificationHistoryRepository(ref));
