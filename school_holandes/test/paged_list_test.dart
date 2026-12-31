import 'package:flutter_test/flutter_test.dart';
import 'package:school_holandes/core/state/paged_list.dart';
import 'package:school_holandes/core/utils/fake_paging.dart';

void main() {
  final source = List<int>.generate(12, (index) => index);

  PagedList<int> buildList() {
    return PagedList<int>((page) async => FakePaging.slice(source, page));
  }

  test('loads the first page and reports that there is more', () async {
    final list = buildList();

    await list.loadFirst();

    expect(list.items.length, FakePaging.pageSize);
    expect(list.hasMore, true);
  });

  test('appends pages until the last one', () async {
    final list = buildList();

    await list.loadFirst();
    await list.loadNext();
    await list.loadNext();

    expect(list.items, source);
    expect(list.hasMore, false);
  });

  test('refresh keeps every page that was already loaded', () async {
    final list = buildList();
    await list.loadFirst();
    await list.loadNext();

    await list.refreshLoaded();

    expect(list.items.length, FakePaging.pageSize * 2);
    expect(list.hasMore, true);
  });
}
