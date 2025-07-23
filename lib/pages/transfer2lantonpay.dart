import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../extensions/transfer_mixin.dart';
import '../i18n/strings.g.dart';
import '../models/transfer.dart';
import '../providers/transfer.dart';
import '../utils/routes.dart';
import '../widgets/buttons.dart';


class Transfer2LantonPayPage extends StatelessWidget with TransferMixin {
  const Transfer2LantonPayPage({ 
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
        title: Text(t.transfer.self),
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            buildHeader(
              assetName: 'transfer_lanton.png', 
              title: t.transfer.toLantonHintText,
            ),
            const SizedBox(height: 10,),
            buildAccount(
              title: t.transfer.account, 
              account: account,
            ),
            buildAmount(amount: amount, coin: coin,),
            buildRemark(),
            buildSummary(
              initAccount: account, 
              initAmount: amount, 
              initCoin: coin,
            ),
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
    final enabled = ref.watch(
      transferEnabledSubmitProvider(
        initAccount,
        initAmount,
        initCoin,
        TransferMode.lantonPay,
      ),
    );
    final state = enabled ? ButtonState.enabled : ButtonState.disabled;
    return StateButton(
      label: t.transfer.self, 
      state: state,
      onPressed: () {
        final data = TransferPreview(
          user: ref.read(accountProvider(initAccount))!, 
          amount: ref.read(amountProvider(initAmount))!, 
          coin: ref.read(lantonPayCoinProvider(initCoin)).value!.currencyCode,
          fees: ref.read(feeProvider),
          remark: ref.read(remarkProvider)
        );
        context.pushNamed(
          AppRoute.transferConfirm.name, 
          extra: data,
        );
      },
    );
  }
}