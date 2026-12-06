import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/services/history_repository.dart';
import '../../hymns/data/repositories/hymn_repository_impl.dart';
import '../../hymns/domain/entities/hymn.dart';

class HomeState {
  const HomeState({
    this.hymns = const <Hymn>[],
    this.featured = const <Hymn>[],
    this.recent = const <Hymn>[],
    this.categories = const <Category>[],
    this.continueIds = const <String>[],
    this.isLoading = false,
    this.error,
  });

  final List<Hymn> hymns;
  final List<Hymn> featured;
  final List<Hymn> recent;
  final List<Category> categories;
  final List<String> continueIds;
  final bool isLoading;
  final String? error;

  HomeState copyWith({
    List<Hymn>? hymns,
    List<Hymn>? featured,
    List<Hymn>? recent,
    List<Category>? categories,
    List<String>? continueIds,
    bool? isLoading,
    String? error,
  }) =>
      HomeState(
        hymns: hymns ?? this.hymns,
        featured: featured ?? this.featured,
        recent: recent ?? this.recent,
        categories: categories ?? this.categories,
        continueIds: continueIds ?? this.continueIds,
        isLoading: isLoading ?? this.isLoading,
        error: error,
      );
}

/// Loads the home feed from cache first, then refreshes from the API.
/// No content is ever invented: empty sections simply render empty states.
class HomeController extends AsyncNotifier<HomeState> {
  @override
  Future<HomeState> build() async {
    state = const AsyncData(HomeState(isLoading: true));
    return _load();
  }

  Future<HomeState> _load() async {
    try {
      final HymnRepository hymnsRepo = ref.read(hymnRepositoryProvider);
      final HistoryRepository historyRepo =
          ref.read(historyRepositoryProvider);

      final List<Hymn> hymns = await hymnsRepo.getHomeFeed();
      final List<Category> categories = await hymnsRepo.getCategories();
      final List<String> continueIds = await historyRepo.recentHymnIds();

      final List<Hymn> featured =
          hymns.where((Hymn h) => h.featured).toList();
      final List<Hymn> recent = hymns.take(10).toList();

      return HomeState(
        hymns: hymns,
        featured: featured,
        recent: recent,
        categories: categories,
        continueIds: continueIds,
        isLoading: false,
      );
    } on Exception catch (e) {
      return HomeState(isLoading: false, error: e.toString());
    }
  }

  Future<void> refresh() async {
    await ref.read(hymnRepositoryProvider).refresh();
    state = AsyncData(await _load());
  }
}

final AsyncNotifierProvider<HomeController, HomeState> homeControllerProvider =
    AsyncNotifierProvider<HomeController, HomeState>(HomeController.new);
