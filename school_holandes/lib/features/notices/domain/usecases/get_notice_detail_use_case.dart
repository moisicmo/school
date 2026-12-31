import 'package:school_holandes/features/notices/domain/entities/notice_detail.dart';
import 'package:school_holandes/features/notices/domain/repositories/notices_repository.dart';

class GetNoticeDetailUseCase {
  const GetNoticeDetailUseCase(this._repository);

  final NoticesRepository _repository;

  Future<NoticeDetail> call(String noticeId) {
    return _repository.getNoticeDetail(noticeId);
  }
}
