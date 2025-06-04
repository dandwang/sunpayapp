import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loadmore_listview/loadmore_listview.dart';

import '../models/order.dart';
import '../models/paginations.dart';
import '../providers/paginations.dart' show orderPaginationProvider;
import '../widgets/views.dart';
import '../widgets/tiles.dart' show LoadMoreTile, OrderTile;

class OrderListPage extends ConsumerWidget {
  const OrderListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('订单')),
      // body: const SafeArea(child: _OrderList()),
    );
  }
}

// class _OrderList extends ConsumerWidget {
//   const _OrderList();

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final asyncPagination = ref.watch(orderPaginationProvider);
//     return switch (asyncPagination) {
//       AsyncData(value: final pagination) =>
//         pagination.items.isEmpty
//             ? const BlankView()
//             : _listView(ref, pagination),
//       AsyncValue(isLoading: true) => const LoadingView(),
//       AsyncValue(:final error) => ErrorView(
//         error: error,
//         onPressed: () {
//           ref.invalidate(orderPaginationProvider);
//         },
//       ),
//     };
//   }

//   Widget _listView(WidgetRef ref, Pagination<Order> pagination) =>
//       LoadMoreListView.separated(
//         itemBuilder:
//             (BuildContext context, int index) =>
//                 OrderTile(pagination.items[index]),
//         separatorBuilder:
//             (BuildContext context, int index) => const SizedBox(height: 16),
//         itemCount: pagination.items.length,
//         hasMoreItem: pagination.hasMoreItems,
//         loadMoreWidget: const LoadMoreTile(),
//         onLoadMore: () => ref.read(orderPaginationProvider.notifier).loadMore(),
//         onRefresh: () => ref.refresh(orderPaginationProvider.future),
//       );
// }
