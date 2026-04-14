import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../i18n/strings.g.dart';
import '../providers/batch_transfer.dart';
import '../widgets/views.dart';
import '../widgets/sheets.dart';
import '/widgets/scaffolds.dart';

/// 批量转账
class BatchTransferPage extends ConsumerWidget {
  const BatchTransferPage({ super.key, required this.orderId, });
  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    final data = ref.watch(getBatchTransferDetailProvider(orderId));
    final contentView = switch (data) {
      AsyncValue(isLoading: true) => const Center(
        child: CupertinoActivityIndicator(),
      ),
      AsyncData(:final value) => BillDetailSheet(
        bill: value.billData!,
        showButtons: false,
        showBar: false,
      ),
      AsyncValue(:final error) => ErrorView(
        error: error!,
        onPressed: () {
          ref.invalidate(getBatchTransferDetailProvider);
        },
      ),
    };

    return AppScaffold(
      appBar: ScaffoldAppBar(
        title: Text(t.batchTransfer.self),
      ),
      body: contentView,
    );
  }
}