import 'package:dio/dio.dart';
import 'package:school_holandes/core/constants/api_constants.dart';
import 'package:school_holandes/core/network/api_exception.dart';
import 'package:school_holandes/core/network/auth_interceptor.dart';
import 'package:school_holandes/core/network/token_refresh_interceptor.dart';
import 'package:school_holandes/core/storage/token_storage.dart';

typedef JsonMap = Map<String, dynamic>;

class ApiClient {
  ApiClient({
    required TokenStorage tokenStorage,
    Future<void> Function()? onSessionExpired,
    Dio? dio,
    Dio? refreshDio,
  }) : _dio = dio ?? Dio(_defaultOptions.copyWith()) {
    _dio.interceptors.add(AuthInterceptor(tokenStorage));
    _dio.interceptors.add(
      TokenRefreshInterceptor(
        plainDio: refreshDio ?? Dio(_defaultOptions.copyWith()),
        tokenStorage: tokenStorage,
        onSessionExpired: onSessionExpired ?? _ignoreExpiry,
      ),
    );
  }

  static Future<void> _ignoreExpiry() async {}

  static final _defaultOptions = BaseOptions(
    baseUrl: ApiConstants.baseUrl,
    connectTimeout: ApiConstants.connectTimeout,
    receiveTimeout: ApiConstants.receiveTimeout,
    headers: {ApiConstants.contentTypeHeader: ApiConstants.jsonContentType},
  );

  final Dio _dio;

  Future<JsonMap> get(String path, {JsonMap? queryParameters}) {
    return _send<JsonMap>(
      () => _dio.get<JsonMap>(path, queryParameters: queryParameters),
      const {},
    );
  }

  Future<List<dynamic>> getList(String path, {JsonMap? queryParameters}) {
    return _send<List<dynamic>>(
      () => _dio.get<List<dynamic>>(path, queryParameters: queryParameters),
      const [],
    );
  }

  Future<JsonMap> post(
    String path, {
    Object? body,
    Map<String, dynamic>? headers,
  }) {
    final options = headers == null ? null : Options(headers: headers);
    return _send<JsonMap>(
      () => _dio.post<JsonMap>(path, data: body, options: options),
      const {},
    );
  }

  Future<JsonMap> put(String path, {Object? body}) {
    return _send<JsonMap>(() => _dio.put<JsonMap>(path, data: body), const {});
  }

  Future<JsonMap> delete(String path) {
    return _send<JsonMap>(() => _dio.delete<JsonMap>(path), const {});
  }

  Future<T> _send<T>(
    Future<Response<T>> Function() request,
    T emptyValue,
  ) async {
    try {
      final response = await request();
      return response.data ?? emptyValue;
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
