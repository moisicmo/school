import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/app/routes/app_routes.dart';
import 'package:school_holandes/components/navigation/app_bottom_nav.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/features/teacher/domain/entities/class_slot.dart';
import 'package:school_holandes/features/teacher/domain/usecases/get_class_students_use_case.dart';
import 'package:school_holandes/features/teacher/domain/usecases/get_classes_use_case.dart';
import 'package:school_holandes/features/teacher/domain/usecases/get_teacher_profile_use_case.dart';
import 'package:school_holandes/features/teacher/domain/usecases/register_missing_task_use_case.dart';
import 'package:school_holandes/features/teacher/presentation/controllers/missing_tasks_controller.dart';
import 'package:school_holandes/features/teacher/presentation/controllers/teacher_classes_controller.dart';
import 'package:school_holandes/features/teacher/presentation/controllers/teacher_profile_controller.dart';
import 'package:school_holandes/features/teacher/presentation/screens/class_slot_args.dart';
import 'package:school_holandes/features/teacher/presentation/screens/teacher_classes_tab.dart';
import 'package:school_holandes/features/teacher/presentation/screens/teacher_tasks_tab.dart';

class TeacherShellScreen extends StatefulWidget {
  const TeacherShellScreen({
    super.key,
    required this.getClassesUseCase,
    required this.getClassStudentsUseCase,
    required this.registerMissingTaskUseCase,
    required this.getTeacherProfileUseCase,
  });

  final GetClassesUseCase getClassesUseCase;
  final GetClassStudentsUseCase getClassStudentsUseCase;
  final RegisterMissingTaskUseCase registerMissingTaskUseCase;
  final GetTeacherProfileUseCase getTeacherProfileUseCase;

  @override
  State<TeacherShellScreen> createState() => _TeacherShellScreenState();
}

class _TeacherShellScreenState extends State<TeacherShellScreen> {
  static const _classesIndex = 0;

  late final TeacherClassesController _classesController;
  late final MissingTasksController _tasksController;
  late final TeacherProfileController _profileController;
  int _selectedIndex = _classesIndex;
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _classesController = TeacherClassesController(
      getClasses: widget.getClassesUseCase,
    )..load();
    _tasksController = MissingTasksController(
      getClasses: widget.getClassesUseCase,
      getClassStudents: widget.getClassStudentsUseCase,
      registerMissingTask: widget.registerMissingTaskUseCase,
    )..load();
    _profileController = TeacherProfileController(
      getProfile: widget.getTeacherProfileUseCase,
    )..load();
    _lifecycleListener = AppLifecycleListener(
      onResume: _classesController.refresh,
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    _classesController.dispose();
    _tasksController.dispose();
    _profileController.dispose();
    super.dispose();
  }

  String get _caption {
    final profile = _profileController.profile;
    if (profile == null) return AppStrings.teacherRole;
    return '${profile.fullName} · ${AppStrings.teacherRole}';
  }

  Future<void> _openSlot(ClassSlot slot) async {
    final route = slot.isTaken
        ? AppRoutes.teacherTakenList
        : AppRoutes.teacherAttendance;
    await Navigator.of(context).pushNamed(
      route,
      arguments: ClassSlotArgs(slot: slot),
    );
    if (!mounted) return;
    _classesController.load(silent: true);
    _tasksController.load();
  }

  void _openProfile() {
    final profile = _profileController.profile;
    if (profile == null) _profileController.load();
    Navigator.of(context).pushNamed(
      AppRoutes.teacherProfile,
      arguments: profile,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: ListenableBuilder(
        listenable: _profileController,
        builder: (context, _) {
          return IndexedStack(
            index: _selectedIndex,
            children: [
              TeacherClassesTab(
                controller: _classesController,
                caption: _caption,
                onOpenSlot: _openSlot,
                onOpenProfile: _openProfile,
              ),
              TeacherTasksTab(controller: _tasksController, caption: _caption),
            ],
          );
        },
      ),
      bottomNavigationBar: AppBottomNav(
        items: const [
          AppNavItem(icon: Icons.checklist, label: AppStrings.navClasses),
          AppNavItem(icon: Icons.edit_outlined, label: AppStrings.navTasks),
        ],
        selectedIndex: _selectedIndex,
        onSelected: (index) => setState(() => _selectedIndex = index),
      ),
    );
  }
}
