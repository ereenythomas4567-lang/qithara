import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../db/app_database.dart';
import '../network/api_client.dart';

export '../network/api_client.dart' show dioProvider, authTokenProvider, mapDioError;
import '../network/connectivity_service.dart';
import '../../features/hymns/data/datasources/hymn_local_data_source.dart';
import '../../features/hymns/data/datasources/hymn_remote_data_source.dart';
import '../../features/hymns/data/repositories/hymn_repository_impl.dart';

/// Central dependency graph. Tests override [hymnRepositoryProvider] and
/// [settingsProvider] with in-memory fakes.
final Provider<Future<Database>> databaseProvider =
    Provider<Future<Database>>((ref) => AppDatabase.instance());

final Provider<HymnRemoteDataSource> hymnRemoteDataSourceProvider =
    Provider<HymnRemoteDataSource>((ref) => HymnRemoteDataSource(ref.watch(dioProvider)));

final Provider<HymnLocalDataSource> hymnLocalDataSourceProvider =
    Provider<HymnLocalDataSource>((ref) => HymnLocalDataSource(ref.watch(databaseProvider)));

final Provider<HymnRepository> hymnRepositoryProvider =
    Provider<HymnRepository>(
  (ref) => HymnRepositoryImpl(
    ref.watch(hymnRemoteDataSourceProvider),
    ref.watch(hymnLocalDataSourceProvider),
    ref.watch(connectivityServiceProvider),
  ),
);
