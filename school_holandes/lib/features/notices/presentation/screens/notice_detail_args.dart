import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/features/parent/domain/entities/student.dart';

class NoticeDetailArgs {
  const NoticeDetailArgs({
    required this.noticeId,
    required this.student,
    required this.avatarColors,
  });

  final String noticeId;
  final Student student;
  final AvatarColors avatarColors;
}
