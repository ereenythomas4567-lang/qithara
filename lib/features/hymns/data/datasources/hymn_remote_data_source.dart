import 'package:dio/dio.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/hymn.dart';
import '../models/hymn_models.dart';

/// Remote data source. One method per documented API endpoint (docs/API.md).
/// Throws [NetworkException] when no API is configured so callers can fall
/// back to the local cache and show a clear offline state.
class HymnRemoteDataSource {
  HymnRemoteDataSource(this._dio);

  final Dio _dio;

  static const int _pageSize = 20;

  Future<List<Category>> fetchCategories({int page = 1}) async {
    final Map<String, dynamic> response =
        await _get('/v1/categories', <String, dynamic>{
      'page': page,
      'pageSize': _pageSize,
    });
    return ((response['data'] as List<dynamic>?) ?? const <dynamic>[])
        .map((dynamic e) => CategoryModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<PagedResult<Hymn>> fetchHymns({
    int page = 1,
    String? categoryId,
    String? query,
    bool? featured,
  }) async {
    final Map<String, dynamic> params = <String, dynamic>{
      'page': page,
      'pageSize': _pageSize,
      if (categoryId != null) 'categoryId': categoryId,
      if (query != null && query.isNotEmpty) 'q': query,
      if (featured != null) 'featured': featured,
    };
    final Map<String, dynamic> response = await _get('/v1/hymns', params);
    final List<dynamic> items =
        (response['data'] as List<dynamic>?) ?? const <dynamic>[];
    return PagedResult<Hymn>(
      items: items
          .map((dynamic e) => HymnModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      page: (response['page'] as num?)?.toInt() ?? page,
      pageSize: (response['pageSize'] as num?)?.toInt() ?? _pageSize,
      totalCount: (response['totalCount'] as num?)?.toInt() ?? items.length,
      hasMore: response['hasMore'] as bool? ?? false,
    );
  }

  Future<Hymn> fetchHymn(String id) async {
    final Map<String, dynamic> response = await _get('/v1/hymns/$id', null);
    final dynamic data = response['data'] ?? response;
    return HymnModel.fromJson(data as Map<String, dynamic>);
  }

  Future<Map<String, dynamic>> _get(
      String path, Map<String, dynamic>? query) async {
    if (!AppConfig.hasApi) throw const NetworkException('No API configured.');
    try {
      final Response<dynamic> response =
          await _dio.get<dynamic>(path, queryParameters: query);
      final dynamic data = response.data;
      if (data is Map<String, dynamic>) return data;
      return <String, dynamic>{'data': data};
    } on Exception catch (e) {
      throw mapDioError(e);
    }
  }
}
