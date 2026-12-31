import 'package:school_holandes/features/app_update/domain/entities/app_requirement.dart';

class AppRequirementModel {
  const AppRequirementModel._();

  static const _minimumVersionKey = 'versionMinima';
  static const _storeUrlKey = 'urlTienda';

  static AppRequirement fromJson(Object? json) {
    if (json
        case {
          _minimumVersionKey: final String minimumVersion,
          _storeUrlKey: final String storeUrl,
        }) {
      return AppRequirement(
        minimumVersion: minimumVersion,
        storeUrl: storeUrl,
      );
    }
    throw const FormatException();
  }
}
