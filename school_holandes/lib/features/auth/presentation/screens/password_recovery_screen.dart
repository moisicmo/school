import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/buttons/app_primary_button.dart';
import 'package:school_holandes/components/feedback/app_error_message.dart';
import 'package:school_holandes/components/feedback/app_feature_icon.dart';
import 'package:school_holandes/components/inputs/app_text_field.dart';
import 'package:school_holandes/components/navigation/app_back_bar.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/core/utils/validators.dart';
import 'package:school_holandes/features/auth/domain/usecases/request_password_recovery_use_case.dart';
import 'package:school_holandes/features/auth/presentation/controllers/password_recovery_controller.dart';

class PasswordRecoveryScreen extends StatefulWidget {
  const PasswordRecoveryScreen({
    super.key,
    required this.requestPasswordRecoveryUseCase,
  });

  final RequestPasswordRecoveryUseCase requestPasswordRecoveryUseCase;

  @override
  State<PasswordRecoveryScreen> createState() => _PasswordRecoveryScreenState();
}

class _PasswordRecoveryScreenState extends State<PasswordRecoveryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  late final PasswordRecoveryController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PasswordRecoveryController(
      requestRecovery: widget.requestPasswordRecoveryUseCase,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _close() => Navigator.of(context).pop();

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await _controller.submit(_emailController.text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.sm,
                AppSpacing.xs,
                AppSpacing.sm,
                0,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: AppBackBar(
                  title: AppStrings.recoveryTitle,
                  onBack: _close,
                ),
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: _controller,
                builder: (context, _) =>
                    _controller.isSent ? _buildSent() : _buildForm(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    final errorMessage = _controller.errorMessage;

    return Form(
      key: _formKey,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                0,
              ),
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: AppFeatureIcon(icon: Icons.mail_outline),
                ),
                const SizedBox(height: AppSpacing.cozy),
                const Text(
                  AppStrings.forgotPasswordQuestion,
                  style: AppTypography.screenTitle,
                ),
                const SizedBox(height: AppSpacing.xs),
                const Text(
                  AppStrings.recoveryBody,
                  style: AppTypography.body,
                ),
                const SizedBox(height: AppSpacing.cozy),
                AppTextField(
                  label: AppStrings.emailLabel,
                  icon: Icons.mail_outline,
                  controller: _emailController,
                  validator: Validators.email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  autofillHints: const [AutofillHints.email],
                  enabled: !_controller.isLoading,
                ),
                if (errorMessage != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  AppErrorMessage(message: errorMessage),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: AppPrimaryButton(
              label: AppStrings.sendLink,
              onPressed: _submit,
              isLoading: _controller.isLoading,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSent() {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              0,
            ),
            children: [
              const Align(
                alignment: Alignment.centerLeft,
                child: AppFeatureIcon(icon: Icons.mark_email_read_outlined),
              ),
              const SizedBox(height: AppSpacing.cozy),
              const Text(
                AppStrings.recoverySentTitle,
                style: AppTypography.screenTitle,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                AppStrings.recoverySentBody(_emailController.text.trim()),
                style: AppTypography.body,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xs,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          child: AppPrimaryButton(
            label: AppStrings.backToLogin,
            onPressed: _close,
          ),
        ),
      ],
    );
  }
}
