import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../i18n/strings.g.dart';
import '../models/thunes/client.dart';
import '../providers/paginations.dart';
import '../utils/misc.dart';
import '../widgets/tiles.dart';
import '../widgets/views.dart';
import '/widgets/scaffolds.dart';

class ThunesOrderListPage extends ConsumerWidget {
  const ThunesOrderListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppScaffold(
      appBar: ScaffoldAppBar(title: Text(context.t.thunes.orderList)),
      body: const SafeArea(child: _ListView()),
    );
  }
}

class _ListView extends ConsumerWidget {
  const _ListView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = thunesOrderPaginationProvider;
    final asyncPagination = ref.watch(provider);
    return PaginationView<ThunesOrder, ThunesOrder>(
      asyncPagination: asyncPagination,
      modelsToItems: passThrough,
      itemBuilder: (context, item) => ThunesOrderTile(item),
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      onRefresh: () => ref.refresh(provider.future),
      onLoadMore: () => ref.read(provider.notifier).loadMore(),
      onReload: () => ref.invalidate(provider, asReload: true),
    );
  }
}
