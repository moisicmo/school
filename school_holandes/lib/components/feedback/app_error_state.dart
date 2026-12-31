import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/buttons/app_primary_button.dart';
import 'package:school_holandes/components/feedback/app_error_message.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';

class AppErrorState extends StatelessWidget {
  const AppErrorState({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppErrorMessage(message: AppStrings.loadError),
          const SizedBox(height: AppSpacing.md),
          AppPrimaryButton(label: AppStrings.retry, onPressed: onRetry),
        ],
      ),
    );
  }
}
