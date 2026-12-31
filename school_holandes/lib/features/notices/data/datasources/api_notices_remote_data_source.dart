import 'package:school_holandes/core/constants/api_constants.dart';
import 'package:school_holandes/core/network/api_client.dart';
import 'package:school_holandes/core/network/paged_json.dart';
import 'package:school_holandes/core/state/paged_result.dart';
import 'package:school_holandes/features/notices/data/datasources/notices_remote_data_source.dart';
import 'package:school_holandes/features/notices/data/models/notice_model.dart';
import 'package:school_holandes/features/notices/domain/entities/notice.dart';
import 'package:school_holandes/features/notices/domain/entities/notices_feed.dart';
import 'package:school_holandes/features/parent/data/models/student_model.dart';
import 'package:school_holandes/features/parent/domain/entities/student.dart';

class ApiNoticesRemoteDataSource implements NoticesRemoteDataSource {
  const ApiNoticesRemoteDataSource(this._client);

  final ApiClient _client;

  @override
  Future<NoticesFeed> getNotices({required int page}) async {
    final children = await _client.getList(ApiConstants.childrenEndpoint);
    final students = children
        .cast<Map<String, dynamic>>()
        .map(StudentModel.fromJson)
        .toList();

    final notices = <Notice>[];
    var hasMore = false;
    for (final student in students) {
      final result = await _noticesOf(student, page);
      notices.addAll(result.items);
      hasMore = hasMore || result.hasMore;
    }
    return NoticesFeed(students: students, notices: notices, hasMore: hasMore);
  }

  @override
  Future<void> markNoticeRead(String noticeId) async {
    await _client.post(ApiConstants.markNoticeReadEndpoint(noticeId));
  }

  Future<PagedResult<Notice>> _noticesOf(Student student, int page) async {
    final json = await _client.get(
      ApiConstants.childNoticesEndpoint(student.code),
      queryParameters: PagedJson.query(page),
    );
    return PagedJson.parse<Notice>(
      json,
      (item) => NoticeModel.fromJson(item, studentCode: student.code),
    );
  }
}
