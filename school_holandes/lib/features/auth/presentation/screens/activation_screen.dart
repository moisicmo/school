import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/app/routes/home_route.dart';
import 'package:school_holandes/components/buttons/app_primary_button.dart';
import 'package:school_holandes/components/feedback/app_error_message.dart';
import 'package:school_holandes/components/feedback/app_requirement_row.dart';
import 'package:school_holandes/components/inputs/app_password_field.dart';
import 'package:school_holandes/components/inputs/app_text_field.dart';
import 'package:school_holandes/components/navigation/app_back_bar.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/core/utils/validators.dart';
import 'package:school_holandes/features/auth/domain/entities/auth_session.dart';
import 'package:school_holandes/features/auth/domain/entities/password_policy.dart';
import 'package:school_holandes/features/auth/domain/usecases/activate_account_use_case.dart';
import 'package:school_holandes/features/auth/presentation/controllers/activation_controller.dart';

class ActivationScreen extends StatefulWidget {
  const ActivationScreen({
    super.key,
    required this.activateAccountUseCase,
    required this.session,
  });

  final ActivateAccountUseCase activateAccountUseCase;
  final AuthSession session;

  @override
  State<ActivationScreen> createState() => _ActivationScreenState();
}

class _ActivationScreenState extends State<ActivationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _repeatController = TextEditingController();
  late final ActivationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ActivationController(
      activateAccount: widget.activateAccountUseCase,
      activationToken: widget.session.accessToken,
    );
    _passwordController.addListener(_refresh);
  }

  @override
  void dispose() {
    _passwordController.removeListener(_refresh);
    _controller.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _repeatController.dispose();
    super.dispose();
  }

  void _refresh() => setState(() {});

  String? _validatePassword(String? value) {
    final missing = Validators.required(value);
    if (missing != null) return missing;
    if (!PasswordPolicy.isValid(value!)) return AppStrings.passwordTooWeak;
    return null;
  }

  String? _validateRepeat(String? value) {
    final missing = Validators.required(value);
    if (missing != null) return missing;
    if (value != _passwordController.text) return AppStrings.passwordsDoNotMatch;
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final navigator = Navigator.of(context);
    final success = await _controller.submit(
      email: _emailController.text,
      phone: _phoneController.text,
      newPassword: _passwordController.text,
    );

    if (!mounted || !success) return;
    navigator.pushNamedAndRemoveUntil(
      HomeRoute.forRoles(_controller.roles),
      (_) => false,
    );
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
                  title: AppStrings.firstLoginTitle,
                  onBack: () => Navigator.of(context).pop(),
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
    final enabled = !_controller.isLoading;
    final errorMessage = _controller.errorMessage;
    final password = _passwordController.text;
    final fullName = widget.session.user?.fullName;

    return Form(
      key: _formKey,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.xxs,
                AppSpacing.lg,
                0,
              ),
              children: [
                const Text(
                  AppStrings.activateTitle,
                  style: AppTypography.screenTitle,
                ),
                Text(
                  fullName == null
                      ? AppStrings.activateSubtitle
                      : AppStrings.activateGreeting(fullName.split(' ').first),
                  style: AppTypography.body,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: AppStrings.emailLabel,
                  icon: Icons.mail_outline,
                  controller: _emailController,
                  validator: Validators.email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  enabled: enabled,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  label: AppStrings.phoneLabel,
                  icon: Icons.smartphone_outlined,
                  controller: _phoneController,
                  validator: Validators.phone,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  enabled: enabled,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppPasswordField(
                  label: AppStrings.newPasswordLabel,
                  controller: _passwordController,
                  validator: _validatePassword,
                  textInputAction: TextInputAction.next,
                  enabled: enabled,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppPasswordField(
                  label: AppStrings.repeatPasswordShortLabel,
                  controller: _repeatController,
                  validator: _validateRepeat,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  enabled: enabled,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppRequirementRow(
                  label: AppStrings.passwordMinLength(PasswordPolicy.minLength),
                  met: PasswordPolicy.hasMinLength(password),
                ),
                const SizedBox(height: AppSpacing.xxs),
                AppRequirementRow(
                  label: AppStrings.passwordNeedsDigit,
                  met: PasswordPolicy.hasDigit(password),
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
              label: AppStrings.activateButton,
              onPressed: _submit,
              isLoading: _controller.isLoading,
            ),
          ),
        ],
      ),
    );
  }
}
