import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../i18n/strings.g.dart';
import '../models/assets.dart';
import '../models/user.dart';
import '../providers/me.dart';
import '../utils/constants.dart';
import '../widgets/text.dart';
import '../widgets/views.dart';

class CoinedBillListPage extends ConsumerWidget {
  final BillAsset asset;
  const CoinedBillListPage({super.key, required this.asset});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).valueOrNull;
    final child = Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        foregroundColor: Colors.white,
        backgroundColor: Colors.transparent,
        title: AppText('${asset.symbol} ${t.bill.self}', color: Colors.white),
      ),
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('$assetPath/bill_background.png'),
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
                child: AppText(t.user.account, color: Colors.white),
              ),
              Container(
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AppText(
                  me?.displayedAccount ?? User.noAccount,
                  color: Colors.white,
                ),
              ),
              Text(
                t.finance.balance,
                style: makeTextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
              Text.rich(
                textAlign: TextAlign.center,
                TextSpan(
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
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20)
                    ),
                  ),
                  child: BillListView(asset: asset),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return Stack(
      alignment: const Alignment(1.3, -0.85),
      children: [
        child,
        Image.asset('$assetPath/coined_list_logo.png'),
      ],
    );
  }
}
