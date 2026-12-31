import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/app/app_dependencies.dart';
import 'package:school_holandes/app/routes/app_router.dart';
import 'package:school_holandes/app/routes/app_routes.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_theme.dart';
import 'package:school_holandes/features/app_update/presentation/widgets/update_gate.dart';

class SchoolApp extends StatefulWidget {
  const SchoolApp({
    super.key,
    required this.dependencies,
    required this.initialRoute,
  });

  final AppDependencies dependencies;
  final String initialRoute;

  @override
  State<SchoolApp> createState() => _SchoolAppState();
}

class _SchoolAppState extends State<SchoolApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    widget.dependencies.sessionExpired.addListener(_onSessionExpired);
  }

  @override
  void dispose() {
    widget.dependencies.sessionExpired.removeListener(_onSessionExpired);
    super.dispose();
  }

  void _onSessionExpired() {
    _navigatorKey.currentState?.pushNamedAndRemoveUntil(
      AppRoutes.login,
      (_) => false,
    );
    _messengerKey.currentState?.showSnackBar(
      const SnackBar(content: Text(AppStrings.sessionExpired)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final router = AppRouter(widget.dependencies);

    return MaterialApp(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      builder: (context, child) => UpdateGate(
        checkRequiredUpdate: widget.dependencies.checkRequiredUpdateUseCase,
        child: child!,
      ),
      navigatorKey: _navigatorKey,
      scaffoldMessengerKey: _messengerKey,
      initialRoute: widget.initialRoute,
      onGenerateRoute: router.onGenerateRoute,
      onGenerateInitialRoutes: (route) => [
        router.onGenerateRoute(RouteSettings(name: route)),
      ],
    );
  }
}
