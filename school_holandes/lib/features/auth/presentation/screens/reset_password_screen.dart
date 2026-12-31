import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/app/routes/app_routes.dart';
import 'package:school_holandes/components/buttons/app_primary_button.dart';
import 'package:school_holandes/components/feedback/app_error_message.dart';
import 'package:school_holandes/components/feedback/app_feature_icon.dart';
import 'package:school_holandes/components/feedback/app_requirement_row.dart';
import 'package:school_holandes/components/inputs/app_password_field.dart';
import 'package:school_holandes/components/navigation/app_back_bar.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/core/utils/validators.dart';
import 'package:school_holandes/features/auth/domain/entities/password_policy.dart';
import 'package:school_holandes/features/auth/domain/usecases/confirm_password_recovery_use_case.dart';
import 'package:school_holandes/features/auth/presentation/controllers/reset_password_controller.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({
    super.key,
    required this.confirmPasswordRecoveryUseCase,
    required this.token,
  });

  final ConfirmPasswordRecoveryUseCase confirmPasswordRecoveryUseCase;
  final String token;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _newController = TextEditingController();
  final _repeatController = TextEditingController();
  late final ResetPasswordController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ResetPasswordController(
      confirmPasswordRecovery: widget.confirmPasswordRecoveryUseCase,
      token: widget.token,
    );
    _newController.addListener(_refresh);
  }

  @override
  void dispose() {
    _newController.removeListener(_refresh);
    _controller.dispose();
    _newController.dispose();
    _repeatController.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  String? _validateNew(String? value) {
    final required = Validators.required(value);
    if (required != null) return required;
    if (!PasswordPolicy.isValid(value!)) return AppStrings.passwordTooWeak;
    return null;
  }

  String? _validateRepeat(String? value) {
    final required = Validators.required(value);
    if (required != null) return required;
    if (value != _newController.text) return AppStrings.passwordsDoNotMatch;
    return null;
  }

  void _goToLogin() {
    Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(context);
    final success = await _controller.submit(_newController.text);
    if (!mounted || !success) return;

    messenger.showSnackBar(
      const SnackBar(content: Text(AppStrings.passwordResetDone)),
    );
    _goToLogin();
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
                  title: AppStrings.resetPasswordTitle,
                  onBack: _goToLogin,
                ),
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: _controller,
                builder: (context, _) => _buildForm(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    final newPassword = _newController.text;
    final errorMessage = _controller.errorMessage;
    final enabled = !_controller.isLoading;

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
                  child: AppFeatureIcon(icon: Icons.lock_outline),
                ),
                const SizedBox(height: AppSpacing.cozy),
                const Text(
                  AppStrings.resetPasswordHeading,
                  style: AppTypography.screenTitle,
                ),
                const Text(
                  AppStrings.resetPasswordSubtitle,
                  style: AppTypography.body,
                ),
                const SizedBox(height: AppSpacing.cozy),
                AppPasswordField(
                  label: AppStrings.newPasswordLabel,
                  controller: _newController,
                  validator: _validateNew,
                  textInputAction: TextInputAction.next,
                  enabled: enabled,
                ),
                const SizedBox(height: AppSpacing.cozy),
                AppPasswordField(
                  label: AppStrings.repeatPasswordLabel,
                  controller: _repeatController,
                  validator: _validateRepeat,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  enabled: enabled,
                ),
                const SizedBox(height: AppSpacing.cozy),
                AppRequirementRow(
                  label: AppStrings.passwordMinLength(PasswordPolicy.minLength),
                  met: PasswordPolicy.hasMinLength(newPassword),
                ),
                const SizedBox(height: AppSpacing.xxs),
                AppRequirementRow(
                  label: AppStrings.passwordNeedsDigit,
                  met: PasswordPolicy.hasDigit(newPassword),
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
              label: AppStrings.savePassword,
              onPressed: _submit,
              isLoading: _controller.isLoading,
            ),
          ),
        ],
      ),
    );
  }
}
