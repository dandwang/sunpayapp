import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../common/regular_expressions.dart';
import '../extensions/text_style.dart';
import '../extensions/transfer_mixin.dart';
import '../i18n/strings.g.dart';
import '../models/transfer.dart';
import '../providers/apis.dart';
import '../providers/transfer.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import '../utils/overlays.dart';
import '../utils/routes.dart';
import '../utils/sheets.dart';
import '../widgets/buttons.dart';
import '../widgets/sheets.dart';
import '../widgets/views.dart';
import '/widgets/scaffolds.dart';

class Transfer2BakongBankPage extends StatelessWidget with TransferMixin {
  const Transfer2BakongBankPage({super.key});

  @override
  Widget build(BuildContext context) {
    final child = SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        children: [
          buildHeader(
            assetName: 'transfer_bakong.png',
            title: t.transfer.toBakongBankHintText,
          ),
          const SizedBox(height: 10),
          _SelectBank(),
          const SizedBox(height: 10),
          buildAccount(
            title: t.transfer.bankAccount,
            showAccountName: true,
            mode: TransferMode.bakongBank,
          ),
          const SizedBox(height: 10),
          buildAmount(mode: TransferMode.bakongBank),
          buildRemark(isRequired: true),
          // buildFavorite(),
          const Divider(
            indent: 15,
            endIndent: 15,
            color: AppColors.greyEE,
            thickness: 0.5,
          ),
          buildSummary(mode: TransferMode.bakongBank),
          const SizedBox(height: 20),
          _SubmitButton(),
        ],
      ),
    );

    return AppScaffold(
      useInverse: true,
      appBar: ScaffoldAppBar(title: Text(t.transfer.self)),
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

class _SelectBank extends ConsumerWidget {
  Future<void> onBankPick(WidgetRef ref) async {
    final bank = await showAppSheet<TransferBank>(
      ref.context,
      isScrollControlled: false,
      builder: (_) => _BankSheetView(),
    );
    if (bank != null) {
      ref.read(transferSelectedBankProvider.notifier).set(bank);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(getBakongBanksProvider, (_, _) {});
    final bank = ref.watch(transferSelectedBankProvider);
    return SelectorView(
      useInverse: true,
      title: t.transfer.bankName,
      placeholder: t.transfer.pBankName,
      value: bank?.name,
      onTap: () => onBankPick(ref),
    );
  }
}

class _SubmitButton extends ConsumerWidget with TransferMixin {
  Future<void> onSubmit(
    WidgetRef ref,
    String amount,
    String coin,
    TransferUser account,
    TransferBank bank,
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
          bizType: 'TRANSFER_BANK',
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
      final data = TransferPreview(
        mode: TransferMode.bakongBank,
        user: account,
        amount: amount,
        coin: coin,
        bank: bank,
        remark: ref.read(remarkProvider),
        fees: ref.read(feeProvider),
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
      transferEnabledSubmitProvider(null, null, null, TransferMode.bakongBank),
    );
    final bank = ref.watch(transferSelectedBankProvider);
    final remark = ref.watch(remarkProvider);
    final loading = ref.watch(loadingProvider);
    final disabled = bank == null || (!enabled) || remark.length < 2;
    final state = disabled ? ButtonState.disabled : ButtonState.enabled;
    return StateButton(
      label: t.transfer.self,
      state: loading ? ButtonState.loading : state,
      onPressed: () {
        onSubmit(
          ref,
          ref.read(amountProvider(null))!,
          ref.read(selectedCoinProvider('TRANSFER_BANK')).value!.currencyCode,
          ref.read(accountProvider(null))!,
          bank!,
        );
      },
    );
  }
}

class _BankSheetView extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final keyword = ref.watch(
      stringValueProvider(StringValueClan.transferBank),
    );
    final banks = ref.watch(getBakongBanksProvider);
    final listView = switch (banks) {
      AsyncValue(isLoading: true) => const SizedBox(
        height: 220,
        child: Center(child: CupertinoActivityIndicator()),
      ),
      AsyncData(:final value) => Builder(
        builder: (_) {
          final banks = value
              .where(
                (e) => e.name.toLowerCase().contains(keyword.toLowerCase()),
              )
              .toList();
          return SingleChildScrollView(
            child: Column(
              children: [
                ...List.generate(banks.length, (index) {
                  return _BankTile(
                    icon: banks[index].icon,
                    name: banks[index].name,
                    onTap: () {
                      Navigator.of(context).pop(banks[index]);
                    },
                  );
                }),
                const SheetBottom(),
              ],
            ),
          );
        },
      ),
      AsyncValue(:final error) => SizedBox(
        height: 220,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('$error', style: const TextStyle().grey8F()),
            FilledButton.icon(
              onPressed: () {
                ref.invalidate(getBakongBanksProvider);
              },
              label: Text(t.common.reload),
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
      ),
    };

    final child = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 5),
        Container(
          width: 60,
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.greyC5,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        ListTile(
          leading: Image.asset('assets/bank_card.png'),
          title: Text(t.transfer.bankName),
        ),
        TextInputView(
          placeholder: t.common.search,
          leading: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8),
            child: Icon(Icons.search, color: AppColors.grey8F),
          ),
          onChanged: (text) {
            ref
                .read(
                  stringValueProvider(StringValueClan.transferBank).notifier,
                )
                .set(text);
          },
        ),
        const SizedBox(height: 10),
        Expanded(child: listView),
      ],
    );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: child,
    );
  }
}

class _BankTile extends StatelessWidget {
  const _BankTile({this.icon, required this.name, required this.onTap});
  final String? icon;
  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Widget leading;
    if (icon != null && icon!.startsWith('http')) {
      leading = Image.network(icon!);
    } else {
      leading = Image.asset('assets/bakong_bank_logo.png');
    }
    leading = SizedBox(width: 40, child: leading);
    return Column(
      children: [
        ListTile(
          minTileHeight: 35,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 10,
            horizontal: 15,
          ),
          leading: leading,
          title: Text(name),
          onTap: onTap,
        ),
        const Divider(
          indent: 15,
          endIndent: 15,
          color: AppColors.greyEE,
          thickness: 0,
        ),
      ],
    );
  }
}
