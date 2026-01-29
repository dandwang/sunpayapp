import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../extensions/text_style.dart';
import '../i18n/strings.g.dart';
import '../models/transfer.dart';
import '../providers/inputs.dart';
import '../providers/transfer.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import '../utils/sheets.dart';
import '../widgets/sheets.dart';
import '../widgets/views.dart';
import '../common/text_input_formatters.dart';
import '../providers/apis.dart';

mixin TransferMixin {
  /// Providers
  TransferAccountProvider accountProvider(String? value) =>
      transferAccountProvider(value);
  StringValueProvider get accountIdProvider =>
      stringValueProvider(StringValueClan.transferUser);
  StringValueProvider get accountErrorProvider =>
      stringValueProvider(StringValueClan.transferAccountError);
  BoolValueProvider get accountLoadingProvider =>
      boolValueProvider(BoolValueClan.transferUserLoading);
  TransferAmountProvider amountProvider(String? value) =>
      transferAmountProvider(value);
  StringValueProvider get amountErrorProvider =>
      stringValueProvider(StringValueClan.transferAmountError);
  TransferSelectedCoinProvider selectedCoinProvider(String bizType, [String? coin]) =>
      transferSelectedCoinProvider(bizType: bizType, coin: coin);
  StringValueProvider get feeProvider =>
      stringValueProvider(StringValueClan.transferFees);
  TextInputProvider get remarkProvider =>
      textInputProvider(TextInputClan.remark);
  TextInputProvider get remarkWarningProvider =>
      textInputProvider(TextInputClan.remarkWarning);
  TextInputProvider get favoriteRemarkProvider =>
      textInputProvider(TextInputClan.remark);
  BoolValueProvider get isFavoriteProvider =>
      boolValueProvider(BoolValueClan.addFavorite);
  BoolValueProvider get loadingProvider =>
      boolValueProvider(BoolValueClan.transferLoading);

  /// Widgets
  Widget buildHeader({required String assetName, required String title}) =>
      _Header(assetName: assetName, title: title);

  Widget buildAccount({
    required String title,
    bool? showAccountName,
    String? account,
    TransferMode mode = TransferMode.lantonPay,
  }) => _AccountInput(
    title: title,
    showAccountName: showAccountName,
    initValue: account,
    mode: mode,
  );

  Widget buildAmount({
    String? amount,
    String? coin,
    TransferMode mode = TransferMode.lantonPay,
  }) => _AmountInput(initAmount: amount, initCoin: coin, mode: mode);

  Widget buildRemark({bool isRequired = false}) =>
      _RemarkInput(isRequired: isRequired);

  Widget buildFavorite() => _AddToFavorite();

  Widget buildSummary({
    TransferMode mode = TransferMode.lantonPay,
    String? initAmount,
    String? initCoin,
    String? initAccount,
  }) => _Summary(
    mode: mode,
    initAmount: initAmount,
    initCoin: initCoin,
    initAccount: initAccount,
  );
}

/// Header
class _Header extends StatelessWidget {
  const _Header({required this.assetName, required this.title});
  final String assetName;
  final String title;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: Image.asset('assets/$assetName'),
          title: Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ),
        const Divider(
          indent: 15,
          endIndent: 15,
          color: AppColors.greyEE,
          thickness: 0.5,
        ),
      ],
    );
  }
}

/// Account
class _AccountInput extends ConsumerStatefulWidget {
  const _AccountInput({
    required this.title,
    this.showAccountName,
    this.initValue,
    this.mode = TransferMode.lantonPay,
  });
  final String title;
  final bool? showAccountName;
  final String? initValue;
  final TransferMode mode;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _AccountInputState();
}

