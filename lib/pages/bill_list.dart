import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/models/bill.dart';

import '../widgets/views.dart';

class BillListPage extends ConsumerWidget {
  const BillListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dailyBills = [
      DailyBill(items: [BillItem(title: 'taobao'), BillItem(title: 'douyin')]),
      DailyBill(items: [BillItem(title: 'bank 1'), BillItem(title: 'bank 2')]),
      DailyBill(
        items: [BillItem(title: 'taobao 1'), BillItem(title: 'douyin 1')],
      ),
      DailyBill(items: [BillItem(title: 'bank 1'), BillItem(title: 'bank 2')]),
      DailyBill(
        items: [BillItem(title: 'taobao 2'), BillItem(title: 'douyin 2')],
      ),
      DailyBill(items: [BillItem(title: 'bank 1'), BillItem(title: 'bank 2')]),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('账单')),
      body: SafeArea(child: BillListView(dailyBills: dailyBills)),
    );
  }
}
