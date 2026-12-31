import 'package:school_holandes/features/notices/domain/entities/notices_feed.dart';

abstract class NoticesRemoteDataSource {
  Future<NoticesFeed> getNotices({required int page});

  Future<void> markNoticeRead(String noticeId);
}
