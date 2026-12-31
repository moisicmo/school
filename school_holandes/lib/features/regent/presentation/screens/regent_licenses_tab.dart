import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/buttons/app_filter_chip.dart';
import 'package:school_holandes/components/buttons/app_primary_button.dart';
import 'package:school_holandes/components/containers/app_card.dart';
import 'package:school_holandes/components/feedback/app_load_more.dart';
import 'package:school_holandes/components/feedback/app_refreshable.dart';
import 'package:school_holandes/components/feedback/app_status_chip.dart';
import 'package:school_holandes/components/inputs/app_text_field.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/core/utils/date_formatter.dart';
import 'package:school_holandes/core/utils/validators.dart';
import 'package:school_holandes/features/regent/domain/entities/student_option.dart';
import 'package:school_holandes/features/regent/presentation/controllers/licenses_controller.dart';
import 'package:school_holandes/features/regent/presentation/widgets/student_picker_sheet.dart';
import 'package:school_holandes/features/teacher/domain/entities/license_medium.dart';

class RegentLicensesTab extends StatefulWidget {
  const RegentLicensesTab({super.key, required this.controller});

  final LicensesController controller;

  @override
  State<RegentLicensesTab> createState() => _RegentLicensesTabState();
}

class _RegentLicensesTabState extends State<RegentLicensesTab> {
  static const _maxDaysAhead = 365;

  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();

  LicensesController get _controller => widget.controller;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _pickStudent() async {
    final student = await showModalBottomSheet<StudentOption>(
      context: context,
      isScrollControlled: true,
      builder: (_) => StudentPickerSheet(search: _controller.search),
    );
    if (student != null) _controller.selectStudent(student);
  }

  Future<void> _pickDate({
    required DateTime initial,
    required DateTime first,
    required ValueChanged<DateTime> onPicked,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: DateTime.now().add(const Duration(days: _maxDaysAhead)),
    );
    if (picked != null) onPicked(picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(context);
    final saved = await _controller.register(_reasonController.text.trim());
    if (!saved) {
      final message = _controller.errorMessage;
      if (message != null) messenger.showSnackBar(SnackBar(content: Text(message)));
      return;
    }
    _reasonController.clear();
    messenger.showSnackBar(
      const SnackBar(content: Text(AppStrings.licenseRegistered)),
    );
    await _offerConversion(messenger);
  }

  Future<void> _offerConversion(ScaffoldMessengerState messenger) async {
    final count = _controller.lastResult?.convertibleRecordIds.length ?? 0;
    if (count == 0 || !mounted) return;

    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.convertAbsencesTitle),
        content: Text(AppStrings.convertAbsencesBody(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(AppStrings.notNow),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(AppStrings.convert),
          ),
        ],
      ),
    );
    if (accepted != true) return;

    final converted = await _controller.convertAbsences();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          converted ? AppStrings.absencesConverted : AppStrings.convertFailed,
        ),
      ),
    );
  }

  Future<void> _loadMore() async {
    final messenger = ScaffoldMessenger.of(context);
    final loaded = await _controller.loadMore();
    if (!loaded) {
      messenger.showSnackBar(
        const SnackBar(content: Text(AppStrings.loadError)),
      );
    }
  }

  String _mediumLabel(LicenseMedium medium) {
    switch (medium) {
      case LicenseMedium.inPerson:
        return AppStrings.mediumInPerson;
      case LicenseMedium.phone:
        return AppStrings.mediumPhone;
      case LicenseMedium.whatsapp:
        return AppStrings.mediumWhatsapp;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          return AppRefreshable(
      onRefresh: _controller.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),

            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              const Text(AppStrings.regentRole, style: AppTypography.caption),
              const Text(AppStrings.newLicense, style: AppTypography.screenTitle),
              const Text(AppStrings.justifyAbsence, style: AppTypography.body),
              const SizedBox(height: AppSpacing.md),
              _buildForm(),
              const SizedBox(height: AppSpacing.md),
              const Text(AppStrings.activeGroup, style: AppTypography.groupHeader),
              const SizedBox(height: AppSpacing.xs),
              ..._buildActive(),
            ],
          ),
    );
        },
      ),
    );
  }

  Widget _buildForm() {
    final student = _controller.student;
    final today = DateTime.now();

    return AppCard(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(AppStrings.studentLabel, style: AppTypography.label),
            const SizedBox(height: AppSpacing.xxs),
            _buildTile(
              icon: Icons.person_outline,
              text: student == null
                  ? AppStrings.pickStudent
                  : AppStrings.classTitle(
                      student.fullName,
                      student.parallel ?? '',
                    ),
              onTap: _pickStudent,
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: _buildDateField(
                    label: AppStrings.sinceLabel,
                    date: _controller.from,
                    onTap: () => _pickDate(
                      initial: _controller.from,
                      first: DateTime(today.year, today.month, today.day),
                      onPicked: _controller.setFrom,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: _buildDateField(
                    label: AppStrings.untilLabel,
                    date: _controller.to,
                    onTap: () => _pickDate(
                      initial: _controller.to,
                      first: _controller.from,
                      onPicked: _controller.setTo,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(
              label: AppStrings.reasonLabel,
              icon: Icons.edit_outlined,
              controller: _reasonController,
              validator: Validators.required,
              maxLength: AppStrings.licenseMaxLength,
            ),
            const SizedBox(height: AppSpacing.xs),
            const Text(AppStrings.receivedVia, style: AppTypography.label),
            const SizedBox(height: AppSpacing.xxs),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                for (final medium in LicenseMedium.values)
                  AppFilterChip(
                    label: _mediumLabel(medium),
                    selected: medium == _controller.medium,
                    onTap: () => _controller.setMedium(medium),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            const Text(AppStrings.licenseNote, style: AppTypography.caption),
            const SizedBox(height: AppSpacing.md),
            AppPrimaryButton(
              label: AppStrings.registerLicense,
              isLoading: _controller.isSaving,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateField({
    required String label,
    required DateTime date,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.label),
        const SizedBox(height: AppSpacing.xxs),
        _buildTile(
          icon: Icons.calendar_today_outlined,
          text: DateFormatter.numericDate(date),
          onTap: onTap,
        ),
      ],
    );
  }

  Widget _buildTile({
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Row(
        children: [
          Icon(icon, size: AppSizes.detailIcon, color: AppColors.primary),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              text,
              style: AppTypography.rowTitle,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildActive() {
    final licenses = _controller.licenses;
    if (licenses.isEmpty) {
      return const [Text(AppStrings.noActiveLicenses, style: AppTypography.body)];
    }

    return [
      for (final license in licenses)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: AppCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(license.studentName, style: AppTypography.listTitle),
                      Text(
                        AppStrings.licenseLine(
                          DateFormatter.range(license.from, license.to),
                          license.reason,
                        ),
                        style: AppTypography.caption,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                const AppStatusChip(
                  label: AppStrings.markLicense,
                  icon: Icons.description_outlined,
                  background: AppColors.infoContainer,
                  foreground: AppColors.onInfoContainer,
                ),
              ],
            ),
          ),
        ),
      AppLoadMore(
        hasMore: _controller.hasMore,
        isLoading: _controller.isLoadingMore,
        onPressed: _loadMore,
      ),
    ];
  }
}
