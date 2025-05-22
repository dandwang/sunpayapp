import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/order.dart';
import '../models/paginations.dart';
import '../models/product.dart';
import '../utils/handlers.dart' show deferToThrowException;
import 'apis.dart';

part 'paginations.g.dart';

const _pageSize = 10;

@riverpod
class ProductPagination extends _$ProductPagination {
  @override
  Future<Pagination<Product>> build() async {
    final pagination = await ref.read(
      apiGetProductPaginationProvider(
        pageNumber: 1,
        pageSize: _pageSize,
      ).future,
    );
    return pagination;
  }

  Future<void> loadMore() async {
    await deferToThrowException(() async {
      final lastPagination = state.requireValue;
      final pagination = await ref.read(
        apiGetProductPaginationProvider(
          pageNumber: lastPagination.pageNumber + 1,
          pageSize: _pageSize,
        ).future,
      );
      state = AsyncData(pagination.merged(lastPagination.items));
    });
  }
}

@riverpod
class OrderPagination extends _$OrderPagination {
  @override
  Future<Pagination<Order>> build() async {
    final pagination = await ref.read(
      apiGetOrderPaginationProvider(pageNumber: 1, pageSize: _pageSize).future,
    );
    return pagination;
  }

  Future<void> loadMore() async {
    await deferToThrowException(() async {
      final lastPagination = state.requireValue;
      final pagination = await ref.read(
        apiGetOrderPaginationProvider(
          pageNumber: lastPagination.pageNumber + 1,
          pageSize: _pageSize,
        ).future,
      );
      state = AsyncData(pagination.merged(lastPagination.items));
    });
  }
}
