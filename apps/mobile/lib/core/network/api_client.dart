import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../storage/secure_token_storage.dart';

class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.errorCode = 'UNKNOWN_ERROR',
    this.statusCode,
  });

  final String message;
  final String errorCode;
  final int? statusCode;

  @override
  String toString() => 'ApiException($statusCode, $errorCode): $message';
}

class ApiClient {
  ApiClient({required this._tokenStorage, Dio? dio, this.onSessionExpired})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: AppConfig.apiBaseUrl,
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 12),
              headers: const {'Content-Type': 'application/json'},
            ),
          ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          if (options.extra['skipAuth'] != true) {
            final tokens = await _tokenStorage.read();
            if (tokens.hasAccessToken) {
              options.headers['Authorization'] = 'Bearer ${tokens.accessToken}';
            }
          }
          handler.next(options);
        },
        onError: (err, handler) async {
          final status = err.response?.statusCode;
          final alreadyRetried = err.requestOptions.extra['retried'] == true;
          final skipAuth = err.requestOptions.extra['skipAuth'] == true;

          if (status == 401 && !alreadyRetried && !skipAuth) {
            final refreshed = await _tryRefreshToken();
            if (refreshed != null) {
              err.requestOptions.extra['retried'] = true;
              err.requestOptions.headers['Authorization'] = 'Bearer $refreshed';
              try {
                final response = await _dio.fetch<dynamic>(err.requestOptions);
                handler.resolve(response);
                return;
              } on DioException catch (retryErr) {
                handler.next(retryErr);
                return;
              }
            } else {
              onSessionExpired?.call();
            }
          }
          handler.next(err);
        },
      ),
    );
  }

  final TokenStorage _tokenStorage;
  final Dio _dio;
  final void Function()? onSessionExpired;

  Dio get raw => _dio;

  Future<String?> _tryRefreshToken() async {
    final stored = await _tokenStorage.read();
    if (stored.actorType != 'user' ||
        stored.refreshToken == null ||
        stored.refreshToken!.isEmpty) {
      return null;
    }

    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refreshToken': stored.refreshToken},
        options: Options(extra: const {'skipAuth': true}),
      );
      final data = response.data;
      if (data == null) return null;
      final newAccess = data['accessToken'] as String?;
      final newRefresh = data['refreshToken'] as String?;
      if (newAccess == null || newRefresh == null) return null;

      await _tokenStorage.write(
        StoredSessionTokens(
          accessToken: newAccess,
          refreshToken: newRefresh,
          actorType: 'user',
          actorId: stored.actorId,
          displayName: stored.displayName,
          email: stored.email,
        ),
      );
      return newAccess;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool skipAuth = false,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: queryParameters,
        options: Options(extra: {'skipAuth': skipAuth}),
      );
      return res.data ?? <String, dynamic>{};
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Object? data,
    bool skipAuth = false,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        path,
        data: data,
        options: Options(extra: {'skipAuth': skipAuth}),
      );
      return res.data ?? <String, dynamic>{};
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  Future<Map<String, dynamic>> patch(String path, {Object? data}) async {
    try {
      final res = await _dio.patch<Map<String, dynamic>>(path, data: data);
      return res.data ?? <String, dynamic>{};
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  static ApiException mapDioError(DioException err) {
    final status = err.response?.statusCode;
    final body = err.response?.data;
    if (body is Map<String, dynamic>) {
      final message =
          body['message']?.toString() ??
          'Something went wrong. Please try again.';
      final code = body['errorCode']?.toString() ?? 'API_ERROR';
      return ApiException(
        message: message,
        errorCode: code,
        statusCode: status,
      );
    }
    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionError) {
      return const ApiException(
        message:
            'Could not reach the server. Check your internet connection and try again.',
        errorCode: 'NETWORK_ERROR',
      );
    }
    return ApiException(
      message: 'Request failed. Please try again.',
      errorCode: 'HTTP_ERROR',
      statusCode: status,
    );
  }
}
