import 'package:flutter/material.dart';
import 'package:sunpay/widgets/sheets.dart';

import '../models/bill.dart';

class AlbumBillDetail extends StatelessWidget {
  final BillItem bill;

  const AlbumBillDetail({required this.bill});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('账单')),
      body: SafeArea(child: BillDetailSheet(bill: bill)),
    );
  }
}
