import 'dart:async';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:collection/collection.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../utils/dialogs.dart';
import '../extensions/text_style.dart';
import '../providers/scan_to_pay.dart';
import '../utils/geometries.dart';
import '../utils/sheets.dart';
import '../widgets/sheets.dart';
import '../providers/pay_crypto.dart';
import '../extensions/string.dart';
import '../i18n/strings.g.dart';
import '../models/order.dart';
import '../models/payee.dart';
import '../models/transfer.dart';
import '../models/user.dart';
import '../providers/apis.dart';
import '../providers/inputs.dart';
import '../providers/me.dart';
import '../providers/transfer.dart';
import '../utils/colors.dart';
import '../utils/overlays.dart';
import '../widgets/buttons.dart';
import '../widgets/cupertino_keyboard.dart';
import '../widgets/images.dart';
import '../widgets/inputs.dart';
import '../widgets/text.dart';
import '../widgets/tiles.dart';
import '../widgets/wrappers.dart';
import 'payment_process.dart';
import 'pin_code_verify.dart';
import '/widgets/scaffolds.dart';

class ScanToPayPage extends ConsumerStatefulWidget {
  final String qrcode;
  final Payee payee;
  const ScanToPayPage({super.key, required this.qrcode, required this.payee});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ScanToPayPageState();
}

mixin _Providers {
  TextInputProvider get remarkProvider =>
      textInputProvider(TextInputClan.remark);
}

abstract class _Scan2PayWrapper extends ConsumerWidget {
  _Scan2PayWrapper({required this.payee, required this.config}) {
    initCoin = switch (payee.coin) {
      != null => config.firstWhere((e) => e.currencyCode == payee.coin!.symbol),
      _ =>
        config.firstWhereOrNull((e) => e.currencyCode == 'KHR') ?? config.first,
    };
    canSwithReceiveCoin = payee.amount == null || payee.amount == '0';
  }

  final Payee payee;
  final List<TransferCoin> config;
  late final TransferCoin initCoin;
  late final bool canSwithReceiveCoin;
}

abstract class _Scan2PayStatefulWrapper extends ConsumerStatefulWidget {
  _Scan2PayStatefulWrapper({required this.payee, required this.config}) {
    initCoin = switch (payee.coin) {
      != null => config.firstWhere((e) => e.currencyCode == payee.coin!.symbol),
      _ =>
        config.firstWhereOrNull((e) => e.currencyCode == 'KHR') ?? config.first,
    };
    canSwithReceiveCoin = payee.amount == null || payee.amount == '0';
  }

  final Payee payee;
  final List<TransferCoin> config;
  late final TransferCoin initCoin;
  late final bool canSwithReceiveCoin;
}

class _ScanToPayPageState extends ConsumerState<ScanToPayPage> with _Providers {
  @override
  Widget build(BuildContext context) {
    final config = ref.watch(
      getTransferConfigProvider(bizType: 'TRANSFER_WALLET', dr: 1),
    );
    final contentView = switch (config) {
      AsyncValue(isLoading: true) => const Center(
        child: CupertinoActivityIndicator(),
      ),
      AsyncData(:final value) => Column(
        children: [
          const SizedBox(height: 8),
          _ReceiveAccount(payee: widget.payee),
          const SizedBox(height: 20),
          _Amount(payee: widget.payee, config: value),
          _DebitAmount(payee: widget.payee, config: value),
          _LimitAmount(payee: widget.payee, config: value),
          BoxWrapper(
            margin: const EdgeInsets.all(16),
            child: Column(
              children: [
                _BillAccount(payee: widget.payee, config: value),
                const AppDivider(margin: EdgeInsets.symmetric(horizontal: 16)),
                _Remark(),
              ],
            ),
          ),
          if (widget.payee.amount == null)
            Expanded(
              child: _Keyboard(payee: widget.payee, config: value),
            ),
          Container(height: 20),
        ],
      ),
      _ => const SizedBox(),
    };
    final submitButton = switch (config) {
      AsyncData(:final value) => _SubmitButton(
        payee: widget.payee,
        qrCode: widget.qrcode,
        config: value,
      ),
      _ => null,
    };

    return AppScaffold(
      appBar: ScaffoldAppBar(title: Image.asset('assets/scan2pay_title.png')),
      body: SafeArea(child: contentView),
      resizeToAvoidBottomInset: false,
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(bottom: bottomPadding),
        child: submitButton,
      ),
    );
  }
}

