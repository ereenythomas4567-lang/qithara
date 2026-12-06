import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../error/app_exception.dart';

/// Single authenticated Dio instance for the whole app.
///
/// The QITHARA ADMIN PANEL backend issues short-lived bearer tokens for
/// admin operations only. Regular read access is public per the API contract
/// (docs/API.md). Tokens are injected here by [authTokenProvider] when set.
final StateProvider<String?> authTokenProvider =
    StateProvider<String?>((ref) => null);

final Provider<Dio> dioProvider = Provider<Dio>((ref) {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 12),
      receiveTimeout: const Duration(seconds: 30),
      headers: <String, String>{'Accept': 'application/json'},
      validateStatus: (int? status) => status != null && status < 400,
    ),
  );

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (RequestOptions options, RequestInterceptorHandler handler) {
        final String? token = ref.read(authTokenProvider);
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
    ),
  );

  return dio;
});

/// Converts any thrown error into a typed [AppException].
AppException mapDioError(Object error) {
  if (error is DioException) {
    switch (error.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return NetworkException(error);
      case DioExceptionType.badResponse:
        final int? status = error.response?.statusCode;
        if (status != null) return ServerException(status, error);
        return NetworkException(error);
      case DioExceptionType.cancel:
        return const NetworkException('Request cancelled.');
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
      default:
        return NetworkException(error);
    }
  }
  return NetworkException(error);
}
