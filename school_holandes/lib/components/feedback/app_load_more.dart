import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/buttons/app_text_button.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';

class AppLoadMore extends StatelessWidget {
  const AppLoadMore({
    super.key,
    required this.hasMore,
    required this.isLoading,
    required this.onPressed,
  });

  final bool hasMore;
  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    if (!hasMore) return const SizedBox.shrink();
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Center(
          child: SizedBox(
            width: AppSizes.loader,
            height: AppSizes.loader,
            child: CircularProgressIndicator(
              strokeWidth: AppSizes.loaderStroke,
            ),
          ),
        ),
      );
    }
    return AppTextButton(label: AppStrings.loadMore, onPressed: onPressed);
  }
}