class _ReceiveAccount extends StatelessWidget {
  const _ReceiveAccount({required this.payee});
  final Payee payee;

  @override
  Widget build(BuildContext context) {
    return BoxWrapper(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: ListTile(
        leading: UriImage(payee.bankIcon, size: 48),
        title: Text(payee.account ?? payee.merchantName ?? ''),
        subtitle: payee.bank != null ? Text(payee.bank!) : null,
      ),
    );
  }
}

class _Amount extends _Scan2PayWrapper {
  _Amount({required super.payee, required super.config});

  void onPickCoin(WidgetRef ref) async {
    final coins = config.map((e) => e.currencyCode).toList();
    final selectedCoin = await showAppSheet<String>(
      ref.context,
      builder: (_) => ListTileSheet(
        title: t.transfer.pickCoin,
        items: coins,
        selectedItem: ref.read(scan2PayCoinProvider(initCoin)).currencyCode,
      ),
    );
    if (selectedCoin != null) {
      final coin = config.firstWhere((e) => e.currencyCode == selectedCoin);
      ref.read(scan2PayCoinProvider(initCoin).notifier).setCoin(coin);
    }
  }

  Widget buildCoin(WidgetRef ref, TransferCoin coin) {
    Widget coinView = Container(
      height: 24,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFF7D9FED),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        spacing: 3,
        children: [
          AppText(
            coin.currencyCode,
            color: Colors.white,
            size: AppFontSize.small,
            weight: AppFontWeight.medium,
          ),
          if (canSwithReceiveCoin)
            const Icon(Icons.keyboard_arrow_down, color: Colors.white),
        ],
      ),
    );
    if (canSwithReceiveCoin) {
      coinView = GestureDetector(child: coinView, onTap: () => onPickCoin(ref));
    }
    return coinView;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final amount = ref.watch(scan2PayAmountProvider(payee.amount));
    final coin = ref.watch(scan2PayCoinProvider(initCoin));
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.7,
          ),
          child: AutoSizeText(
            amount.isEmpty ? '0' : amount,
            style: makeTextStyle(fontSize: 54, weight: AppFontWeight.semiBold),
            maxLines: 1,
          ),
        ),
        const SizedBox(width: 4),
        buildCoin(ref, coin),
      ],
    );
  }
}

class _DebitAmount extends _Scan2PayStatefulWrapper {
  _DebitAmount({required super.payee, required super.config});
  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _DebitAmountState();
}

