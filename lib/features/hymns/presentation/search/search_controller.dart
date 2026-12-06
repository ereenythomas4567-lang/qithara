import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/providers.dart';
import '../../domain/entities/hymn.dart';

class SearchState {
  const SearchState({
    this.results = const <Hymn>[],
    this.query = '',
    this.isSearching = false,
    this.searched = false,
    this.error,
  });

  final List<Hymn> results;
  final String query;
  final bool isSearching;
  final bool searched;
  final String? error;

  SearchState copyWith({
    List<Hymn>? results,
    String? query,
    bool? isSearching,
    bool? searched,
    String? error,
  }) =>
      SearchState(
        results: results ?? this.results,
        query: query ?? this.query,
        isSearching: isSearching ?? this.isSearching,
        searched: searched ?? this.searched,
        error: error,
      );
}

/// Search with server pagination when online and Arabic-normalized
/// local search when offline.
class SearchController extends StateNotifier<SearchState> {
  SearchController(this._ref) : super(const SearchState());

  final Ref _ref;
  Timer? _debounce;
  int _requestId = 0;

  void onQueryChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      search(query);
    });
  }

  Future<void> search(String query) async {
    _requestId++;
    final int id = _requestId;
    state = state.copyWith(
        query: query, isSearching: true, searched: false, error: null);
    try {
      final PagedResult<Hymn> result =
          await _ref.read(hymnRepositoryProvider).search(query);
      if (id != _requestId) return; // a newer search superseded this one
      state = state.copyWith(
        results: result.items,
        isSearching: false,
        searched: true,
      );
    } on Exception catch (e) {
      if (id != _requestId) return;
      state = state.copyWith(
          isSearching: false, searched: true, error: e.toString());
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}

final StateNotifierProvider<SearchController, SearchState>
    searchControllerProvider =
    StateNotifierProvider<SearchController, SearchState>(
        (ref) => SearchController(ref));
