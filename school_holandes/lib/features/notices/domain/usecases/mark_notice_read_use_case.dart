import 'package:school_holandes/features/notices/domain/repositories/notices_repository.dart';

class MarkNoticeReadUseCase {
  const MarkNoticeReadUseCase(this._repository);

  final NoticesRepository _repository;

  Future<void> call(String noticeId) => _repository.markNoticeRead(noticeId);
}
