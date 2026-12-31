import 'package:school_holandes/core/state/paged_list.dart';
import 'package:school_holandes/core/state/safe_change_notifier.dart';
import 'package:school_holandes/core/state/view_status.dart';
import 'package:school_holandes/features/interviews/domain/entities/interview.dart';
import 'package:school_holandes/features/interviews/domain/entities/reschedule_request.dart';
import 'package:school_holandes/features/interviews/domain/usecases/confirm_interview_use_case.dart';
import 'package:school_holandes/features/interviews/domain/usecases/get_interviews_use_case.dart';
import 'package:school_holandes/features/interviews/domain/usecases/request_reschedule_use_case.dart';

class InterviewsController extends SafeChangeNotifier {
  InterviewsController({
    required GetInterviewsUseCase getInterviews,
    required this._confirmInterview,
    required this._requestReschedule,
  }) : _list = PagedList<Interview>((page) => getInterviews(page: page));

  final ConfirmInterviewUseCase _confirmInterview;
  final RequestRescheduleUseCase _requestReschedule;
  final PagedList<Interview> _list;

  ViewStatus _status = ViewStatus.loading;
  bool _isLoadingMore = false;
  String? _busyId;

  ViewStatus get status => _status;
  String? get busyId => _busyId;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _list.hasMore;

  int get pendingCount => pending.length;

  List<Interview> get pending => _list.items.where((i) => i.needsResponse).toList();

  List<Interview> get upcoming {
    final now = DateTime.now();
    return _list.items.where((i) => !i.needsResponse && !i.isPast(now)).toList()
      ..sort(_byDate);
  }

  List<Interview> get past {
    final now = DateTime.now();
    return _list.items.where((i) => i.isPast(now)).toList()
      ..sort((a, b) => _byDate(b, a));
  }

  int _byDate(Interview a, Interview b) {
    final first = a.scheduledAt;
    final second = b.scheduledAt;
    if (first == null || second == null) return 0;
    return first.compareTo(second);
  }

  Future<void> load() async {
    _status = ViewStatus.loading;
    notifyListeners();

    try {
      await _list.loadFirst();
      _status = ViewStatus.success;
    } catch (_) {
      _status = ViewStatus.failure;
    }
    notifyListeners();
  }

  Future<void> refresh() async {
    if (_status == ViewStatus.failure) return load();
    if (_status == ViewStatus.loading) return;

    await _list.tryRefreshLoaded();
    notifyListeners();
  }

  Future<bool> loadMore() async {
    if (_isLoadingMore || !_list.hasMore) return true;

    _isLoadingMore = true;
    notifyListeners();

    var loaded = true;
    try {
      await _list.loadNext();
    } catch (_) {
      loaded = false;
    }
    _isLoadingMore = false;
    notifyListeners();
    return loaded;
  }

  Future<bool> confirm(String interviewId) {
    return _run(interviewId, () => _confirmInterview(interviewId));
  }

  Future<bool> reschedule(String interviewId, RescheduleRequest request) {
    return _run(interviewId, () => _requestReschedule(interviewId, request));
  }

  Future<bool> _run(String interviewId, Future<void> Function() action) async {
    if (_busyId != null) return false;

    _busyId = interviewId;
    notifyListeners();

    var succeeded = true;
    try {
      await action();
    } catch (_) {
      succeeded = false;
    }
    if (succeeded) await _list.tryRefreshLoaded();
    _busyId = null;
    notifyListeners();
    return succeeded;
  }
}
