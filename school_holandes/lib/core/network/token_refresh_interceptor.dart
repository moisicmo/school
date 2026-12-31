import 'package:dio/dio.dart';
import 'package:school_holandes/core/constants/api_constants.dart';
import 'package:school_holandes/core/storage/token_storage.dart';

enum _RenewOutcome { renewed, rejected, unreachable }

class TokenRefreshInterceptor extends QueuedInterceptor {
  TokenRefreshInterceptor({
    required this._plainDio,
    required this._tokenStorage,
    required this._onSessionExpired,
  });

  static const _accessTokenKey = 'tokenAcceso';
  static const _refreshTokenKey = 'tokenRenovacion';
  static const _refreshBodyKey = 'tokenRenovacion';

  final Dio _plainDio;
  final TokenStorage _tokenStorage;
  final Future<void> Function() _onSessionExpired;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (!_isRefreshable(err)) {
      handler.next(err);
      return;
    }

    final refreshToken = await _tokenStorage.readRefreshToken();
    if (refreshToken == null) {
      await _expire(err);
      handler.next(err);
      return;
    }

    final options = err.requestOptions;
    final sentHeader = options.headers[ApiConstants.authorizationHeader];
    final currentToken = await _tokenStorage.readAccessToken();
    final alreadyRenewed =
        currentToken != null &&
        sentHeader != '${ApiConstants.bearerPrefix}$currentToken';

    if (!alreadyRenewed) {
      final outcome = await _renew(refreshToken);
      if (outcome == _RenewOutcome.rejected) {
        await _expire(err);
        handler.next(err);
        return;
      }
      if (outcome == _RenewOutcome.unreachable) {
        handler.next(err);
        return;
      }
    }

    if (options.data is FormData) {
      handler.next(err);
      return;
    }

    await _retry(options, err, handler);
  }

  bool _isRefreshable(DioException err) {
    final isUnauthorized =
        err.response?.statusCode == ApiConstants.unauthorizedStatus;
    final isAuthPath = err.requestOptions.path.startsWith(
      ApiConstants.authPathPrefix,
    );
    return isUnauthorized && (!isAuthPath || _isLogout(err));
  }

  bool _isLogout(DioException err) {
    return err.requestOptions.path == ApiConstants.logoutEndpoint;
  }

  Future<_RenewOutcome> _renew(String refreshToken) async {
    try {
      final response = await _plainDio.post<Map<String, dynamic>>(
        ApiConstants.refreshEndpoint,
        data: {_refreshBodyKey: refreshToken},
      );
      final body = response.data;
      final accessToken = body?[_accessTokenKey] as String?;
      if (accessToken == null) return _RenewOutcome.rejected;

      await _tokenStorage.save(
        accessToken: accessToken,
        refreshToken: body?[_refreshTokenKey] as String?,
      );
      return _RenewOutcome.renewed;
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      return status == ApiConstants.unauthorizedStatus
          ? _RenewOutcome.rejected
          : _RenewOutcome.unreachable;
    }
  }

  Future<void> _retry(
    RequestOptions options,
    DioException original,
    ErrorInterceptorHandler handler,
  ) async {
    final token = await _tokenStorage.readAccessToken();
    options.headers[ApiConstants.authorizationHeader] =
        '${ApiConstants.bearerPrefix}$token';

    try {
      handler.resolve(await _plainDio.fetch<dynamic>(options));
    } on DioException catch (error) {
      handler.next(error);
    }
  }

  Future<void> _expire(DioException err) async {
    if (_isLogout(err)) return;
    await _tokenStorage.clear();
    await _onSessionExpired();
  }
}
