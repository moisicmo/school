import 'package:school_holandes/core/utils/fake_paging.dart';
import 'package:school_holandes/features/notices/data/datasources/fake_notices_data.dart';
import 'package:school_holandes/features/notices/data/datasources/notices_remote_data_source.dart';
import 'package:school_holandes/features/notices/data/models/notice_model.dart';
import 'package:school_holandes/features/notices/domain/entities/notice.dart';
import 'package:school_holandes/features/notices/domain/entities/notices_feed.dart';
import 'package:school_holandes/features/parent/data/datasources/fake_parent_data.dart';
import 'package:school_holandes/features/parent/data/models/student_model.dart';

class FakeNoticesRemoteDataSource implements NoticesRemoteDataSource {
  FakeNoticesRemoteDataSource();

  final Set<String> _readIds = {};

  @override
  Future<NoticesFeed> getNotices({required int page}) async {
    await Future<void>.delayed(FakeNoticesData.latency);

    final notices = <Notice>[
      for (final entry in FakeNoticesData.noticesByStudent(DateTime.now()).entries)
        for (final json in entry.value) _withReadState(json, entry.key),
    ];
    final students = [
      for (final child in FakeParentData.children)
        StudentModel.fromJson({
          ...child,
          'avisosNoLeidos': notices
              .where((n) => n.studentCode == child['codigo'] && n.isNew)
              .length,
        }),
    ];
    final slice = FakePaging.slice(notices, page);
    return NoticesFeed(
      students: students,
      notices: slice.items,
      hasMore: slice.hasMore,
    );
  }

  @override
  Future<void> markNoticeRead(String noticeId) async {
    await Future<void>.delayed(FakeNoticesData.latency);
    _readIds.add(noticeId);
  }

  Notice _withReadState(Map<String, dynamic> json, int studentCode) {
    final notice = NoticeModel.fromJson(json, studentCode: studentCode);
    return _readIds.contains(notice.id) ? notice.markedRead() : notice;
  }
}
