import 'package:school_holandes/features/notices/domain/entities/notice.dart';
import 'package:school_holandes/features/parent/domain/entities/student.dart';

class NoticesFeed {
  const NoticesFeed({
    required this.students,
    required this.notices,
    this.hasMore = false,
  });

  final List<Student> students;
  final List<Notice> notices;
  final bool hasMore;

  NoticesFeed withNotice(Notice updated) {
    return NoticesFeed(
      students: students,
      notices: [
        for (final notice in notices) notice.id == updated.id ? updated : notice,
      ],
      hasMore: hasMore,
    );
  }

  NoticesFeed appendPage(NoticesFeed next) {
    final knownIds = notices.map((notice) => notice.id).toSet();
    return NoticesFeed(
      students: students,
      notices: [
        ...notices,
        ...next.notices.where((notice) => !knownIds.contains(notice.id)),
      ],
      hasMore: next.hasMore,
    );
  }
}
