import 'package:material_ui/material_ui.dart';

extension RouteContext on BuildContext {
  bool get isOnCurrentRoute => mounted && (ModalRoute.isCurrentOf(this) ?? false);
}
