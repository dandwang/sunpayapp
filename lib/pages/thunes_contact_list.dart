import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../i18n/strings.g.dart';
import '../models/thunes/client.dart';
import '../providers/paginations.dart';
import '../utils/misc.dart';
import '../widgets/tiles.dart';
import '../widgets/views.dart';
import '/widgets/scaffolds.dart';

class ThunesContactListPage extends ConsumerWidget {
  final String? withdrawWayId;

  const ThunesContactListPage({super.key, this.withdrawWayId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppScaffold(
      appBar: ScaffoldAppBar(title: Text(context.t.thunes.contacts)),
      body: SafeArea(child: _ListView(withdrawWayId)),
    );
  }
}

class _ListView extends ConsumerWidget {
  final String? withdrawWayId;

  const _ListView(this.withdrawWayId);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = thunesContactPaginationProvider(withdrawWayId);
    final asyncPagination = ref.watch(provider);
    return PaginationView<ThunesContact, ThunesContact>(
      asyncPagination: asyncPagination,
      modelsToItems: passThrough,
      itemBuilder: (context, item) => ThunesContactTile(item),
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      onRefresh: () => ref.refresh(provider.future),
      onLoadMore: () => ref.read(provider.notifier).loadMore(),
      onReload: () => ref.invalidate(provider, asReload: true),
    );
  }
}
