import 'package:school_holandes/core/state/safe_change_notifier.dart';
import 'package:school_holandes/features/notifications/domain/usecases/enable_notifications_use_case.dart';
import 'package:school_holandes/features/notifications/domain/usecases/skip_notifications_use_case.dart';

class NotificationsPermissionController extends SafeChangeNotifier {
  NotificationsPermissionController({
    required this._enableNotifications,
    required this._skipNotifications,
  });

  final EnableNotificationsUseCase _enableNotifications;
  final SkipNotificationsUseCase _skipNotifications;

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  Future<void> enable() => _run(_enableNotifications.call);

  Future<void> skip() => _run(_skipNotifications.call);

  Future<void> _run(Future<Object?> Function() action) async {
    if (_isLoading) return;

    _isLoading = true;
    notifyListeners();

    try {
      await action();
    } catch (_) {}

    _isLoading = false;
    notifyListeners();
  }
}
