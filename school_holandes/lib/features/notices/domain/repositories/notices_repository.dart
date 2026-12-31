import 'package:school_holandes/features/notices/domain/entities/notice_detail.dart';
import 'package:school_holandes/features/notices/domain/entities/notices_feed.dart';

abstract class NoticesRepository {
  Future<NoticesFeed> getNotices({required int page});

  Future<NoticeDetail> getNoticeDetail(String noticeId);

  Future<void> markNoticeRead(String noticeId);
}
