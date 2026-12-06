import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/services/download_manager.dart';
import '../../domain/entities/hymn.dart';

class HymnDetailState {
  const HymnDetailState({
    this.hymn,
    this.category,
    this.isLoading = true,
    this.notFound = false,
  });

  final Hymn? hymn;
  final Category? category;
  final bool isLoading;
  final bool notFound;

  HymnDetailState copyWith({bool? isLoading, bool? notFound}) => HymnDetailState(
        hymn: hymn,
        category: category,
        isLoading: isLoading ?? this.isLoading,
        notFound: notFound ?? this.notFound,
      );
}

class HymnDetailController extends StateNotifier<HymnDetailState> {
  HymnDetailController(this._ref, this._hymnId)
      : super(const HymnDetailState()) {
    load();
  }

  final Ref _ref;
  final String _hymnId;

  Future<void> load() async {
    state = state.copyWith(isLoading: true, notFound: false);
    try {
      final Hymn hymn =
          await _ref.read(hymnRepositoryProvider).getHymn(_hymnId);
      final List<Category> categories =
          await _ref.read(hymnRepositoryProvider).getCategories();
      Category? category;
      for (final Category c in categories) {
        if (c.id == hymn.categoryId) {
          category = c;
          break;
        }
      }
      state = HymnDetailState(
        hymn: hymn,
        category: category,
        isLoading: false,
      );
    } on CacheException {
      state = const HymnDetailState(isLoading: false, notFound: true);
    } on Exception {
      state = const HymnDetailState(isLoading: false, notFound: true);
    }
  }
}

final StateNotifierProviderFamily<HymnDetailController, HymnDetailState,
        String> hymnDetailControllerProvider =
    StateNotifierProvider.family<HymnDetailController, HymnDetailState, String>(
  (Ref ref, String hymnId) => HymnDetailController(ref, hymnId),
);

/// Convenience provider: is a media asset downloaded right now?
final FutureProviderFamily<bool, String> mediaDownloadedProvider =
    FutureProvider.family<bool, String>((Ref ref, String mediaId) {
  return ref.read(downloadManagerProvider).isDownloaded(mediaId);
});
