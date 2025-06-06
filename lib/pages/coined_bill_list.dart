import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/providers/me.dart';

import '../common/utils/text.dart';
import '../models/assets.dart';
import '../models/user.dart';
import '../widgets/views.dart';

class CoinedBillListPage extends ConsumerWidget {
  final BillAsset asset;
  const CoinedBillListPage({super.key, required this.asset});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).valueOrNull;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        foregroundColor: Colors.white,
        backgroundColor: Colors.transparent,
        title: makeText('${asset.symbol} 账单', color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/bill_background.png'),
            fit: BoxFit.fill,
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: makeText('账号', color: Colors.white),
              ),
              Container(
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: makeText(me?.account ?? User.noAccount, color: Colors.white),
              ),
              Text(
                '余额',
                style: makeTextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
              Text.rich(
                textAlign: TextAlign.center,
                TextSpan(
                  // text: '\$',
                  // style: makeTextStyle(
                  //   color: Colors.white,
                  //   size: AppFontSize.large,
                  //   weight: AppFontWeight.bold,
                  // ),
                  children: [
                    TextSpan(
                      text: '${asset.balance} ${asset.symbol}',
                      style: makeTextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        weight: AppFontWeight.semiBold,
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
                  child: BillListView(symbol: asset.symbol),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