class _AccountInputState extends ConsumerState<_AccountInput>
    with TransferMixin {
  FocusNode? focusNode;
  late final controller = TextEditingController(text: widget.initValue);
  Timer? timer;

  /// 柬埔寨手机号正则, 不包含855
  late final kmMobileReg = RegExp(r'^(1[^9]|3[18]|6[^2-5]|7[016-8]|8[^2]|9[^4])\d{6,7}$');

  @override
  initState() {
    super.initState();
    switch (widget.mode) {
      case TransferMode.bakongBank:
        focusNode = FocusNode();
        focusNode!.addListener(() {
          if (!focusNode!.hasFocus) {
            final accountId = controller.text.trim();
            if (accountId.isNotEmpty) {
              onAccountFetch(accountId);
            }
          }
        });
        break;
      case TransferMode.lantonPay:
        if (widget.initValue != null) {
          onAccountFetch(widget.initValue!);
        }
        break;
      default:
    }
  }

  Future<TransferUser?> fetchUser(String accountId) async {
    switch (widget.mode) {
      case TransferMode.lantonPay:
        return ref.read(checkTransferExistProvider(accountId).future);
      case TransferMode.bakongBank:
        if (ref.read(transferSelectedBankProvider)
            case final TransferBank bank) {
          return ref.read(
            checkBakongBankTransferExistProvider(bank.id, accountId).future,
          );
        }
      default:
        return ref.read(
          checkBakongWalletTransferExistProvider(
            mobileArea: '855',
            mobile: accountId,
          ).future,
        );
    }
    return null;
  }

  void onAccountFetch(String accountId) {
    if (timer != null) {
      timer?.cancel();
    }
    timer = Timer(const Duration(milliseconds: 500), () async {
      if (accountId.isEmpty) {
        return;
      }
      try {
        if (widget.mode == TransferMode.bakongBank &&
            ref.read(transferSelectedBankProvider) == null) {
          return;
        }
        ref.read(accountLoadingProvider.notifier).set(true);
        final user = await fetchUser(accountId);
        ref.read(accountLoadingProvider.notifier).set(false);
        ref.read(accountProvider(widget.initValue).notifier).setUser(user!);
      } catch (e) {
        if (mounted) {
          if (widget.mode == TransferMode.bakongWallet) {
            ref.read(accountErrorProvider.notifier).set('$e');
          } else {
            ref.read(accountErrorProvider.notifier).set(t.transfer.notExist);
          }
          ref.read(accountLoadingProvider.notifier).set(false);
          ref.invalidate(accountProvider(widget.initValue));
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // ref.listen(accountProvider(widget.initValue), (_, _) {});
    final user = ref.watch(accountProvider(widget.initValue));
    if (widget.mode == TransferMode.bakongBank) {
      ref.listen(transferSelectedBankProvider, (_, _) {
        onAccountFetch(controller.text);
      });
    }
    final leading = switch (widget.mode) {
      TransferMode.bakongWallet => const Text('  855'),
      _ => null,
    };
    final error = ref.watch(accountErrorProvider);
    final loading = ref.watch(accountLoadingProvider);
    final regExp = switch (widget.mode) {
      TransferMode.lantonPay => RegExp(r'[a-zA-Z0-9]'),
      _ => RegExp(r'[0-9]'),
    };
    final maxLength = switch (widget.mode) {
      TransferMode.lantonPay => null,
      _ => 24,
    };
    return Stack(
      children: [
        TextInputView(
          focusNode: focusNode,
          controller: controller,
          title: widget.title,
          placeholder: t.transfer.pAccount,
          readOnly: widget.initValue != null && widget.initValue!.isNotEmpty,
          errorText: error.isEmpty ? null : error,
          maxLength: maxLength,
          leading: leading,
          trailing: loading
              ? const Padding(
                  padding: EdgeInsets.only(right: 15),
                  child: CupertinoActivityIndicator(radius: 8),
                )
              : null,
          onChanged: (text) {
            ref.read(accountErrorProvider.notifier).set('');
            ref.invalidate(accountProvider(widget.initValue));
            if (widget.mode == TransferMode.lantonPay && text.length >= 9) {
              onAccountFetch(text);
            }
            debugPrint('-------> ${kmMobileReg.hasMatch(text)}');
            if (widget.mode == TransferMode.bakongWallet && kmMobileReg.hasMatch(text)) {
              onAccountFetch(text);
            }
          },
          inputFormatters: [FilteringTextInputFormatter.allow(regExp)],
        ),
        if (widget.showAccountName ?? false)
          Positioned(
            top: 0,
            right: 16,
            child: Text(
              user?.name ?? '',
              style: const TextStyle(color: AppColors.grey77),
            ),
          ),
      ],
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    focusNode?.dispose();
    controller.dispose();
    super.dispose();
  }
}

/// Amount with Coin
class _AmountInput extends ConsumerStatefulWidget {
  const _AmountInput({this.initAmount, this.initCoin, required this.mode});
  final String? initAmount;
  final String? initCoin;
  final TransferMode mode;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _AmountInputState();
}

class _AmountInputState extends ConsumerState<_AmountInput> with TransferMixin {
  Timer? timer;
  late final inputController = TextEditingController(text: widget.initAmount);
  late var coinProvider = selectedCoinProvider(widget.mode.bizType, widget.initCoin);

  @override
  initState() {
    super.initState();
    if (widget.mode == TransferMode.bakongBank) {
      ref.listenManual(accountProvider(null), (_, user) {
        if (user == null) {
          ref.read(amountErrorProvider.notifier).set('');
          ref.invalidate(coinProvider);
        } else {
          final config = ref
              .read(getTransferConfigProvider(bizType: widget.mode.bizType))
              .value;
          if (config != null) {
            if (config.isEmpty) {
              ref.read(accountErrorProvider.notifier).set(t.transfer.unsupport);
              return;
            }
            final coins1 = config.map((e) => e.currencyCode).toSet();
            final coins2 = user.currencies?.toSet();
            if (coins2 == null || coins1.intersection(coins2).isEmpty) {
              ref.read(accountErrorProvider.notifier).set(t.transfer.unsupport);
            } else {
              final coinText = coins1.intersection(coins2).first;
              final coin = config.firstWhere((e) => e.currencyCode == coinText);
              ref.read(coinProvider.notifier).set(coin);
              ref.read(amountErrorProvider.notifier).set('');
            }
          }
        }
      });
    }
    /// bakong钱包, 如果输入的账号时lanton内部账号, 币种配置需要获取内部的配置,
    /// 否则获取bakong 钱包的币种配置
    if (widget.mode == TransferMode.bakongWallet) {
      ref.listenManual(accountProvider(null), (_, user) {
        if (user == null) {
          coinProvider = selectedCoinProvider(widget.mode.bizType, widget.initCoin);
          ref.invalidate(transferSelectedCoinProvider);
        } else {
          if (user.mode == TransferMode.lantonPay) {
            coinProvider = selectedCoinProvider(TransferMode.lantonPay.bizType, widget.initCoin);
            ref.invalidate(transferSelectedCoinProvider);
          }
        }
      });
    }
  }

  void onCoinPick(WidgetRef ref) async {
    final coins = ref.read(getTransferConfigProvider(bizType: widget.mode.bizType)).value!;
    final coin = ref.read(coinProvider);
    final selectedCoin = await showAppSheet<String?>(
      ref.context,
      builder: (_) {
        return ListTileSheet(
          title: t.transfer.pickCoin,
          items: coins.map((e) => e.currencyCode).toList(),
          selectedItem: coin.value?.currencyCode,
        );
      },
    );
    if (selectedCoin != null) {
      if (selectedCoin == coin.value?.currencyCode) {
        return;
      }
      final transferCoin = coins.firstWhere(
        (e) => e.currencyCode == selectedCoin,
      );
      ref.read(coinProvider.notifier).set(transferCoin);      
      inputController.text = '';
      ref.read(amountErrorProvider.notifier).set('');
      ref.invalidate(amountProvider(widget.initAmount));
    }
  }

  void onAmountAvailable(WidgetRef ref) {
    if (timer != null) {
      timer?.cancel();
    }
    timer = Timer(const Duration(milliseconds: 500), () {
      final amount = ref.read(amountProvider(widget.initAmount));
      if (amount == null || amount.isEmpty) {
        return;
      }
      final decimalAmount = Decimal.tryParse(amount);
      if (decimalAmount == null) {
        return;
      }
      final coin = ref.read(coinProvider).value;
      if (coin == null) {
        return;
      }
      if (coin.transferMin != null &&
          decimalAmount < Decimal.parse(coin.transferMin!)) {
        final error =
            '${t.transfer.minAmount} ${coin.transferMin} ${coin.currencyCode}';
        ref.read(amountErrorProvider.notifier).set(error);
        return;
      }
      if (coin.transferMax != null &&
          decimalAmount > Decimal.parse(coin.transferMax!)) {
        final error =
            '${t.transfer.maxAmount} ${coin.transferMax} ${coin.currencyCode}';
        ref.read(amountErrorProvider.notifier).set(error);
        return;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      amountProvider(widget.initAmount),
      (_, _) => onAmountAvailable(ref),
    );
    final error = ref.watch(amountErrorProvider);
    final coin = ref.watch(coinProvider);
    final placeholder = switch (coin) {
      AsyncData(:final value) when value != null =>
        value.transferMin == null
            ? t.transfer.pAmount
            : '${value.transferMin} ~ ${value.transferMax}',
      _ => t.transfer.pAmount,
    };

    final trailingWidget = switch (coin) {
      AsyncValue(isLoading: true) => const Padding(
        padding: EdgeInsets.only(right: 10),
        child: CupertinoActivityIndicator(radius: 8),
      ),
      AsyncData(:final value) when value != null => _CoinPickButton(
        coin: value,
        onPressed: (widget.initCoin != null && widget.initAmount != null)
            ? null
            : () => onCoinPick(ref),
      ),
      _ => IconButton(
        onPressed: () {
          ref.read(coinProvider.notifier).reload();
        },
        icon: const Icon(Icons.refresh, color: AppColors.grey8F),
      ),
    };

    TextInputFormatter? inputFormatter;
    switch (widget.mode) {
      case TransferMode.bakongBank:
        final coin_ = coin.value;
        if (coin_ != null) {
          if (coin_.currencyCode == 'USD') {
            inputFormatter = digitsLimitedDecimalTextInputFormatter(13, 2);
          }
        }
        break;
      default:
        final allCurrencies = ref.watch(apiGetCurrenciesProvider);
        switch (allCurrencies) {
          case AsyncData(:final value):
            final coin_ = coin.value;
            if (coin_ != null) {
              final m = value
                  .firstWhere((e) => e.currency == coin_.currencyCode)
                  .displayDecimals;
              inputFormatter = digitsLimitedDecimalTextInputFormatter(13, m);
            }
            break;
          default:
        }
    }
    inputFormatter ??= digitsLimitedDecimalTextInputFormatter(13, 0);

    return TextInputView(
      controller: inputController,
      title: t.transfer.amount,
      placeholder: placeholder,
      readOnly: widget.initAmount != null && widget.initAmount!.isNotEmpty,
      errorText: error.isEmpty ? null : error,
      trailing: trailingWidget,
      onChanged: (text) {
        ref.read(amountErrorProvider.notifier).set('');
        ref.read(amountProvider(widget.initAmount).notifier).set(text);
      },
      inputFormatters: [inputFormatter],
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }
}

/// Remark
class _RemarkInput extends ConsumerWidget with TransferMixin {
  _RemarkInput({required this.isRequired});
  final bool isRequired;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(remarkProvider, (_, text) {
      if (isRequired) {
        if (text.isEmpty) {
          ref.invalidate(remarkWarningProvider);
        } else if (text.length < 2 || text.length > 255) {
          ref
              .read(remarkWarningProvider.notifier)
              .set(t.transfer.pRequiredRemark);
        } else {
          ref.invalidate(remarkWarningProvider);
        }
      }
    });
    String? error;
    if (isRequired) {
      error = ref.watch(remarkWarningProvider);
    }
    return TextInputView(
      title: t.transfer.remark,
      placeholder: isRequired ? t.transfer.pRequiredRemark : t.transfer.pRemark,
      maxLength: isRequired ? 255 : 50,
      errorText: (error == null || error.isEmpty) ? null : error,
      onChanged: (text) {
        ref.read(remarkProvider.notifier).set(text);
      },
    );
  }
}

/// Favorite
class _AddToFavorite extends ConsumerWidget with TransferMixin {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final added = ref.watch(isFavoriteProvider);
    if (added) {
      ref.listen(favoriteRemarkProvider, (_, _) {});
    }
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (added)
            Expanded(
              child: TextInputView(
                margin: const EdgeInsets.only(right: 15),
                placeholder: t.transfer.pName,
                ignoreError: true,
                onChanged: (text) {},
              ),
            )
          else
            Text(
              t.transfer.addToFavorite,
              style: const TextStyle().mediumLarge(),
            ),
          CupertinoSwitch(
            value: added,
            onChanged: (_) {
              ref.read(isFavoriteProvider.notifier).set(!added);
            },
          ),
        ],
      ),
    );
  }
}

/// Summary
class _Summary extends ConsumerStatefulWidget {
  const _Summary({
    required this.mode,
    this.initAccount,
    this.initAmount,
    this.initCoin,
  });
  final TransferMode mode;
  final String? initAccount;
  final String? initAmount;
  final String? initCoin;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _SummaryState();
}

class _SummaryState extends ConsumerState<_Summary> with TransferMixin {
  late var coinProvider = selectedCoinProvider(widget.mode.bizType, widget.initCoin);

  @override
  initState() {
    super.initState();
    /// bakong钱包, 如果输入的账号时lanton内部账号, 币种配置需要获取内部的配置,
    /// 否则获取bakong 钱包的币种配置
    if (widget.mode == TransferMode.bakongWallet) {
      ref.listenManual(accountProvider(null), (_, user) {
        if (user == null) {
          coinProvider = selectedCoinProvider(widget.mode.bizType, widget.initCoin);
          ref.invalidate(transferSelectedCoinProvider);
        } else {
          if (user.mode == TransferMode.lantonPay) {
            coinProvider = selectedCoinProvider(TransferMode.lantonPay.bizType, widget.initCoin);
            ref.invalidate(transferSelectedCoinProvider);
          }
        }
      });
    }
  }

  void fetchFees() async {
    final amount = ref.read(amountProvider(widget.initAmount));
    if (amount == null || amount.isEmpty) {
      ref.invalidate(feeProvider);
      return;
    }
    if (Decimal.tryParse(amount) == null) {
      ref.invalidate(feeProvider);
      return;
    }
    final coin = ref.read(coinProvider).value;
    if (coin == null) {
      return;
    }
    final fees = coin.fees(1, amount) ?? '';
    ref.read(feeProvider.notifier).set(fees);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    ref.listen(accountProvider(widget.initAccount), (_, _) {
      fetchFees();
    });
    ref.listen(coinProvider, (_, _) => fetchFees());

    final currency = ref.watch(coinProvider).value?.currencyCode;
    ref.listen(amountProvider(widget.initAmount), (_, _) => fetchFees());
    final fees = ref.watch(feeProvider);
    final amount = ref.watch(amountProvider(widget.initAmount));

    final amountText = amount != null && currency != null
        ? '$amount $currency'
        : '--';
    final feesText = fees.isNotEmpty && currency != null
        ? '$fees $currency'
        : '--';
    var billAmountText = '--';
    if (amount != null &&
        amount.isNotEmpty &&
        fees.isNotEmpty &&
        currency != null) {
      final billAmount = Decimal.parse(amount) + Decimal.parse(fees);
      billAmountText = '$billAmount $currency';
    }

    Widget child = Column(
      spacing: 10,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t.common.summary, style: textTheme.bodyLarge),
        _SummaryTile(
          isPrimary: false,
          title: '${t.transfer.amount}: ',
          subtitle: amountText,
        ),
        _SummaryTile(
          isPrimary: false,
          title: '${t.transfer.receivedAmount}: ',
          subtitle: amountText,
        ),
        _SummaryTile(
          isPrimary: false,
          title: '${t.transfer.fees}: ',
          subtitle: feesText,
        ),
        _SummaryTile(
          isPrimary: true,
          title: '${t.transfer.debitAmount}:',
          subtitle: billAmountText,
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: child,
    );
  }
}

class _CoinPickButton extends StatelessWidget {
  const _CoinPickButton({required this.coin, required this.onPressed});
  final TransferCoin coin;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final assetName = switch (coin.currencyCode) {
      'USD' => 'assets/coin_usd.png',
      'KHR' => 'assets/coin_khr.png',
      _ => null,
    };
    return CupertinoButton(
      padding: const EdgeInsets.only(right: 5),
      onPressed: onPressed,
      child: Row(
        children: [
          if (assetName != null) Image.asset(assetName, height: 25),
          const SizedBox(width: 5),
          Text(
            coin.currencyCode,
            style: const TextStyle(color: AppColors.grey8F, fontSize: 14),
          ),
          if (onPressed != null)
            const Icon(Icons.arrow_drop_down, color: AppColors.greyBB),
        ],
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.isPrimary,
    required this.title,
    required this.subtitle,
  });
  final bool isPrimary;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    var textStyle = isPrimary
        ? Theme.of(context).textTheme.bodyMedium
        : Theme.of(context).textTheme.bodySmall;
    textStyle = textStyle?.copyWith(
      color: isPrimary ? AppColors.primary : AppColors.grey8F,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: textStyle),
        Text(subtitle, style: textStyle),
      ],
    );
  }
}
