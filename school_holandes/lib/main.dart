import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/app/app.dart';
import 'package:school_holandes/app/app_dependencies.dart';
import 'package:school_holandes/app/routes/app_routes.dart';
import 'package:school_holandes/core/config/app_config.dart';
import 'package:school_holandes/core/notifications/firebase_push_messaging_service.dart';
import 'package:school_holandes/core/notifications/push_messaging_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final pushService = await _createPushService();
  final dependencies = AppDependencies.create(pushService: pushService);
  final initialRoute = await _initialRoute(dependencies);

  runApp(SchoolApp(dependencies: dependencies, initialRoute: initialRoute));
}

Future<PushMessagingService?> _createPushService() async {
  if (!AppConfig.useRealPush) return null;
  return FirebasePushMessagingService.initialize();
}

Future<String> _initialRoute(AppDependencies dependencies) async {
  final launchRoute = PlatformDispatcher.instance.defaultRouteName;
  if (Uri.parse(launchRoute).path == AppRoutes.resetPassword) {
    return launchRoute;
  }
  if (!await dependencies.hasSessionUseCase()) return AppRoutes.login;
  if (await dependencies.isTeacherSessionUseCase()) {
    return AppRoutes.teacherHome;
  }
  if (await dependencies.isRegentSessionUseCase()) {
    return AppRoutes.regentHome;
  }
  return AppRoutes.home;
}
