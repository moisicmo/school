import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_holandes/core/network/api_client.dart';
import 'package:school_holandes/core/network/api_exception.dart';
import 'package:school_holandes/core/storage/token_storage.dart';

class _MemoryTokens implements TokenStorage {
  _MemoryTokens(this.access, this.refresh);

  String? access;
  String? refresh;

  @override
  Future<String?> readAccessToken() async => access;

  @override
  Future<String?> readRefreshToken() async => refresh;

  @override
  Future<void> save({required String accessToken, String? refreshToken}) async {
    access = accessToken;
    refresh = refreshToken ?? refresh;
  }

  @override
  Future<void> clear() async {
    access = null;
    refresh = null;
  }
}

class _ScriptedAdapter implements HttpClientAdapter {
  _ScriptedAdapter({required this.refreshAccepted});

  final bool refreshAccepted;
  int refreshCalls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path == '/auth/renovar') {
      refreshCalls++;
      return refreshAccepted
          ? _json(200, {'tokenAcceso': 'new', 'tokenRenovacion': 'new-refresh'})
          : _json(401, {'codigo': 'SESION_CERRADA'});
    }
    final authorized = options.headers['Authorization'] == 'Bearer new';
    return authorized ? _json(200, {'ok': true}) : _json(401, {});
  }

  ResponseBody _json(int status, Map<String, dynamic> body) {
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

ApiClient _client(
  _MemoryTokens tokens,
  _ScriptedAdapter adapter,
  void Function() onExpired,
) {
  return ApiClient(
    tokenStorage: tokens,
    onSessionExpired: () async => onExpired(),
    dio: Dio(BaseOptions(baseUrl: 'http://test'))..httpClientAdapter = adapter,
    refreshDio: Dio(BaseOptions(baseUrl: 'http://test'))
      ..httpClientAdapter = adapter,
  );
}

void main() {
  test('renews the token and retries the request after a 401', () async {
    final tokens = _MemoryTokens('old', 'old-refresh');
    final adapter = _ScriptedAdapter(refreshAccepted: true);
    var expired = false;

    final response = await _client(tokens, adapter, () => expired = true).get(
      '/mi/perfil',
    );

    expect(response['ok'], true);
    expect(tokens.access, 'new');
    expect(tokens.refresh, 'new-refresh');
    expect(adapter.refreshCalls, 1);
    expect(expired, false);
  });

  test('closes the session when the refresh token is rejected', () async {
    final tokens = _MemoryTokens('old', 'old-refresh');
    final adapter = _ScriptedAdapter(refreshAccepted: false);
    var expired = false;

    final request = _client(tokens, adapter, () => expired = true).get(
      '/mi/perfil',
    );

    await expectLater(request, throwsA(isA<ApiException>()));
    expect(expired, true);
    expect(tokens.access, isNull);
  });
}
