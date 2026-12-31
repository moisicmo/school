import 'package:school_holandes/features/notices/data/datasources/notice_detail_remote_data_source.dart';
import 'package:school_holandes/features/notices/data/datasources/notices_remote_data_source.dart';
import 'package:school_holandes/features/notices/domain/entities/notice_detail.dart';
import 'package:school_holandes/features/notices/domain/entities/notices_feed.dart';
import 'package:school_holandes/features/notices/domain/repositories/notices_repository.dart';

class NoticesRepositoryImpl implements NoticesRepository {
  const NoticesRepositoryImpl({
    required this._noticesDataSource,
    required this._detailDataSource,
  });

  final NoticesRemoteDataSource _noticesDataSource;
  final NoticeDetailRemoteDataSource _detailDataSource;

  @override
  Future<NoticesFeed> getNotices({required int page}) {
    return _noticesDataSource.getNotices(page: page);
  }

  @override
  Future<NoticeDetail> getNoticeDetail(String noticeId) {
    return _detailDataSource.getNoticeDetail(noticeId);
  }

  @override
  Future<void> markNoticeRead(String noticeId) {
    return _noticesDataSource.markNoticeRead(noticeId);
  }
}
