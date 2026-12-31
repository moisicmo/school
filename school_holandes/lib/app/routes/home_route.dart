import 'package:school_holandes/app/routes/app_routes.dart';
import 'package:school_holandes/features/auth/domain/entities/user_role.dart';

class HomeRoute {
  const HomeRoute._();

  static String forRoles(List<UserRole> roles) {
    if (roles.contains(UserRole.teacher)) return AppRoutes.teacherHome;
    if (roles.contains(UserRole.regent)) return AppRoutes.regentHome;
    return AppRoutes.home;
  }
}
