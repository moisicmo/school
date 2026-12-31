import 'package:material_ui/material_ui.dart';
import 'package:school_holandes/core/state/view_status.dart';
import 'package:school_holandes/core/theme/app_colors.dart';
import 'package:school_holandes/core/utils/date_formatter.dart';
import 'package:school_holandes/features/notices/domain/entities/notice.dart';
import 'package:school_holandes/features/notices/domain/entities/notices_feed.dart';
import 'package:school_holandes/features/notices/domain/usecases/get_notices_use_case.dart';
import 'package:school_holandes/features/notices/domain/usecases/mark_notice_read_use_case.dart';
import 'package:school_holandes/features/parent/domain/entities/student.dart';

class NoticeGroup {
  const NoticeGroup({required this.label, required this.notices});

  final String label;
  final List<Notice> notices;
}

class NoticesController extends ChangeNotifier {
  NoticesController({
    required this._getNotices,
    required this._markNoticeRead,
  });

  final GetNoticesUseCase _getNotices;
  final MarkNoticeReadUseCase _markNoticeRead;

  ViewStatus _status = ViewStatus.loading;
  NoticesFeed? _feed;
  int _page = 0;
  bool _isLoadingMore = false;
  int? _selectedStudentCode;

  ViewStatus get status => _status;
  List<Student> get students => _feed?.students ?? const [];
  bool get hasMore => _feed?.hasMore ?? false;
  bool get isLoadingMore => _isLoadingMore;

  int get unreadCount {
    final notices = _feed?.notices ?? const <Notice>[];
    return notices.where((notice) => notice.isNew).length;
  }

  int? get selectedStudentCode => _selectedStudentCode;

  List<NoticeGroup> get groups {
    final feed = _feed;
    if (feed == null) return const [];

    final visible = feed.notices
        .where(
          (notice) =>
              _selectedStudentCode == null ||
              notice.studentCode == _selectedStudentCode,
        )
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    final now = DateTime.now();
    final groups = <NoticeGroup>[];
    for (final notice in visible) {
      final label = DateFormatter.dayLabel(notice.createdAt, now);
      if (groups.isNotEmpty && groups.last.label == label) {
        groups.last.notices.add(notice);
      } else {
        groups.add(NoticeGroup(label: label, notices: [notice]));
      }
    }
    return groups;
  }

  Student? studentFor(int studentCode) {
    for (final student in students) {
      if (student.code == studentCode) return student;
    }
    return null;
  }

  AvatarColors avatarColorsFor(int studentCode) {
    final index = students.indexWhere((student) => student.code == studentCode);
    return AppColors.avatars[(index < 0 ? 0 : index) % AppColors.avatars.length];
  }

  Future<void> load() async {
    _status = ViewStatus.loading;
    notifyListeners();

    try {
      _feed = await _getNotices(page: 0);
      _page = 0;
      _status = ViewStatus.success;
    } catch (_) {
      _status = ViewStatus.failure;
    }
    notifyListeners();
  }

  Future<bool> loadMore() async {
    final feed = _feed;
    if (feed == null || _isLoadingMore || !feed.hasMore) return true;

    _isLoadingMore = true;
    notifyListeners();

    var loaded = true;
    try {
      final next = await _getNotices(page: _page + 1);
      _feed = (_feed ?? feed).appendPage(next);
      _page++;
    } catch (_) {
      loaded = false;
    }
    _isLoadingMore = false;
    notifyListeners();
    return loaded;
  }

  void selectStudent(int? studentCode) {
    if (studentCode == _selectedStudentCode) return;
    _selectedStudentCode = studentCode;
    notifyListeners();
  }

  Future<void> markAsRead(Notice notice) async {
    final feed = _feed;
    if (feed == null || !notice.isNew) return;

    _feed = feed.withNotice(notice.markedRead());
    notifyListeners();

    try {
      await _markNoticeRead(notice.id);
    } catch (_) {
      _feed = _feed?.withNotice(notice);
      notifyListeners();
    }
  }
}
