import 'package:material_ui/material_ui.dart';

class SessionExpiredNotifier extends ChangeNotifier {
  void expire() => notifyListeners();
}
