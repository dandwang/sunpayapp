import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/asset.dart';
import '../widgets/tiles.dart';
import '../widgets/views.dart';

class AssetListPage extends ConsumerWidget {
  const AssetListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assets = [
      Asset(code: 'USD', balance: '10'),
      Asset(code: 'KHR', balance: '20'),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('资产列表')),
      body: SafeArea(
        child: ListView.separated(
          itemCount: assets.length,
          itemBuilder: (context, i) => AssetTile(assets[i]),
          separatorBuilder: (context, index) => Container(height: 12),
        ),
      ),
    );
  }
}
