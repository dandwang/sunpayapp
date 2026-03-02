import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../common/regular_expressions.dart';
import '../extensions/transfer_mixin.dart';
import '../i18n/strings.g.dart';
import '../models/transfer.dart';
import '../providers/apis.dart';
import '../providers/transfer.dart';
import '../utils/overlays.dart';
import '../utils/routes.dart';
import '../widgets/buttons.dart';

class Transfer2LantonPayPage extends StatelessWidget with TransferMixin {
  const Transfer2LantonPayPage({
    super.key,
    this.account,
    this.amount,
    this.coin,
  });

  /// 可能是扫码过来，带入金额和币种
  final String? account;
  final String? amount;
  final String? coin;

  @override
  Widget build(BuildContext context) {
    final child = SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 25),
      child: Column(
        children: [
          buildHeader(
            assetName: 'transfer_lanton.png',
            title: t.transfer.toOthersHintText,
          ),
          const SizedBox(height: 10),
          buildAccount(title: t.transfer.account, account: account),
          buildAmount(amount: amount, coin: coin),
          buildRemark(),
          buildSummary(
            initAccount: account,
            initAmount: amount,
            initCoin: coin,
          ),
          const SizedBox(height: 50),
          _SubmitButton(
            initAccount: account,
            initAmount: amount,
            initCoin: coin,
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Text(t.transfer.self),
      ),
      backgroundColor: Colors.white,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: SafeArea(child: child),
      ),
    );
  }
}

class _SubmitButton extends ConsumerWidget with TransferMixin {
  const _SubmitButton({this.initAccount, this.initAmount, this.initCoin});
  final String? initAccount;
  final String? initAmount;
  final String? initCoin;

  Future<void> onSubmitted(WidgetRef ref) async {
    try {
      final coin = ref
          .read(selectedCoinProvider('TRANSFER', initCoin))
          .value!
          .currencyCode;
      final amount = ref.read(amountProvider(initAmount))!;
      final allCurrencies = ref.read(apiGetCurrenciesProvider).value;
      if (allCurrencies != null) {
        final m = allCurrencies
            .firstWhere((e) => e.currency == coin)
            .displayDecimals;
        final hasMatch = regexDigitsLimitedDecimal(13, m).hasMatch(amount);
        if (!hasMatch) {
          ref
              .read(amountErrorProvider.notifier)
              .set(t.transfer.amountPrecision(m: m));
          return;
        }
      }
      ref.read(loadingProvider.notifier).set(true);
      final remainAmount = await ref.read(
        apiGetAmountRemainsProvider(bizType: 'TRANSFER', coin: coin).future,
      );
      if (Decimal.parse(remainAmount) < Decimal.parse(amount)) {
        throw t.transfer.amountRemain(amount: '$remainAmount $coin');
      }
      if (!ref.context.mounted) return;
      final flag = switch (initAccount) {
        != null => Lanton2LantonFlag.scan,
        _ => Lanton2LantonFlag.inner,
      };
      final data = TransferPreview(
        user: ref.read(accountProvider(initAccount))!,
        amount: amount,
        coin: coin,
        fees: ref.read(feeProvider),
        remark: ref.read(remarkProvider),
        lanton2lantonFlag: flag,
      );
      ref.context.pushNamed(AppRoute.transferConfirm.name, extra: data);
    } catch (e) {
      if (ref.context.mounted) {
        showErrorToast(e);
      }
    } finally {
      ref.read(loadingProvider.notifier).set(false);
    }
  }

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
    final loading = ref.watch(loadingProvider);
    final state = loading
        ? ButtonState.loading
        : enabled
        ? ButtonState.enabled
        : ButtonState.disabled;
    return StateButton(
      label: t.transfer.self,
      state: state,
      onPressed: () => onSubmitted(ref),
    );
  }
}
