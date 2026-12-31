import 'package:school_holandes/core/state/safe_change_notifier.dart';
import 'package:school_holandes/features/teacher/domain/entities/teacher_profile.dart';
import 'package:school_holandes/features/teacher/domain/usecases/get_teacher_profile_use_case.dart';

class TeacherProfileController extends SafeChangeNotifier {
  TeacherProfileController({required this._getProfile});

  final GetTeacherProfileUseCase _getProfile;

  TeacherProfile? _profile;

  TeacherProfile? get profile => _profile;

  Future<void> load() async {
    try {
      _profile = await _getProfile();
    } catch (_) {
      _profile = null;
    }
    notifyListeners();
  }
}
