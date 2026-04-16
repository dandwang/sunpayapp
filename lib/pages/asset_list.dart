import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../extensions/object.dart';
import '../i18n/strings.g.dart';
import '../models/assets.dart';
import '../providers/apis.dart';
import '../utils/colors.dart';
import '../widgets/tiles.dart';
import '../widgets/views.dart';
import '/widgets/scaffolds.dart';

class AssetListPage extends ConsumerWidget {
  const AssetListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppScaffold(
      appBar: ScaffoldAppBar(title: Text(t.finance.asset.self)),
      body: const SafeArea(child: _AssetList()),
    );
  }
}

class _AssetList extends ConsumerWidget {
  const _AssetList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assetListProvider = apiGetAssetListProvider;
    final asyncValue = ref.watch(assetListProvider);
    return switch (asyncValue) {
      AsyncValue(isLoading: true) => const LoadingView(),
      AsyncData(value: final assets) =>
        assets.isEmpty
            ? RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => ref.refresh(assetListProvider.future),
              child: Stack(children: [ListView(), const BlankView()]),
            )
            : _listView(ref, assets),
      AsyncValue(:final error) => ErrorView(
        error: error?.errorMessage ?? t.error.common.network,
        onPressed: () => ref.invalidate(assetListProvider),
      ),
    };
  }

  Widget _listView(WidgetRef ref, List<BillAsset> assets) => ListView.separated(
    itemCount: assets.length,
    itemBuilder: (context, i) => AssetTile(assets[i]),
    separatorBuilder: (context, index) => Container(height: 12),
  );
}
