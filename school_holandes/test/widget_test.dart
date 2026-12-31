import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/app/app.dart';
import 'package:school_holandes/app/routes/app_routes.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/features/auth/data/datasources/fake_auth_data.dart';
import 'package:school_holandes/features/parent/data/datasources/fake_parent_data.dart';

import 'support/in_memory.dart';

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
    final dependencies = testDependencies(storage);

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
    final dependencies = testDependencies(storage);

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
