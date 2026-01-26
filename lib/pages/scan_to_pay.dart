import 'package:auto_size_text/auto_size_text.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../extensions/string.dart';
import '../i18n/strings.g.dart';
import '../models/coin.dart';
import '../models/order.dart';
import '../models/payee.dart';
import '../models/transfer.dart';
import '../models/user.dart';
import '../providers/apis.dart';
import '../providers/me.dart';
import '../providers/transfer.dart';
import '../providers/values.dart';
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
      _ => config.firstWhereOrNull((e) => e.currencyCode == 'KHR') ?? config.first,
    };
    canSwithReceiveCoin = payee.coin == null;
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
      _ => config.firstWhereOrNull((e) => e.currencyCode == 'KHR') ?? config.first,
    };
    canSwithReceiveCoin = payee.coin == null;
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

    return Scaffold(
      appBar: AppBar(title: Image.asset('assets/scan2pay_title.png')),
      body: SafeArea(child: contentView),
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
      coinView = GestureDetector(
        child: coinView,
        onTap: () => onPickCoin(ref),
      );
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

    if (widget.payee.coin case final coin?) {
      _selectedCoinNotifier.value = coin;
    }
    Future(() {
      ref.read(amountProvider.notifier).set(widget.payee.amount ?? '');
    });
    _selectedCoinNotifier.addListener(() {
      ref.invalidate(apiBakongQrcodeAmountLimitProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    final disabled =
        widget.payee.amount == null || widget.payee.amount!.isEmpty;
    final coin = _selectedCoinNotifier.value.symbol;
    final limits = ref.watch(
      apiBakongQrcodeAmountLimitProvider(
        coin: coin,
        payType: 1,
        transferType: 'TRANSFER_WALLET',
      ),
    );
    final limitView = switch (limits) {
      AsyncData(:final value) => SizedBox(
        height: 20,
        child: Center(
          child: Text(
            '${t.exchange.limitAmount}: ${value['minAmount']}~${value['maxAmount']} $coin',
            style: const TextStyle(color: AppColors.primary),
          ),
        ),
      ),
      _ => const SizedBox(height: 20),
    };
    return Scaffold(
      appBar: AppBar(title: Image.asset('assets/scan2pay_title.png')),
      body: GestureDetector(
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 8),
              _payee(),
              const SizedBox(height: 20),
              _amount(),
              limitView,
              _payer(),
              if (disabled) _keyboard(),
              Container(height: 54),
            ],
          ),
        ),
      ),
      floatingActionButton: _SubmitButton(
        coin: _selectedCoinNotifier,
        account: widget.payee.displayAccount ?? User.noAccount,
        qrCode: widget.qrcode,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _payee() {
    return BoxWrapper(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: ListTile(
        leading: UriImage(widget.payee.bankIcon, size: 48),
        title: Text(widget.payee.bakongAccount),
        subtitle: Text(widget.payee.bank),
        trailing: Text(widget.payee.merchantName),
      ),
    );
  }

  Widget _amount() {
    final amount = ref.watch(amountProvider);
    // final provider = apiBakongQrcodeAmountLimitProvider(
    //   coin: _selectedCoinNotifier.value.symbol,
    // );
    // final maxAmount = ref.watch(provider);
    // final limitView = switch (maxAmount) {
    //   AsyncData(:final value) => Text('${t.exchange.limitAmount}: 0~$value ${_selectedCoinNotifier.value.symbol}'),
    //   _ => const SizedBox(),
    // };
    return Column(
      spacing: 20,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.7,
              ),
              child: AutoSizeText(
                amount.isEmpty ? '0' : amount,
                style: makeTextStyle(
                  fontSize: 54,
                  weight: AppFontWeight.semiBold,
                ),
                maxLines: 1,
              ),
            ),
            const SizedBox(width: 4),
            Container(
              height: 24,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.orange,
                borderRadius: BorderRadius.circular(14),
              ),
              child: ValueListenableBuilder(
                valueListenable: _selectedCoinNotifier,
                builder: (context, selectedCoin, _) {
                  return AppText(
                    selectedCoin.symbol,
                    color: Colors.white,
                    size: AppFontSize.small,
                    weight: AppFontWeight.medium,
                  );
                },
              ),
            ),
          ],
        ),
        // limitView,
      ],
    );
  }

  Widget _payer() {
    final me = ref.watch(meProvider).valueOrNull;
    ref.watch(remarkProvider);
    const iconSize = 16.0;
    const prefixSpacing = 16.0;
    return BoxWrapper(
      margin: const EdgeInsets.all(16),
      child: ListView(
        shrinkWrap: true,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                AppText(t.finance.payFrom, color: AppColors.hintText),
                const SizedBox(width: 8),
                Text(me?.displayedAccount ?? User.noAccount),
              ],
            ),
          ),
          const AppDivider(margin: EdgeInsets.symmetric(horizontal: 16)),
          InputText(
            inputProvider: remarkProvider,
            isDense: true,
            prefixIcon: Row(
              children: [
                const SizedBox(width: prefixSpacing),
                Image.asset(
                  'assets/edit.png',
                  width: iconSize,
                  height: iconSize,
                ),
              ],
            ),
            prefixIconConstraints: BoxConstraints.tight(
              const Size(prefixSpacing + iconSize, iconSize),
            ),
            hintText: t.common.remark,
          ),
        ],
      ),
    );
  }

  Widget _keyboard() {
    return Expanded(
      child: ValueListenableBuilder(
        valueListenable: _selectedCoinNotifier,
        builder: (context, selectedCoin, _) {
          return CupertinoNumberKeyboard2(
            showDot: selectedCoin.allowInputDecimalPoint,
            onInput: (value) {
              final inputText = ref.read(amountProvider);
              final target = '$inputText$value';
              if (target.canBeInput(selectedCoin.regExpForInput)) {
                ref.read(amountProvider.notifier).set(target);
              }
            },
            onBackspace: () {
              final inputText = ref.read(amountProvider);
              ref.read(amountProvider.notifier).set(inputText.removeLast);
            },
          );
        },
      ),
    );
  }
}

