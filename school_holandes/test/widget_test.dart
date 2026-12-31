import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/app/app.dart';
import 'package:school_holandes/app/app_dependencies.dart';
import 'package:school_holandes/app/routes/app_routes.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/constants/storage_keys.dart';
import 'package:school_holandes/core/storage/flags_storage.dart';
import 'package:school_holandes/core/storage/token_storage.dart';
import 'package:school_holandes/features/auth/data/datasources/fake_auth_data.dart';
import 'package:school_holandes/features/parent/data/datasources/fake_parent_data.dart';

class InMemoryTokenStorage implements TokenStorage {
  String? accessToken;
  String? refreshToken;

  @override
  Future<String?> readAccessToken() async => accessToken;

  @override
  Future<String?> readRefreshToken() async => refreshToken;

  @override
  Future<void> save({required String accessToken, String? refreshToken}) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
  }

  @override
  Future<void> clear() async {
    accessToken = null;
    refreshToken = null;
  }
}

class InMemoryFlagsStorage implements FlagsStorage {
  final Map<String, bool> _values = {StorageKeys.notificationsPrompted: true};

  @override
  Future<bool> read(String key) async => _values[key] ?? false;

  @override
  Future<void> write(String key, {required bool value}) async {
    _values[key] = value;
  }
}

AppDependencies _dependencies(TokenStorage storage) {
  return AppDependencies.create(
    tokenStorage: storage,
    flagsStorage: InMemoryFlagsStorage(),
  );
}

Future<void> _login(
  WidgetTester tester, {
  required String username,
  required String password,
}) async {
  await tester.enterText(find.byType(TextFormField).at(0), username);
  await tester.enterText(find.byType(TextFormField).at(1), password);
  await tester.tap(find.text(AppStrings.loginButton));
  await tester.pump();
  await tester.pump(FakeAuthData.latency);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('login with valid credentials stores the tokens', (tester) async {
    final storage = InMemoryTokenStorage();
    final dependencies = _dependencies(storage);

    await tester.pumpWidget(
      SchoolApp(dependencies: dependencies, initialRoute: AppRoutes.login),
    );
    await _login(
      tester,
      username: FakeAuthData.username,
      password: FakeAuthData.password,
    );

    final firstName = FakeParentData.guardianFullName.split(' ').first;
    expect(storage.accessToken, FakeAuthData.accessToken);
    expect(storage.refreshToken, FakeAuthData.refreshToken);
    expect(find.text(AppStrings.greeting(firstName)), findsOneWidget);
  });

  testWidgets('login with wrong credentials shows an error', (tester) async {
    final storage = InMemoryTokenStorage();
    final dependencies = _dependencies(storage);

    await tester.pumpWidget(
      SchoolApp(dependencies: dependencies, initialRoute: AppRoutes.login),
    );
    await _login(
      tester,
      username: FakeAuthData.username,
      password: '${FakeAuthData.password}${FakeAuthData.password}',
    );

    expect(storage.accessToken, isNull);
    expect(find.text(AppStrings.invalidCredentials), findsOneWidget);
  });
}
