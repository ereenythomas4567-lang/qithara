import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qithara/core/di/providers.dart';
import 'package:qithara/core/services/history_repository.dart';
import 'package:qithara/features/home/presentation/home_screen.dart';
import 'package:qithara/features/hymns/domain/entities/hymn.dart';
import 'package:qithara/features/notifications/presentation/notifications_controller.dart';
import 'package:qithara/shared/widgets/common.dart';

const Hymn _demoHymn = Hymn(
  id: 'h1',
  titleAr: 'بيك اثرونوس',
  categoryId: 'c1',
  featured: true,
  assets: [
    MediaAsset(id: 'a1', hymnId: 'h1', type: MediaType.audio, url: 'https://example.com/a.mp3'),
  ],
);

/// Technical demo entity used ONLY in tests (not shipped content).
class _FakeHymnRepository implements HymnRepository {
  @override
  Future<List<Category>> getCategories() async =>
      <Category>[const Category(id: 'c1', nameAr: 'قسم تجريبي')];

  @override
  Future<List<Hymn>> getHomeFeed() async => <Hymn>[_demoHymn];

  @override
  Future<Hymn> getHymn(String id) async => _demoHymn;

  @override
  Future<PagedResult<Hymn>> search(String query, {int page = 1}) async =>
      PagedResult<Hymn>(
        items: <Hymn>[_demoHymn],
        page: 1,
        pageSize: 20,
        totalCount: 1,
        hasMore: false,
      );

  @override
  Future<bool> refresh() async => false;
}

class _FakeHistory implements HistoryRepository {
  @override
  Future<List<String>> recentHymnIds({int limit = 10}) async => <String>[];

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  testWidgets('home renders backend content and section headers',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          hymnRepositoryProvider.overrideWithValue(_FakeHymnRepository()),
          historyRepositoryProvider.overrideWith((ref) => _FakeHistory()),
          unreadCountProvider.overrideWith((ref) => Future<int>.value(0)),
        ],
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('بيك اثرونوس'), findsOneWidget);
    expect(find.byType(HymnCard), findsOneWidget);
  });

  testWidgets('home shows a clear empty state when no content exists',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          hymnRepositoryProvider.overrideWithValue(_EmptyRepository()),
          historyRepositoryProvider.overrideWith((ref) => _FakeHistory()),
          unreadCountProvider.overrideWith((ref) => Future<int>.value(0)),
        ],
        child: const MaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(EmptyState), findsOneWidget);
    expect(find.byType(HymnCard), findsNothing);
  });
}

class _EmptyRepository implements HymnRepository {
  @override
  Future<List<Category>> getCategories() async => <Category>[];
  @override
  Future<List<Hymn>> getHomeFeed() async => <Hymn>[];
  @override
  Future<Hymn> getHymn(String id) async => throw UnimplementedError();
  @override
  Future<PagedResult<Hymn>> search(String query, {int page = 1}) async =>
      PagedResult<Hymn>(
          items: <Hymn>[], page: 1, pageSize: 20, totalCount: 0, hasMore: false);
  @override
  Future<bool> refresh() async => false;
}
