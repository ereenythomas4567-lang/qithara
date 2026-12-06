import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/about/presentation/about_screen.dart';
import '../../features/downloads/presentation/downloads_screen.dart';
import '../../features/favorites/presentation/favorites_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/hymns/presentation/category/category_screen.dart';
import '../../features/hymns/presentation/detail/hymn_detail_screen.dart';
import '../../features/hymns/presentation/hazzat/hazzat_screen.dart';
import '../../features/hymns/presentation/learn/learn_screen.dart';
import '../../features/hymns/presentation/listen/listen_screen.dart';
import '../../features/hymns/presentation/search/search_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../../features/settings/presentation/settings_pages.dart';
import '../../features/splash/presentation/splash_screen.dart';

/// App navigation graph. All deep links from notifications resolve here:
///   /hymn/:id            hymn detail (three options)
///   /hymn/:id/listen     audio player
///   /hymn/:id/learn      learning videos
///   /hymn/:id/hazzat     hazzat sheets
///   /category/:id        hymns of one category
///   /favorites /downloads /notifications /profile /settings /about
final Provider<GoRouter> routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        name: 'splash',
        builder: (BuildContext context, GoRouterState state) =>
            const SplashScreen(),
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        pageBuilder: (BuildContext context, GoRouterState state) =>
            const NoTransitionPage<void>(child: HomeScreen()),
      ),
      GoRoute(
        path: '/search',
        name: 'search',
        builder: (BuildContext context, GoRouterState state) =>
            SearchScreen(initialQuery: state.uri.queryParameters['q'] ?? ''),
      ),
      GoRoute(
        path: '/category/:id',
        name: 'category',
        builder: (BuildContext context, GoRouterState state) => CategoryScreen(
          categoryId: state.pathParameters['id']!,
          categoryTitle:
              state.uri.queryParameters['title'] ?? '',
        ),
      ),
      GoRoute(
        path: '/hymn/:id',
        name: 'hymn',
        builder: (BuildContext context, GoRouterState state) =>
            HymnDetailScreen(hymnId: state.pathParameters['id']!),
        routes: <RouteBase>[
          GoRoute(
            path: 'listen',
            name: 'listen',
            builder: (BuildContext context, GoRouterState state) =>
                ListenScreen(hymnId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'learn',
            name: 'learn',
            builder: (BuildContext context, GoRouterState state) =>
                LearnScreen(hymnId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'hazzat',
            name: 'hazzat',
            builder: (BuildContext context, GoRouterState state) =>
                HazzatScreen(hymnId: state.pathParameters['id']!),
          ),
        ],
      ),
      GoRoute(
        path: '/favorites',
        name: 'favorites',
        pageBuilder: (BuildContext context, GoRouterState state) =>
            const NoTransitionPage<void>(child: FavoritesScreen()),
      ),
      GoRoute(
        path: '/downloads',
        name: 'downloads',
        pageBuilder: (BuildContext context, GoRouterState state) =>
            const NoTransitionPage<void>(child: DownloadsScreen()),
      ),
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        pageBuilder: (BuildContext context, GoRouterState state) =>
            const NoTransitionPage<void>(child: NotificationsScreen()),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        pageBuilder: (BuildContext context, GoRouterState state) =>
            const NoTransitionPage<void>(child: ProfileScreen()),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        pageBuilder: (BuildContext context, GoRouterState state) =>
            const NoTransitionPage<void>(child: SettingsScreen()),
      ),
      GoRoute(
        path: '/about',
        name: 'about',
        pageBuilder: (BuildContext context, GoRouterState state) =>
            const NoTransitionPage<void>(child: AboutScreen()),
      ),
      GoRoute(
        path: '/legal/:page',
        name: 'legal',
        builder: (BuildContext context, GoRouterState state) => LegalPageScreen(
          page: state.pathParameters['page']!,
        ),
      ),
    ],
  );
});

/// Deep-link handling for notification taps.
class DeepLinkNotifier extends StateNotifier<String?> {
  DeepLinkNotifier(this._ref) : super(null);

  final Ref _ref;

  /// Resolves an FCM payload to an in-app route when the content exists.
  void handleMessage(dynamic message) {
    final String? link = extractDeepLink(message);
    if (link != null) {
      _ref.read(routerProvider).go(link);
    }
  }

  String? extractDeepLink(dynamic message) {
    final Map<String, dynamic> data = _payloadOf(message);
    final String? link = data['deepLink'] as String?;
    if (link != null && link.startsWith('/')) return link;
    final String? hymnId = data['hymnId'] as String?;
    if (hymnId != null) return '/hymn/$hymnId';
    return null;
  }

  Map<String, dynamic> _payloadOf(dynamic message) {
    try {
      final dynamic data = message.data;
      if (data is Map) {
        return data.map<String, dynamic>(
            (dynamic k, dynamic v) => MapEntry<String, dynamic>(k, v));
      }
    } on Exception {
      // Malformed payloads are ignored safely.
    }
    return <String, dynamic>{};
  }
}

final StateNotifierProvider<DeepLinkNotifier, String?> deepLinkNotifierProvider =
    StateNotifierProvider<DeepLinkNotifier, String?>(
        (ref) => DeepLinkNotifier(ref));
