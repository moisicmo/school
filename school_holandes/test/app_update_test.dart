import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_holandes/app/app.dart';
import 'package:school_holandes/app/routes/app_routes.dart';
import 'package:school_holandes/core/config/app_config.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/features/app_update/domain/entities/app_requirement.dart';

import 'support/in_memory.dart';

void main() {
  test('compares versions number by number', () {
    const requirement = AppRequirement(minimumVersion: '1.2.0', storeUrl: '');

    expect(requirement.isOutdated('1.1.9'), isTrue);
    expect(requirement.isOutdated('1.2.0'), isFalse);
    expect(requirement.isOutdated('1.10.0'), isFalse);
  });

  test('the version constant matches pubspec', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();

    expect(pubspec, contains('version: ${AppConfig.appVersion}+'));
  });

  testWidgets('blocks an outdated app', (tester) async {
    await tester.pumpWidget(
      SchoolApp(
        dependencies: testDependencies(
          InMemoryTokenStorage(),
          minimumVersion: '99.0.0',
        ),
        initialRoute: AppRoutes.login,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.updateRequiredTitle), findsOneWidget);
    expect(find.text(AppStrings.loginButton), findsNothing);
  });
}
