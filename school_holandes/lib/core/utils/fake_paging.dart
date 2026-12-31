import 'package:school_holandes/core/state/paged_result.dart';

class FakePaging {
  const FakePaging._();

  static const pageSize = 5;

  static PagedResult<T> slice<T>(List<T> all, int page) {
    final start = page * pageSize;
    final end = start + pageSize > all.length ? all.length : start + pageSize;
    final items = start >= all.length ? <T>[] : all.sublist(start, end);
    final totalPages = all.isEmpty ? 1 : (all.length / pageSize).ceil();
    return PagedResult<T>(items: items, page: page, totalPages: totalPages);
  }
}
