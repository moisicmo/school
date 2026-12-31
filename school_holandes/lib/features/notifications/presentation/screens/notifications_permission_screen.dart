import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/buttons/app_primary_button.dart';
import 'package:school_holandes/components/buttons/app_text_button.dart';
import 'package:school_holandes/core/constants/app_assets.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/core/utils/route_context.dart';
import 'package:school_holandes/features/notifications/domain/usecases/enable_notifications_use_case.dart';
import 'package:school_holandes/features/notifications/domain/usecases/skip_notifications_use_case.dart';
import 'package:school_holandes/features/notifications/presentation/controllers/notifications_permission_controller.dart';

class NotificationsPermissionScreen extends StatefulWidget {
  const NotificationsPermissionScreen({
    super.key,
    required this.enableNotificationsUseCase,
    required this.skipNotificationsUseCase,
  });

  final EnableNotificationsUseCase enableNotificationsUseCase;
  final SkipNotificationsUseCase skipNotificationsUseCase;

  @override
  State<NotificationsPermissionScreen> createState() =>
      _NotificationsPermissionScreenState();
}

class _NotificationsPermissionScreenState
    extends State<NotificationsPermissionScreen> {
  late final NotificationsPermissionController _controller;

  @override
  void initState() {
    super.initState();
    _controller = NotificationsPermissionController(
      enableNotifications: widget.enableNotificationsUseCase,
      skipNotifications: widget.skipNotificationsUseCase,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _enable() async {
    await _controller.enable();
    if (mounted && context.isOnCurrentRoute) Navigator.of(context).pop();
  }

  Future<void> _skip() async {
    await _controller.skip();
    if (mounted && context.isOnCurrentRoute) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            return LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Column(
                      children: [
                        Expanded(child: _buildMessage()),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.lg,
                            AppSpacing.xs,
                            AppSpacing.lg,
                            AppSpacing.md,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AppPrimaryButton(
                                label: AppStrings.allowNotifications,
                                isLoading: _controller.isLoading,
                                onPressed: _enable,
                              ),
                              const SizedBox(height: AppSpacing.tight),
                              AppTextButton(
                                label: AppStrings.notNow,
                                onPressed: _controller.isLoading ? null : _skip,
                              ),
                              const SizedBox(height: AppSpacing.tight),
                              const Text(
                                AppStrings.notificationsFallback,
                                textAlign: TextAlign.center,
                                style: AppTypography.footnote,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildMessage() {
    return const Padding(
      padding: EdgeInsets.all(AppSpacing.xl + AppSpacing.xxs),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image(
            image: AssetImage(AppAssets.crest),
            height: AppSizes.promptLogo,
            semanticLabel: AppStrings.crestLabel,
          ),
          SizedBox(height: AppSpacing.md),
          Text(
            AppStrings.notificationsPromptTitle,
            textAlign: TextAlign.center,
            style: AppTypography.screenTitle,
          ),
          SizedBox(height: AppSpacing.md),
          Text(
            AppStrings.notificationsPromptBody,
            textAlign: TextAlign.center,
            style: AppTypography.body,
          ),
        ],
      ),
    );
  }
}
