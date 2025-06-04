import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/providers/apis.dart';

import '../models/asset.dart';
import '../widgets/tiles.dart';
import '../widgets/views.dart';

class AssetListPage extends ConsumerWidget {
  const AssetListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('资产列表')),
      body: const SafeArea(child: _AssetList()),
    );
  }
}

class _AssetList extends ConsumerWidget {
  const _AssetList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = apiGetAssetListProvider;
    final asyncValue = ref.watch(provider);
    return switch (asyncValue) {
      AsyncData(value: final assets) =>
        assets.isEmpty ? const BlankView() : _listView(ref, assets),
      AsyncValue(isLoading: true) => const LoadingView(),
      AsyncValue(:final error) => ErrorView(
        error: error,
        onPressed: () {
          ref.invalidate(provider);
        },
      ),
    };
  }

  Widget _listView(WidgetRef ref, List<Asset> assets) => ListView.separated(
    itemCount: assets.length,
    itemBuilder: (context, i) => AssetTile(assets[i]),
    separatorBuilder: (context, index) => Container(height: 12),
  );
  // LoadMoreListView.separated(
  //   itemBuilder:
  //       (BuildContext context, int index) =>
  //           OrderTile(pagination.items[index]),
  //   separatorBuilder:
  //       (BuildContext context, int index) => const SizedBox(height: 16),
  //   itemCount: pagination.items.length,
  //   hasMoreItem: pagination.hasMoreItems,
  //   loadMoreWidget: const LoadMoreTile(),
  //   onLoadMore: () => ref.read(orderPaginationProvider.notifier).loadMore(),
  //   onRefresh: () => ref.refresh(orderPaginationProvider.future),
  // );
}
