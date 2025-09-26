import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lanton/extensions/object.dart';
import 'package:lanton/models/thunes.dart';
import 'package:loadmore_listview/loadmore_listview.dart';

import '../i18n/strings.g.dart';
import '../models/paginations.dart';
import '../providers/paginations.dart';
import '../utils/colors.dart';
import '../widgets/tiles.dart';
import '../widgets/views.dart';

final _paginationProvider = thunesContactPaginationProvider;

class ThunesContactListPage extends ConsumerWidget {
  const ThunesContactListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(context.t.thunes.contacts)),
      body: const SafeArea(child: _ListView()),
    );
  }
}

class _ListView extends ConsumerWidget {
  const _ListView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncPagination = ref.watch(_paginationProvider).unwrapPrevious();
    return switch (asyncPagination) {
      AsyncLoading() => const LoadingView(),
      AsyncData(value: final pagination) =>
        pagination.items.isEmpty
            ? RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => ref.refresh(_paginationProvider.future),
              child: Stack(children: [ListView(), const BlankView()]),
            )
            : _listView(ref, pagination),
      AsyncError(:final error) => ErrorView(
        error: error.errorMessage ?? t.error.common.network,
        onPressed: () => ref.invalidate(_paginationProvider),
      ),
    };
  }

  Widget _listView(WidgetRef ref, Pagination<ThunesContact> pagination) {
    final items = pagination.items;
    return LoadMoreListView.separated(
      itemBuilder:
          (BuildContext context, int index) =>
              ThunesContactTile(items[index]),
      separatorBuilder:
          (BuildContext context, int index) => const SizedBox(height: 16),
      itemCount: items.length,
      hasMoreItem: pagination.hasMoreItems,
      loadMoreWidget: const LoadMoreTile(),
      onLoadMore: () => ref.read(_paginationProvider.notifier).loadMore(),
      onRefresh: () => ref.refresh(_paginationProvider.future),
    );
  }
}
