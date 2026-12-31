import 'package:school_holandes/core/state/paged_list.dart';
import 'package:school_holandes/core/state/safe_change_notifier.dart';
import 'package:school_holandes/core/state/view_status.dart';
import 'package:school_holandes/features/communications/domain/entities/communication.dart';
import 'package:school_holandes/features/communications/domain/usecases/confirm_communication_use_case.dart';
import 'package:school_holandes/features/communications/domain/usecases/get_communications_use_case.dart';

class CommunicationsController extends SafeChangeNotifier {
  CommunicationsController({
    required GetCommunicationsUseCase getCommunications,
    required this._confirmCommunication,
  }) : _list = PagedList<Communication>(
         (page) => getCommunications(page: page),
       );

  final ConfirmCommunicationUseCase _confirmCommunication;
  final PagedList<Communication> _list;

  ViewStatus _status = ViewStatus.loading;
  bool _onlyPending = false;
  bool _isLoadingMore = false;
  String? _confirmingId;

  ViewStatus get status => _status;
  bool get onlyPending => _onlyPending;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _list.hasMore;
  String? get confirmingId => _confirmingId;

  int get pendingCount => _list.items.where((item) => item.isPending).length;

  List<Communication> get visible {
    final items = _onlyPending
        ? _list.items.where((item) => item.isPending).toList()
        : [..._list.items];
    items.sort((a, b) => b.sentAt.compareTo(a.sentAt));
    return items;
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

  void showOnlyPending(bool value) {
    if (value == _onlyPending) return;
    _onlyPending = value;
    notifyListeners();
  }

  Future<bool> confirm(String communicationId) async {
    if (_confirmingId != null) return false;

    _confirmingId = communicationId;
    notifyListeners();

    var confirmed = true;
    try {
      await _confirmCommunication(communicationId);
    } catch (_) {
      confirmed = false;
    }
    if (confirmed) await _list.tryRefreshLoaded();
    _confirmingId = null;
    notifyListeners();
    return confirmed;
  }
}
