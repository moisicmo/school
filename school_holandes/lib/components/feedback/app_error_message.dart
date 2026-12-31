import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/core/theme/app_typography.dart';

class AppErrorMessage extends StatelessWidget {
  const AppErrorMessage({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Text(message, style: AppTypography.error);
  }
}
