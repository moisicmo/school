import 'package:school_holandes/core/state/paged_result.dart';

class PagedList<T> {
  PagedList(this._fetch);

  final Future<PagedResult<T>> Function(int page) _fetch;

  List<T> _items = const [];
  int _lastPage = -1;
  bool _hasMore = false;

  List<T> get items => _items;
  bool get hasMore => _hasMore;

  Future<void> loadFirst() async {
    final result = await _fetch(0);
    _items = result.items;
    _lastPage = result.page;
    _hasMore = result.hasMore;
  }

  Future<void> loadNext() async {
    if (!_hasMore) return;

    final result = await _fetch(_lastPage + 1);
    _items = [..._items, ...result.items];
    _lastPage = result.page;
    _hasMore = result.hasMore;
  }

  Future<void> tryRefreshLoaded() async {
    try {
      await refreshLoaded();
    } catch (_) {}
  }

  Future<void> refreshLoaded() async {
    final pagesToLoad = _lastPage < 0 ? 1 : _lastPage + 1;
    final merged = <T>[];
    var last = _lastPage;
    var more = _hasMore;

    for (var page = 0; page < pagesToLoad; page++) {
      final result = await _fetch(page);
      merged.addAll(result.items);
      last = result.page;
      more = result.hasMore;
      if (!more) break;
    }

    _items = merged;
    _lastPage = last;
    _hasMore = more;
  }
}
