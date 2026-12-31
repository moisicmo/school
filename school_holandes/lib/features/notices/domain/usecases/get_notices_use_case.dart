import 'package:school_holandes/features/notices/domain/entities/notices_feed.dart';
import 'package:school_holandes/features/notices/domain/repositories/notices_repository.dart';

class GetNoticesUseCase {
  const GetNoticesUseCase(this._repository);

  final NoticesRepository _repository;

  Future<NoticesFeed> call({required int page}) {
    return _repository.getNotices(page: page);
  }
}
