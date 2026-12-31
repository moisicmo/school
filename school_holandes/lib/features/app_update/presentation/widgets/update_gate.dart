import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/core/utils/web_pages.dart';
import 'package:school_holandes/features/app_update/domain/entities/app_requirement.dart';
import 'package:school_holandes/features/app_update/domain/usecases/check_required_update_use_case.dart';
import 'package:school_holandes/features/app_update/presentation/screens/update_required_screen.dart';

class UpdateGate extends StatefulWidget {
  const UpdateGate({
    super.key,
    required this.checkRequiredUpdate,
    required this.child,
  });

  final CheckRequiredUpdateUseCase checkRequiredUpdate;
  final Widget child;

  @override
  State<UpdateGate> createState() => _UpdateGateState();
}

class _UpdateGateState extends State<UpdateGate> {
  late final AppLifecycleListener _lifecycle;
  AppRequirement? _requirement;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _check);
    _check();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _check() async {
    final requirement = await widget.checkRequiredUpdate();
    if (!mounted) return;
    setState(() => _requirement = requirement);
  }

  @override
  Widget build(BuildContext context) {
    final requirement = _requirement;
    if (requirement == null) return widget.child;

    return UpdateRequiredScreen(
      onUpdate: () => WebPages.openExternal(requirement.storeUrl),
    );
  }
}
