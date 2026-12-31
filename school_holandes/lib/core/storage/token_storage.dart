abstract class TokenStorage {
  Future<String?> readAccessToken();

  Future<String?> readRefreshToken();

  Future<void> save({required String accessToken, String? refreshToken});

  Future<void> clear();
}
