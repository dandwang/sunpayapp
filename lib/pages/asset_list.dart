import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/providers/apis.dart';

import '../i18n/strings.g.dart';
import '../models/assets.dart';
import '../widgets/tiles.dart';
import '../widgets/views.dart';

class AssetListPage extends ConsumerWidget {
  const AssetListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(t.finance.asset.self)),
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
      AsyncData(value: final assets) =>
        assets.isEmpty ? const BlankView() : _listView(ref, assets),
      AsyncValue(isLoading: true) => const LoadingView(),
      AsyncValue(:final error) => ErrorView(
        error: error,
        onPressed: () {
          ref.invalidate(assetListProvider);
        },
      ),
    };
  }

  Widget _listView(WidgetRef ref, List<BillAsset> assets) => ListView.separated(
    itemCount: assets.length,
    itemBuilder: (context, i) => AssetTile(assets[i]),
    separatorBuilder: (context, index) => Container(height: 12),
  );
}
