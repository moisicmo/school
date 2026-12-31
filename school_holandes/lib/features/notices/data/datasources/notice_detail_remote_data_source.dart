import 'package:school_holandes/features/notices/domain/entities/notice_detail.dart';

abstract class NoticeDetailRemoteDataSource {
  Future<NoticeDetail> getNoticeDetail(String noticeId);
}
