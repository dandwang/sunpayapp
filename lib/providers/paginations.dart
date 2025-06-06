import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/bill.dart';
import '../models/paginations.dart';
import '../utils/misc.dart' show delayThrowingException;
import 'apis.dart';

part 'paginations.g.dart';

const _pageSize = 10;

@riverpod
class BillPagination extends _$BillPagination {
  final _paginationProvider = apiGetBillPaginationProvider;

  @override
  Future<Pagination<BillItem>> build(String? symbol) async {
    final pagination = await ref.read(
      _paginationProvider(
        pageNumber: 1,
        pageSize: _pageSize,
        symbol: symbol,
      ).future,
    );
    return pagination;
  }

  Future<void> loadMore() async {
    await delayThrowingException(() async {
      final lastPagination = state.requireValue;
      final pagination = await ref.read(
        _paginationProvider(
          pageNumber: lastPagination.pageNumber + 1,
          pageSize: _pageSize,
        ).future,
      );
      state = AsyncData(pagination.mergeLastItems(lastPagination.items));
    });
  }
}