class _DebitAmountState extends ConsumerState<_DebitAmount> {
  Timer? timer;

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      scan2PayAmountProvider(widget.payee.amount),
      (_, _) => fetchCals(),
    );
    ref.listenManual(
      scan2PayBillCoinProvider(widget.initCoin),
      (_, _) => fetchCals(),
    );
    ref.listenManual(
      scan2PayCoinProvider(widget.initCoin),
      (_, _) => fetchCals(),
    );
  }

  void fetchCals() {
    if (timer != null) {
      timer?.cancel();
    }
    timer = Timer(const Duration(seconds: 1), () async {
      try {
        final coin = ref.read(scan2PayCoinProvider(widget.initCoin));
        final billCoin = ref.read(scan2PayBillCoinProvider(widget.initCoin));
        final amount = ref.read(scan2PayAmountProvider(widget.payee.amount));
        final decimalAmount = Decimal.tryParse(amount);
        if (decimalAmount == null || decimalAmount == Decimal.zero) {
          ref.read(scan2PayDebitAmountProvider.notifier).set('');
          return;
        }

        // 扣款和到账同一币种
        if (coin.currencyCode == billCoin.currencyCode) {
          final fees = coin.fees(1, amount) ?? '';
          final hasFee =
              fees.isNotEmpty && Decimal.tryParse(fees) != Decimal.zero;

          if (hasFee) {
            // 情况1：同一币种并包含手续费，借记金额为 principal + fees
            final totalDebit = (Decimal.parse(amount) + Decimal.parse(fees))
                .toString();
            final firstLine =
                '${t.transfer.debitAmount}: $totalDebit ${coin.currencyCode}';
            final secondLine = t.transfer.includeFees(
              fees: fees,
              currency: coin.currencyCode,
            );
            ref
                .read(scan2PayDebitAmountProvider.notifier)
                .set('$firstLine\n$secondLine');
          } else {
            // 情况2：同一币种不包含手续费 (保持现状，不展示)
            ref.read(scan2PayDebitAmountProvider.notifier).set('');
          }
          return;
        }

        // 扣款和到账非同一币种
        final provider = scan2PayCalsProvider(
          billCurrency: billCoin.currencyCode,
          receiveAmount: amount,
          receiveCurrency: coin.currencyCode,
        );
        final cals = await ref.read(provider.future);
        final cal = cals.firstWhere(
          (e) => e.payCurrency == billCoin.currencyCode,
        );

        // 此时扣款金额为 cal.payAmount，计算扣款币种对应的手续费
        final fees = billCoin.fees(1, cal.payAmount) ?? '';
        final hasFee =
            fees.isNotEmpty && Decimal.tryParse(fees) != Decimal.zero;

        // 借记金额为 cal.payAmount + fees
        final displayPayAmount = hasFee
            ? (Decimal.parse(cal.payAmount) + Decimal.parse(fees)).toString()
            : cal.payAmount;

        final firstLine = t.transfer.debitAmountApprox(
          payAmount: displayPayAmount,
          payCurrency: cal.payCurrency,
        );
        final secondLine = hasFee
            ? t.transfer.exchangeRateAndFee(
                rate: cal.rate,
                fees: fees,
                currency: billCoin.currencyCode,
              ) // 情况3：非同一币种并包含手续费
            : t.transfer.exchangeRateOnly(rate: cal.rate); // 情况4：非同一币种并不包含手续费

        ref
            .read(scan2PayDebitAmountProvider.notifier)
            .set('$firstLine\n$secondLine');
      } catch (e) {
        showErrorToast(e);
        ref.read(scan2PayDebitAmountProvider.notifier).set('');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final debitAmount = ref.watch(scan2PayDebitAmountProvider);
    final hasNewline = debitAmount.contains('\n');
    return switch (debitAmount.isEmpty) {
      true => const SizedBox(),
      _ => Container(
        decoration: BoxDecoration(
          color: const Color(0x1A3253A1),
          borderRadius: BorderRadius.circular(5),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: 10,
          vertical: hasNewline ? 6 : 4,
        ),
        margin: const EdgeInsets.only(bottom: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                debitAmount,
                textAlign: TextAlign.center,
                style: const TextStyle()
                    .colored(AppColors.primary)
                    .copyWith(height: 1.2),
              ),
            ),
          ],
        ),
      ),
    };
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }
}

class _LimitAmount extends _Scan2PayWrapper {
  _LimitAmount({required super.payee, required super.config});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coin = ref.watch(scan2PayCoinProvider(initCoin));
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 20, maxHeight: 30),
      child: Center(
        child: AutoSizeText(
          '${t.exchange.limitAmount}: ${coin.transferMin}~${coin.transferMax} ${coin.currencyCode}',
          style: TextStyle(color: AppColors.primary),
          minFontSize: 10,
        ),
      ),
    );
  }
}

class _BillAccount extends _Scan2PayWrapper {
  _BillAccount({required super.payee, required super.config});

