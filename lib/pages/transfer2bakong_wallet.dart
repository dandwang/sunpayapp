import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../extensions/transfer_mixin.dart';
import '../i18n/strings.g.dart';
import '../models/transfer.dart';
import '../utils/colors.dart';
import '../utils/routes.dart';
import '../widgets/buttons.dart';
import '../common/regular_expressions.dart';
import '../providers/apis.dart';
import '../utils/overlays.dart';

class Transfer2BakongWalletPage extends StatelessWidget with TransferMixin {
  const Transfer2BakongWalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    final contentView = SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        children: [
          buildHeader(
            assetName: 'transfer_bakong.png',
            title: t.transfer.toBakongWallet,
          ),
          const SizedBox(height: 10),
          buildAccount(
            title: t.transfer.bakongAccount,
            showAccountName: true,
            mode: TransferMode.bakongWallet,
          ),
          const SizedBox(height: 15),
          buildAmount(mode: TransferMode.bakongWallet),
          const SizedBox(height: 15),
          buildRemark(isRequired: true),
          // buildFavorite(),
          const SizedBox(height: 10),
          const Divider(
            indent: 15,
            endIndent: 15,
            color: AppColors.greyEE,
            thickness: 0.5,
          ),
          buildSummary(mode: TransferMode.bakongWallet),
          const SizedBox(height: 30),
          _SubmitButton(),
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
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: contentView,
      ),
    );
  }
}

class _SubmitButton extends ConsumerWidget with TransferMixin {
  Future<void> onSubmit(
    WidgetRef ref,
    String amount,
    String coin,
    TransferUser account,
  ) async {
    try {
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
        apiGetAmountRemainsProvider(
          bizType: 'TRANSFER_BAKONG_WALLET',
          coin: coin,
        ).future,
      );
      if (Decimal.parse(remainAmount) < Decimal.parse(amount)) {
        throw t.transfer.amountRemain(amount: '$remainAmount $coin');
      }
      final balance = await ref.read(apiGetBalanceProvider(coin).future);
      if (!ref.context.mounted) return;
      if (Decimal.parse(amount) > Decimal.parse(balance)) {
        ref.read(amountErrorProvider.notifier).set(t.transfer.lessBalance);
        return;
      }
      final mode = switch (account.mode == TransferMode.lantonPay) {
        true => TransferMode.lantonPay,
        _ => TransferMode.bakongWallet,
      };
      final flag = switch (account.mode == TransferMode.lantonPay) {
        true => Lanton2LantonFlag.inner,
        _ => Lanton2LantonFlag.wallet,
      };
      final data = TransferPreview(
        user: account,
        amount: amount,
        coin: coin,
        fees: ref.read(feeProvider),
        remark: ref.read(remarkProvider),
        mode: mode,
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
    final account = ref.watch(accountProvider(null));
    final amount = ref.watch(amountProvider(null));
    final coin = ref.watch(
      selectedCoinProvider(TransferMode.bakongWallet.bizType),
    );
    final loading = ref.watch(loadingProvider);
    final remark = ref.watch(remarkProvider);
    final disabled =
        account == null ||
        amount == null ||
        coin.value == null ||
        remark.length < 2;
    final state = disabled ? ButtonState.disabled : ButtonState.enabled;
    return StateButton(
      label: t.transfer.self,
      state: loading ? ButtonState.loading : state,
      onPressed: () {
        onSubmit(
          ref,
          ref.read(amountProvider(null))!,
          coin.value!.currencyCode,
          ref.read(accountProvider(null))!,
        );
      },
    );
  }
}
