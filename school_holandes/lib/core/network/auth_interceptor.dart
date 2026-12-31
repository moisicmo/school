import 'package:dio/dio.dart';
import 'package:school_holandes/core/constants/api_constants.dart';
import 'package:school_holandes/core/storage/token_storage.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor(this._tokenStorage);

  final TokenStorage _tokenStorage;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _tokenStorage.readAccessToken();
    if (token != null) {
      options.headers.putIfAbsent(
        ApiConstants.authorizationHeader,
        () => '${ApiConstants.bearerPrefix}$token',
      );
    }
    handler.next(options);
  }
}
