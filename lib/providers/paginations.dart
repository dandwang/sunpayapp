import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/bill.dart';
import '../models/paginations.dart';
import '../models/thunes/client.dart';
import '../utils/misc.dart' show delayThrowingException;
import 'apis.dart';

part 'paginations.g.dart';

const _pageSize = 15;

@riverpod
class BillPagination extends _$BillPagination {
  final _paginationProvider = apiGetBillPaginationProvider;

  @override
  Future<Pagination<Bill>> build(String? symbol) async {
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
          symbol: symbol,
        ).future,
      );
      state = AsyncData(pagination.mergeLastItems(lastPagination.items));
    });
  }
}

@riverpod
class ThunesContactPagination extends _$ThunesContactPagination {
  final _paginationProvider = apiThunesGetContactPaginationProvider;

  @override
  Future<Pagination<ThunesContact>> build(String? withdrawWayId) async {
    final pagination = await ref.read(
      _paginationProvider(
        pageNumber: 1,
        pageSize: _pageSize,
        withdrawWayId: withdrawWayId,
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
          withdrawWayId: withdrawWayId,
        ).future,
      );
      state = AsyncData(pagination.mergeLastItems(lastPagination.items));
    });
  }
}

@riverpod
class ThunesOrderPagination extends _$ThunesOrderPagination {
  final _paginationProvider = apiThunesGetOrderPaginationProvider;

  @override
  Future<Pagination<ThunesOrder>> build() async {
    final pagination = await ref.read(
      _paginationProvider(
        pageNumber: 1,
        pageSize: _pageSize,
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
