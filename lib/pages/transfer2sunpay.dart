import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sunpay/extensions/transfer_mixin.dart';
import 'package:sunpay/i18n/strings.g.dart';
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
        title: Text(t.transfer.self),
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            buildHeader(
              assetName: 'transfer_sunpay.png', 
              title: t.transfer.toSunpayHintText,
            ),
            const SizedBox(height: 10,),
            buildAccount(
              title: t.transfer.account, 
              account: account,
            ),
            buildAmount(amount: amount, coin: coin, showCoinPicker: true),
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

class _Account extends ConsumerStatefulWidget {
  const _Account(this.initValue);
  final String? initValue;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _AccountState();
}

class _AccountState extends ConsumerState<_Account> with TransferMixin {
  Timer? timer;

  fetchAccount() async {
    if (timer != null) {
      timer?.cancel();
    }
    timer = Timer(const Duration(milliseconds: 500), () {
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(accountProvider(widget.initValue), (_, __) {});
    return buildSummary(hasFee: true);
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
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
    final account = ref.read(accountProvider(initAccount));
    final amount = ref.read(amountProvider(initAmount));
    final coin = ref.read(coinProvider(initCoin));
    final enabled = ref.watch(enabledSubmitButton);
    final fees = ref.read(feeProvider);
    final state = enabled ? ButtonState.enabled : ButtonState.disabled;
    return StateButton(
      label: t.transfer.self, 
      state: state,
      onPressed: () {
        final data = TransferPreview(
          user: account!, 
          amount: amount!, 
          coin: coin.symbol,
          fees: fees
        );
        context.pushNamed(
          AppRoute.transferConfirm.name, 
          extra: data,
        );
      },
    );
  }
}