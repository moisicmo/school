import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/app/routes/app_routes.dart';
import 'package:school_holandes/app/routes/home_route.dart';
import 'package:school_holandes/components/buttons/app_primary_button.dart';
import 'package:school_holandes/components/buttons/app_text_button.dart';
import 'package:school_holandes/components/containers/app_info_banner.dart';
import 'package:school_holandes/components/containers/app_sheet.dart';
import 'package:school_holandes/components/containers/brand_header.dart';
import 'package:school_holandes/components/feedback/app_error_message.dart';
import 'package:school_holandes/components/inputs/app_password_field.dart';
import 'package:school_holandes/components/inputs/app_text_field.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/core/utils/validators.dart';
import 'package:school_holandes/core/utils/web_pages.dart';
import 'package:school_holandes/features/auth/domain/entities/open_session.dart';
import 'package:school_holandes/features/auth/domain/usecases/login_use_case.dart';
import 'package:school_holandes/features/auth/presentation/controllers/login_controller.dart';
import 'package:school_holandes/features/auth/presentation/widgets/open_sessions_sheet.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.loginUseCase});

  final LoginUseCase loginUseCase;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  late final LoginController _controller;

  @override
  void initState() {
    super.initState();
    _controller = LoginController(loginUseCase: widget.loginUseCase);
  }

  @override
  void dispose() {
    _controller.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit({String? closeSessionId}) async {
    if (!_formKey.currentState!.validate()) return;

    final success = await _controller.submit(
      username: _usernameController.text,
      password: _passwordController.text,
      closeSessionId: closeSessionId,
    );

    if (!mounted) return;
    final activationSession = _controller.activationSession;
    if (activationSession != null) {
      Navigator.of(
        context,
      ).pushNamed(AppRoutes.activation, arguments: activationSession);
      return;
    }
    if (_controller.openSessions.isNotEmpty) {
      await _chooseSessionToClose();
      return;
    }
    if (!success) return;
    Navigator.of(
      context,
    ).pushReplacementNamed(HomeRoute.forRoles(_controller.roles));
  }

  Future<void> _chooseSessionToClose() async {
    final session = await showModalBottomSheet<OpenSession>(
      context: context,
      isScrollControlled: true,
      builder: (_) => OpenSessionsSheet(sessions: _controller.openSessions),
    );
    if (session == null || !mounted) return;
    await _submit(closeSessionId: session.id);
  }

  void _openRecovery() {
    Navigator.of(context).pushNamed(AppRoutes.passwordRecovery);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const BrandHeader(
                      title: AppStrings.appName,
                      subtitle: AppStrings.schoolName,
                    ),
                    Expanded(child: AppSheet(child: _buildForm())),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildForm() {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final errorMessage = _controller.errorMessage;

        return Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(AppStrings.loginTitle, style: AppTypography.title),
              const Text(AppStrings.loginSubtitle, style: AppTypography.body),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: AppStrings.usernameLabel,
                icon: Icons.person_outline,
                controller: _usernameController,
                validator: Validators.required,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username],
                enabled: !_controller.isLoading,
              ),
              const SizedBox(height: AppSpacing.md),
              AppPasswordField(
                label: AppStrings.passwordLabel,
                controller: _passwordController,
                validator: Validators.required,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                enabled: !_controller.isLoading,
              ),
              if (errorMessage != null) ...[
                const SizedBox(height: AppSpacing.sm),
                AppErrorMessage(message: errorMessage),
              ],
              const SizedBox(height: AppSpacing.lg),
              AppPrimaryButton(
                label: AppStrings.loginButton,
                onPressed: _submit,
                isLoading: _controller.isLoading,
              ),
              const SizedBox(height: AppSpacing.xs),
              AppTextButton(
                label: AppStrings.forgotPassword,
                onPressed: _controller.isLoading ? null : _openRecovery,
              ),
              const AppTextButton(
                label: AppStrings.privacyPolicy,
                onPressed: WebPages.openPrivacy,
              ),
              const Spacer(),
              const SizedBox(height: AppSpacing.lg),
              const AppInfoBanner(
                icon: Icons.notifications_none,
                message: AppStrings.notificationsBanner,
              ),
            ],
          ),
        );
      },
    );
  }
}