  void onPickCoin(WidgetRef ref) async {
    final coin = ref.read(scan2PayBillCoinProvider(initCoin));
    final selectedCoin = await showAppSheet<String?>(
      ref.context,
      builder: (_) {
        return ListTileSheet(
          title: t.transfer.pickCoin,
          items: config.map((e) => e.currencyCode).toList(),
          selectedItem: coin.currencyCode,
        );
      },
    );
    if (selectedCoin != null && selectedCoin != coin.currencyCode) {
      final newCoin = config.firstWhere((e) => e.currencyCode == selectedCoin);
      ref.read(scan2PayBillCoinProvider(initCoin).notifier).set(newCoin);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).value;
    final billCoin = ref.watch(scan2PayBillCoinProvider(initCoin));
    final billCoinView = GestureDetector(
      onTap: () => onPickCoin(ref),
      child: Container(
        height: 24,
        decoration: BoxDecoration(
          color: const Color(0x1A3253A1),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.only(left: 8, right: 3),
        child: Row(
          spacing: 3,
          children: [
            Text(
              billCoin.currencyCode,
              style: const TextStyle().colored(AppColors.primary),
            ),
            Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.primary),
          ],
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          AppText(t.finance.payFrom, color: AppColors.hintText),
          const SizedBox(width: 8),
          Text(me?.displayedAccount ?? User.noAccount),
          const Spacer(),
          billCoinView,
        ],
      ),
    );
  }
}

class _Remark extends ConsumerWidget with _Providers {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(remarkProvider, (_, _) {});
    const iconSize = 16.0;
    const prefixSpacing = 16.0;
    return AppTextInput(
      inputProvider: remarkProvider,
      isDense: true,
      prefixIcon: Row(
        children: [
          const SizedBox(width: prefixSpacing),
          Image.asset('assets/edit.png', width: iconSize, height: iconSize),
        ],
      ),
      prefixIconConstraints: BoxConstraints.tight(
        const Size(prefixSpacing + iconSize, iconSize),
      ),
      hintText: t.common.remark,
    );
  }
}

class _Keyboard extends _Scan2PayWrapper {
  _Keyboard({required super.payee, required super.config});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coin = ref.watch(scan2PayCoinProvider(initCoin));
    final amountProvider = scan2PayAmountProvider(payee.amount);
    return CupertinoNumberKeyboard2(
      showDot: coin.allowInputDecimalPoint,
      padding: const EdgeInsets.symmetric(horizontal: 44),
      onInput: (value) {
        final inputText = ref.read(amountProvider);
        if (inputText.isEmpty && value == '.') {
          return;
        }
        if (inputText == '0' && value != '0' && value != '.') {
          ref.read(amountProvider.notifier).set(value);
          return;
        }
        final target = '$inputText$value';
        if (target.canBeInput(coin.regExpForInput)) {
          ref.read(amountProvider.notifier).set(target);
        }
      },
      onBackspace: () {
        final inputText = ref.read(amountProvider);
        ref.read(amountProvider.notifier).set(inputText.removeLast);
      },
    );
  }
}

class _SubmitButton extends _Scan2PayWrapper with _Providers {
  _SubmitButton({
    required super.payee,
    required super.config,
    required this.qrCode,
  });
  final String qrCode;

  bool isAvailable(String? min, String? max, String amount) {
    final decimalAmount = Decimal.parse(amount);
    if (min case final String minAmount) {
      if (Decimal.parse(minAmount) > decimalAmount) {
        return false;
      }
    }
    if (max case final String maxAmount) {
      if (Decimal.parse(maxAmount) < decimalAmount) {
        return false;
      }
    }
    return true;
  }

