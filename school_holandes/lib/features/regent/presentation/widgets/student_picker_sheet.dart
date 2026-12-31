import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/components/containers/app_list_row.dart';
import 'package:school_holandes/components/inputs/app_text_field.dart';
import 'package:school_holandes/core/constants/app_strings.dart';
import 'package:school_holandes/core/theme/app_dimensions.dart';
import 'package:school_holandes/core/theme/app_typography.dart';
import 'package:school_holandes/features/regent/domain/entities/student_option.dart';

class StudentPickerSheet extends StatefulWidget {
  const StudentPickerSheet({super.key, required this.search});

  final Future<List<StudentOption>> Function(String query) search;

  @override
  State<StudentPickerSheet> createState() => _StudentPickerSheetState();
}

class _StudentPickerSheetState extends State<StudentPickerSheet> {
  final _queryController = TextEditingController();
  List<StudentOption> _results = const [];
  bool _isLoading = false;
  int _requestId = 0;
  String _lastQuery = '';
  Timer? _debounce;
  static const _debounceDelay = Duration(milliseconds: 350);

  @override
  void initState() {
    super.initState();
    _queryController.addListener(_onQueryChanged);
    _run();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _queryController.dispose();
    super.dispose();
  }

  void _onQueryChanged() {
    if (_queryController.text == _lastQuery) return;
    _lastQuery = _queryController.text;
    _debounce?.cancel();
    _debounce = Timer(_debounceDelay, _run);
  }

  Future<void> _run() async {
    final id = ++_requestId;
    setState(() => _isLoading = true);

    List<StudentOption> results;
    try {
      results = await widget.search(_queryController.text);
    } catch (_) {
      results = const [];
    }
    if (!mounted || id != _requestId) return;
    setState(() {
      _results = results;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(AppStrings.pickStudent, style: AppTypography.heading),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: AppStrings.searchStudent,
                icon: Icons.search,
                controller: _queryController,
              ),
              const SizedBox(height: AppSpacing.sm),
              Flexible(child: _buildResults()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResults() {
    if (_isLoading && _results.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_results.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Text(AppStrings.noStudentsFound, style: AppTypography.body),
      );
    }
    return ListView(
      shrinkWrap: true,
      children: [
        for (final student in _results)
          AppListRow(
            icon: Icons.person_outline,
            title: student.fullName,
            subtitle: student.parallel,
            onTap: () => Navigator.of(context).pop(student),
          ),
      ],
    );
  }
}
