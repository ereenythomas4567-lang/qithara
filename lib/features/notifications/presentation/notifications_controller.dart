import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/services/notification_service.dart';

/// Unread badge count, refreshed whenever a notification is stored.
final FutureProvider<int> unreadCountProvider = FutureProvider<int>((ref) {
  ref.watch(notificationRefreshTickProvider);
  return ref.read(notificationHistoryProvider).unreadCount();
});

/// Increment to force re-reading the notification history.
final StateProvider<int> notificationRefreshTickProvider =
    StateProvider<int>((ref) => 0);