  void onSubmitted(WidgetRef ref) async {
    final amount = ref.read(scan2PayAmountProvider(payee.amount));
    final coin = ref.read(scan2PayCoinProvider(initCoin));
    final billCoin = ref.read(scan2PayBillCoinProvider(initCoin));
    try {
      showLoading();
      final provider = scan2PayCalsProvider(
        billCurrency: billCoin.currencyCode,
        receiveAmount: amount,
        receiveCurrency: coin.currencyCode,
      );
      final cals = await ref.read(provider.future);

      /// 判断其它币种是否满足支付
      if (!cals
          .firstWhere((e) => e.payCurrency == billCoin.currencyCode)
          .enough) {
        hideLoading();
        final firstEnouth = cals.firstWhereOrNull((e) => e.enough);
        if (firstEnouth == null) {
          throw t.transfer.lessBalance;
        } else {
          if (!ref.context.mounted) return;
          showAppDialog(
            context: ref.context,
            titleText: t.common.tips,
            contentText:
                '${t.scanQrcode.switchToCoin(coin: firstEnouth.payCurrency)}\n(${firstEnouth.payAmount}${firstEnouth.payCurrency})',
            onConfirm: () {
              final newCoin = config.firstWhere(
                (e) => e.currencyCode == firstEnouth.payCurrency,
              );
              ref
                  .read(scan2PayBillCoinProvider(initCoin).notifier)
                  .set(newCoin);
              ref.context.pop();
            },
          );
        }
        return;
      }

      final account = payee.account ?? payee.merchantName ?? '';
      final symbol = billCoin.currencyCode;
      final remark = ref.read(remarkProvider);
      final billAmount = cals
          .firstWhere((e) => e.payCurrency == billCoin.currencyCode)
          .payAmount;

      /// 查询支付额度是否满足
      final remainAmount = await ref.read(
        apiGetAmountRemainsProvider(
          bizType: 'TRANSFER_WALLET',
          coin: symbol,
        ).future,
      );
      if (Decimal.parse(remainAmount) < Decimal.parse(billAmount)) {
        throw t.transfer.amountRemain(amount: '$remainAmount $symbol');
      }
      hideLoading();

      final pinCode = await showPinCodeVerify(ref);
      if (pinCode == null) return;
      if (!ref.context.mounted) return;
      BakongOrder? order;
      await showPaymentProcess(
        context: ref.context,
        accountId: account,
        asyncPayment: () async {
          try {
            order = await ref.read(
              apiCreateBakongQrcodeOrderProvider(
                originalSymbol: coin.currencyCode,
                originalAmount: amount,
                symbol: symbol,
                amount: billAmount,
                qrcode: qrCode,
                remark: remark,
              ).future,
            );
            // sign order
            final signature = await ref
                .read(payCryptoInstanceProvider.notifier)
                .sign(order!.clientSign);
            // pay order
            await ref.read(
              apiPayBakongQrcodeOrderProvider(
                bakongNo: order!.bakongNo,
                password: pinCode,
                clientSign: signature,
              ).future,
            );
            final result = await ref.read(
              getScanToPayOrderProvider(order!.bakongNo).future,
            );
            return result;
          } catch (e) {
            showErrorToast(e);
            return ScanToPayResult.failed(order?.bakongNo ?? account);
          }
        },
      );
    } catch (e) {
      showErrorToast(e);
    } finally {
      hideLoading();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coin = ref.watch(scan2PayCoinProvider(initCoin));
    final billCoin = ref.watch(scan2PayBillCoinProvider(initCoin));
    final amount = ref.watch(scan2PayAmountProvider(payee.amount));
    ButtonState buttonState;
    if (amount.isEmpty || amount == '0') {
      buttonState = ButtonState.disabled;
    } else if (coin.currencyCode == billCoin.currencyCode) {
      buttonState = isAvailable(coin.transferMin, coin.transferMax, amount)
          ? ButtonState.enabled
          : ButtonState.disabled;
    } else {
      buttonState = ButtonState.enabled;
    }
    return Container(
      width: double.infinity,
      height: 44,
      margin: const EdgeInsets.only(bottom: 10),
      child: StateButton(
        label: t.finance.payNow,
        state: buttonState,
        onPressed: () => onSubmitted(ref),
      ),
    );
  }
}
