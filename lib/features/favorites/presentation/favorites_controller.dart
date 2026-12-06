import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/providers.dart';
import '../../../core/services/favorites_repository.dart';
import '../../hymns/domain/entities/hymn.dart';

class FavoritesState {
  const FavoritesState({
    this.hymns = const <Hymn>[],
    this.favoriteIds = const <String>[],
    this.isLoading = true,
  });

  final List<Hymn> hymns;
  final List<String> favoriteIds;
  final bool isLoading;
}

/// Favorites are stored locally first and synced with the account
/// when signed in (offline-first). Rendering requires only cached hymns.
class FavoritesController extends StateNotifier<FavoritesState> {
  FavoritesController(this._ref) : super(const FavoritesState()) {
    load();
  }

  final Ref _ref;

  Future<void> load() async {
    final FavoritesRepository favorites =
        _ref.read(favoritesRepositoryProvider);
    final List<String> ids = await favorites.getFavoriteIds();
    final List<Hymn> hymns = await _ref.read(hymnRepositoryProvider).getHomeFeed();
    final Set<String> idSet = Set<String>.from(ids);
    state = FavoritesState(
      favoriteIds: ids,
      hymns: hymns.where((Hymn h) => idSet.contains(h.id)).toList(),
      isLoading: false,
    );
  }

  Future<void> toggle(String hymnId) async {
    await _ref.read(favoritesRepositoryProvider).toggle(hymnId);
    await load();
  }
}

final StateNotifierProvider<FavoritesController, FavoritesState>
    favoritesControllerProvider =
    StateNotifierProvider<FavoritesController, FavoritesState>(
        (ref) => FavoritesController(ref));
