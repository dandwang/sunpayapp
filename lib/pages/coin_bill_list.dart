import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/models/bill.dart';

import '../common/utils/text.dart';
import '../models/coin.dart';
import '../utils/colors.dart';
import '../widgets/views.dart';

class CoinBillListPage extends ConsumerWidget {
  final String symbol;
  const CoinBillListPage({super.key, required this.symbol});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // final dailyBills = [
    //   DailyBill(items: [BillItem(title: 'taobao'), BillItem(title: 'douyin')]),
    //   DailyBill(items: [BillItem(title: 'bank 1'), BillItem(title: 'bank 2')]),
    //   DailyBill(
    //     items: [BillItem(title: 'taobao 1'), BillItem(title: 'douyin 1')],
    //   ),
    //   DailyBill(items: [BillItem(title: 'bank 1'), BillItem(title: 'bank 2')]),
    //   DailyBill(
    //     items: [BillItem(title: 'taobao 2'), BillItem(title: 'douyin 2')],
    //   ),
    //   DailyBill(items: [BillItem(title: 'bank 1'), BillItem(title: 'bank 2')]),
    // ];
    print(MediaQuery.of(context).viewPadding);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        foregroundColor: Colors.white,
        backgroundColor: Colors.transparent,
        title: makeText('账单', color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/bill_background.png'),
            fit: BoxFit.fill,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: MediaQuery.of(context).viewPadding.top + kToolbarHeight,
            ),
            Container(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: makeText('账号', color: Colors.white),
            ),
            Container(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: makeText('000 123 123', color: Colors.white),
            ),
            Text(
              '可用余额',
              style: makeTextStyle(color: Colors.white),
              textAlign: TextAlign.center,
            ),
            Text.rich(
              textAlign: TextAlign.center,
              TextSpan(
                text: '\$',
                style: makeTextStyle(
                  color: Colors.white,
                  size: AppFontSize.large,
                  weight: AppFontWeight.bold,
                ),
                children: [
                  TextSpan(
                    text: '1,245.00',
                    style: makeTextStyle(
                      fontSize: 34,
                      weight: AppFontWeight.semiBold,
                    ),
                  ),
                ],
              ),
            ),
            Text.rich(
              textAlign: TextAlign.center,
              TextSpan(
                text: '账户余额: ',
                style: makeTextStyle(
                  color: Colors.white.withAlpha(128),
                  size: AppFontSize.mediumSmall,
                  weight: AppFontWeight.normal,
                ),
                children: [
                  TextSpan(
                    text: '100,234 USD',
                    style: makeTextStyle(
                      color: Colors.white,
                      size: AppFontSize.mediumSmall,
                      weight: AppFontWeight.medium,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                // child: BillListView(dailyBills: dailyBills),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
