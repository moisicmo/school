import 'package:school_holandes/core/network/api_exception.dart';
import 'package:school_holandes/features/notices/data/datasources/fake_notices_data.dart';
import 'package:school_holandes/features/notices/data/datasources/notice_detail_remote_data_source.dart';
import 'package:school_holandes/features/notices/domain/entities/notice_detail.dart';

class FakeNoticeDetailRemoteDataSource implements NoticeDetailRemoteDataSource {
  const FakeNoticeDetailRemoteDataSource();

  @override
  Future<NoticeDetail> getNoticeDetail(String noticeId) async {
    await Future<void>.delayed(FakeNoticesData.latency);
    final detail = FakeNoticesData.detail(noticeId, DateTime.now());
    if (detail == null) {
      throw const ApiException(type: ApiErrorType.notFound);
    }
    return detail;
  }
}
