import 'package:school_holandes/core/constants/api_constants.dart';
import 'package:school_holandes/core/network/api_client.dart';
import 'package:school_holandes/core/state/paged_result.dart';

class PagedJson {
  const PagedJson._();

  static PagedResult<T> parse<T>(
    JsonMap json,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final content = json[ApiConstants.pageContentKey] as List<dynamic>;
    return PagedResult<T>(
      items: content.cast<Map<String, dynamic>>().map(fromJson).toList(),
      page: json[ApiConstants.pageNumberKey] as int,
      totalPages: json[ApiConstants.totalPagesKey] as int,
    );
  }

  static Map<String, dynamic> query(int page) {
    return {
      ApiConstants.pageParam: page,
      ApiConstants.pageSizeParam: ApiConstants.defaultPageSize,
    };
  }
}
