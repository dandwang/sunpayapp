import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/extensions/transfer_mixin.dart';
import 'package:sunpay/models/transfer.dart';
import 'package:sunpay/utils/routes.dart';
import 'package:sunpay/widgets/buttons.dart';


class Transfer2SunpayPage extends StatelessWidget with TransferMixin {
  const Transfer2SunpayPage({ 
    super.key,
    this.account,
    this.amount,
    this.coin
  });
  /// 可能是扫码过来，带入金额和币种
  final String? account;
  final String? amount;
  final String? coin;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text('Transfers'),
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            buildHeader(
              assetName: 'transfer_sunpay.png', 
              title: 'Transfer to other Sunpay Account',
            ),
            const SizedBox(height: 10,),
            buildAccount(title: '收款人账户', account: account),
            buildAmount(amount: amount, coin: coin, showCoinPicker: true),
            buildRemark(),
            buildSummary(hasFee: false),
            const SizedBox(height: 50,),
            _SubmitButton(
              initAccount: account,
              initAmount: amount,
              initCoin: coin,
            ),
          ],
        ),
      ),
    );
  }
}

class _SubmitButton extends ConsumerWidget with TransferMixin {
  const _SubmitButton({
    this.initAccount,
    this.initAmount,
    this.initCoin
  });
  final String? initAccount;
  final String? initAmount;
  final String? initCoin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(accountProvider(initAccount));
    final amount = ref.watch(amountProvider(initAmount));
    final coin = ref.watch(coinProvider(initCoin));
    final disabled = account == null || amount == null;
    final state = disabled ? ButtonState.disabled : ButtonState.enabled;
    return StateButton(
      label: 'Transfer', 
      state: state,
      onPressed: () {
        final data = TransferPreview(
          user: account!, 
          amount: amount!, 
          coin: coin.symbol
        );
        context.pushNamed(
          AppRoute.transferConfirm.name, 
          extra: data,
        );
      },
    );
  }
}