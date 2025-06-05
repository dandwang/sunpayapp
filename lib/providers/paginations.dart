import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sunpay/providers/coin.dart';

import '../models/bill.dart';
import '../models/paginations.dart';
import '../utils/misc.dart' show delayThrowingException;
import 'apis.dart';
import 'values.dart';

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

// @riverpod
// class ProductPagination extends _$ProductPagination {
//   @override
//   Future<Pagination<Product>> build() async {
//     final pagination = await ref.read(
//       apiGetProductPaginationProvider(
//         pageNumber: 1,
//         pageSize: _pageSize,
//       ).future,
//     );
//     return pagination;
//   }

//   Future<void> loadMore() async {
//     await delayThrowingException(() async {
//       final lastPagination = state.requireValue;
//       final pagination = await ref.read(
//         apiGetProductPaginationProvider(
//           pageNumber: lastPagination.pageNumber + 1,
//           pageSize: _pageSize,
//         ).future,
//       );
//       state = AsyncData(pagination.merged(lastPagination.items));
//     });
//   }
// }

// @riverpod
// class OrderPagination extends _$OrderPagination {
//   @override
//   Future<Pagination<Order>> build() async {
//     final pagination = await ref.read(
//       apiGetOrderPaginationProvider(pageNumber: 1, pageSize: _pageSize).future,
//     );
//     return pagination;
//   }

//   Future<void> loadMore() async {
//     await delayThrowingException(() async {
//       final lastPagination = state.requireValue;
//       final pagination = await ref.read(
//         apiGetOrderPaginationProvider(
//           pageNumber: lastPagination.pageNumber + 1,
//           pageSize: _pageSize,
//         ).future,
//       );
//       state = AsyncData(pagination.merged(lastPagination.items));
//     });
//   }
// }
