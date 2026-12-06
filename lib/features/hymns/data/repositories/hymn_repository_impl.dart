import '../../../../core/error/app_exception.dart';
import '../../../../core/network/connectivity_service.dart';
import '../../domain/entities/hymn.dart';
import '../datasources/hymn_local_data_source.dart';
import '../datasources/hymn_remote_data_source.dart';

/// Contract used by presentation. Implemented by [HymnRepositoryImpl]
/// (network-first with offline cache fallback).
abstract class HymnRepository {
  Future<List<Category>> getCategories();

  /// Main home feed: cached first for instant render, then refreshed
  /// from the API when online.
  Future<List<Hymn>> getHomeFeed();

  Future<PagedResult<Hymn>> search(String query, {int page});

  Future<Hymn> getHymn(String id);

  /// Returns true when fresh content was pulled from the server.
  Future<bool> refresh();
}

/// Default implementation bound in di/providers.dart.
class HymnRepositoryImpl implements HymnRepository {
  HymnRepositoryImpl(this._remote, this._local, this._connectivity);

  final HymnRemoteDataSource _remote;
  final HymnLocalDataSource _local;
  final ConnectivityService _connectivity;

  @override
  Future<List<Category>> getCategories() async {
    if (_connectivity.isOnline) {
      try {
        final List<Category> categories = await _remote.fetchCategories();
        if (categories.isNotEmpty) {
          await _local.upsertCategories(categories);
          return categories;
        }
      } on AppException {
        // Fall through to cache below.
      }
    }
    return _local.getCategories();
  }

  @override
  Future<List<Hymn>> getHomeFeed() async {
    if (_connectivity.isOnline) {
      try {
        final PagedResult<Hymn> fresh = await _remote.fetchHymns();
        if (fresh.items.isNotEmpty) {
          await _local.upsertHymns(fresh.items);
          return fresh.items;
        }
      } on AppException {
        // Fall through to cache below.
      }
    }
    return _local.getHymns();
  }

  @override
  Future<PagedResult<Hymn>> search(String query, {int page = 1}) async {
    if (_connectivity.isOnline) {
      try {
        return await _remote.fetchHymns(query: query, page: page);
      } on AppException {
        // Fall through to offline search below.
      }
    }
    final List<Hymn> local = await _local.search(query);
    return PagedResult<Hymn>(
      items: local,
      page: page,
      pageSize: local.length,
      totalCount: local.length,
      hasMore: false,
    );
  }

  @override
  Future<Hymn> getHymn(String id) async {
    if (_connectivity.isOnline) {
      try {
        final Hymn hymn = await _remote.fetchHymn(id);
        await _local.upsertHymns(<Hymn>[hymn]);
        return hymn;
      } on AppException {
        // Fall through to cache below.
      }
    }
    final Hymn? cached = await _local.getHymn(id);
    if (cached != null) return cached;
    throw const CacheException('Hymn not found in local cache.');
  }

  @override
  Future<bool> refresh() async {
    if (!_connectivity.isOnline) return false;
    try {
      final PagedResult<Hymn> fresh = await _remote.fetchHymns();
      await _local.upsertHymns(fresh.items);
      await _local.upsertCategories(await _remote.fetchCategories());
      return true;
    } on AppException {
      return false;
    }
  }
}
