import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/app/routes/app_routes.dart';
import 'package:school_holandes/components/buttons/app_circle_icon_button.dart';
import 'package:school_holandes/components/navigation/app_bottom_nav.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/features/auth/domain/usecases/logout_use_case.dart';
import 'package:school_holandes/features/regent/domain/usecases/convert_absences_use_case.dart';
import 'package:school_holandes/features/regent/domain/usecases/get_active_licenses_use_case.dart';
import 'package:school_holandes/features/regent/domain/usecases/get_control_board_use_case.dart';
import 'package:school_holandes/features/regent/domain/usecases/register_license_use_case.dart';
import 'package:school_holandes/features/regent/domain/usecases/search_students_use_case.dart';
import 'package:school_holandes/features/regent/presentation/controllers/control_board_controller.dart';
import 'package:school_holandes/features/regent/presentation/controllers/licenses_controller.dart';
import 'package:school_holandes/features/regent/presentation/screens/regent_licenses_tab.dart';
import 'package:school_holandes/features/regent/presentation/screens/regent_lists_tab.dart';

class RegentShellScreen extends StatefulWidget {
  const RegentShellScreen({
    super.key,
    required this.getControlBoardUseCase,
    required this.getActiveLicensesUseCase,
    required this.searchStudentsUseCase,
    required this.registerLicenseUseCase,
    required this.convertAbsencesUseCase,
    required this.logoutUseCase,
  });

  final GetControlBoardUseCase getControlBoardUseCase;
  final GetActiveLicensesUseCase getActiveLicensesUseCase;
  final SearchStudentsUseCase searchStudentsUseCase;
  final RegisterLicenseUseCase registerLicenseUseCase;
  final ConvertAbsencesUseCase convertAbsencesUseCase;
  final LogoutUseCase logoutUseCase;

  @override
  State<RegentShellScreen> createState() => _RegentShellScreenState();
}

class _RegentShellScreenState extends State<RegentShellScreen> {
  late final ControlBoardController _boardController;
  late final LicensesController _licensesController;
  int _selectedIndex = 0;
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _boardController = ControlBoardController(
      getControlBoard: widget.getControlBoardUseCase,
    )..load();
    _licensesController = LicensesController(
      getActiveLicenses: widget.getActiveLicensesUseCase,
      searchStudents: widget.searchStudentsUseCase,
      registerLicense: widget.registerLicenseUseCase,
      convertAbsences: widget.convertAbsencesUseCase,
    )..load();
    _lifecycleListener = AppLifecycleListener(onResume: _refreshAll);
  }

  void _refreshAll() {
    _boardController.refresh();
    _licensesController.refresh();
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    _boardController.dispose();
    _licensesController.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    final navigator = Navigator.of(context);
    await widget.logoutUseCase();
    navigator.pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          RegentListsTab(
            controller: _boardController,
            headerActions: [
              AppCircleIconButton(
                icon: Icons.logout,
                tooltip: AppStrings.logout,
                onPressed: _logout,
              ),
            ],
          ),
          RegentLicensesTab(controller: _licensesController),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        items: const [
          AppNavItem(icon: Icons.checklist, label: AppStrings.navLists),
          AppNavItem(
            icon: Icons.verified_user_outlined,
            label: AppStrings.navLicenses,
          ),
        ],
        selectedIndex: _selectedIndex,
        onSelected: (index) => setState(() => _selectedIndex = index),
      ),
    );
  }
}
