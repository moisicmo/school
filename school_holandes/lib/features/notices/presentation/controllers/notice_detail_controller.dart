import 'package:school_holandes/core/state/safe_change_notifier.dart';
import 'package:school_holandes/core/state/view_status.dart';
import 'package:school_holandes/features/notices/domain/entities/notice_detail.dart';
import 'package:school_holandes/features/notices/domain/usecases/get_notice_detail_use_case.dart';

class NoticeDetailController extends SafeChangeNotifier {
  NoticeDetailController({
    required this._getNoticeDetail,
    required this._noticeId,
  });

  final GetNoticeDetailUseCase _getNoticeDetail;
  final String _noticeId;

  ViewStatus _status = ViewStatus.loading;
  NoticeDetail? _detail;

  ViewStatus get status => _status;
  NoticeDetail? get detail => _detail;

  Future<void> load() async {
    _status = ViewStatus.loading;
    notifyListeners();

    try {
      _detail = await _getNoticeDetail(_noticeId);
      _status = ViewStatus.success;
    } catch (_) {
      _status = ViewStatus.failure;
    }
    notifyListeners();
  }
}