class _SubmitButton extends ConsumerWidget with _Providers {
  _SubmitButton({
    required this.coin,
    required this.account,
    required this.qrCode,
  });
  final ValueNotifier<Coin> coin;
  final String account;
  final String qrCode;

  bool isAvailable(Map limits, String amount) {
    final decimalAmount = Decimal.parse(amount);
    return Decimal.parse(limits['minAmount']) > decimalAmount ||
        Decimal.parse(limits['maxAmount']) < decimalAmount;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final limits = ref.watch(
      apiBakongQrcodeAmountLimitProvider(
        coin: coin.value.symbol,
        payType: 1,
        transferType: 'TRANSFER_WALLET',
      ),
    );
    var buttonState = switch (limits) {
      AsyncData() => ButtonState.enabled,
      AsyncLoading() => ButtonState.disabled,
      _ => ButtonState.enabled,
    };
    final amount = ref.watch(amountProvider);
    if (amount.isEmpty || amount == '0') {
      buttonState = ButtonState.disabled;
    } else {
      buttonState = switch (limits) {
        AsyncData(:final value) =>
          isAvailable(value, amount)
              ? ButtonState.disabled
              : ButtonState.enabled,
        AsyncLoading() => ButtonState.disabled,
        _ => ButtonState.enabled,
      };
    }
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      child: StateButton(
        label: t.finance.payNow,
        state: buttonState,
        onPressed: () async {
          final symbol = coin.value.symbol;
          final amount = ref.read(amountProvider);
          final remark = ref.read(remarkProvider);
          try {
            EasyLoading.show(maskType: EasyLoadingMaskType.clear);
            final remainAmount = await ref.read(
              apiGetAmountRemainsProvider(
                bizType: 'TRANSFER_WALLET',
                coin: symbol,
              ).future,
            );
            if (Decimal.parse(remainAmount) < Decimal.parse(amount)) {
              throw t.transfer.amountRemain(amount: '$remainAmount $symbol');
            }
            EasyLoading.dismiss();
          } catch (e) {
            EasyLoading.showToast('$e');
            return;
          }
          final pinCode = await showPinCodeVerify(ref);
          if (pinCode == null) return;
          BakongOrder? order;
          await showPaymentProcess(
            context: context,
            accountId: account,
            asyncPayment: () async {
              try {
                order = await ref.read(
                  apiCreateBakongQrcodeOrderProvider(
                    symbol: symbol,
                    amount: amount,
                    qrcode: qrCode,
                    remark: remark,
                  ).future,
                );
                // sign order
                final signature = await ref.read(
                  apiClientSignProvider(clientSign: order!.clientSign).future,
                );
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
        },
      ),
    );
  }
}
