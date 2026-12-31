import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/app/app.dart';
import 'package:school_holandes/app/routes/app_routes.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/features/auth/data/datasources/fake_auth_data.dart';

import 'support/in_memory.dart';

const _wait = Duration(seconds: 1);

Future<InMemoryTokenStorage> _open(
  WidgetTester tester,
  String route, {
  String? token,
}) async {
  final storage = InMemoryTokenStorage()..accessToken = token;
  await tester.pumpWidget(
    SchoolApp(dependencies: testDependencies(storage), initialRoute: route),
  );
  await tester.pumpAndSettle(_wait);
  return storage;
}

Future<void> _login(WidgetTester tester, String username, String password) async {
  await tester.enterText(find.byType(TextFormField).at(0), username);
  await tester.enterText(find.byType(TextFormField).at(1), password);
  await tester.tap(find.text(AppStrings.loginButton));
  await tester.pumpAndSettle(_wait);
}

void main() {
  testWidgets('a saved session does not leave the login underneath', (
    tester,
  ) async {
    await _open(tester, AppRoutes.home, token: 'token');

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    expect(navigator.canPop(), isFalse);
  });

  testWidgets('the device limit lets the user close a session', (tester) async {
    final storage = await _open(tester, AppRoutes.login);

    await _login(tester, FakeAuthData.limitedUsername, FakeAuthData.password);
    expect(find.text(AppStrings.deviceLimitTitle), findsOneWidget);

    await tester.tap(find.text('Samsung Galaxy A15'));
    await tester.pumpAndSettle(_wait);

    expect(storage.accessToken, FakeAuthData.accessToken);
  });

  testWidgets('leaving an attendance list with marks asks first', (
    tester,
  ) async {
    await _open(tester, AppRoutes.login);
    await _login(tester, FakeAuthData.teacherUsername, FakeAuthData.password);

    await tester.tap(find.text(AppStrings.classPending).first);
    await tester.pumpAndSettle(_wait);
    await tester.tap(find.text(AppStrings.markAbsent).first);
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.discardAttendanceTitle), findsOneWidget);
  });

  testWidgets('going back while the list is saving keeps the home', (
    tester,
  ) async {
    await _open(tester, AppRoutes.login);
    await _login(tester, FakeAuthData.teacherUsername, FakeAuthData.password);

    await tester.tap(find.text(AppStrings.classPending).first);
    await tester.pumpAndSettle(_wait);
    await tester.tap(find.text(AppStrings.saveList));
    await tester.pump();
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pop();
    await tester.pumpAndSettle(_wait);

    expect(find.text(AppStrings.myClassesToday), findsOneWidget);
  });
}
