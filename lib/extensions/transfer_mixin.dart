import 'dart:async';

import 'package:collection/collection.dart';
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
  SelectedLantonPayCoinProvider lantonPayCoinProvider(String? value) =>
      selectedLantonPayCoinProvider(coin: value);
  SelectedBakongCoinProvider bakongCoinProvider(String? value) =>
      selectedBakongCoinProvider(value);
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
            checkBakongTransferExistProvider(bank.id, accountId).future,
          );
        }
      default:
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
          ref.read(accountErrorProvider.notifier).set(t.transfer.notExist);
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
    final error = ref.watch(accountErrorProvider);
    final loading = ref.watch(accountLoadingProvider);
    debugPrint('-----> loading: $loading');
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

  @override
  initState() {
    super.initState();
    if (widget.mode == TransferMode.bakongBank) {
      ref.listenManual(accountProvider(null), (_, user) {
        if (user == null) {
          ref.read(amountErrorProvider.notifier).set('');
          ref.invalidate(bakongCoinProvider(null));
        } else {
          final config = ref
              .read(getBakongTransferConfigProvider('TRANSFER_BANK'))
              .value;
          if (config != null) {
            if (config.isEmpty) {
              ref.read(accountErrorProvider.notifier).set(t.transfer.unsupport);
              return;
            }
            final coin = config.firstWhereOrNull(
              (e) => e.currencyCode == user.currency,
            );
            if (coin != null) {
              ref.read(bakongCoinProvider(null).notifier).set(coin);
              ref.read(amountErrorProvider.notifier).set('');
            } else {
              ref.read(accountErrorProvider.notifier).set(t.transfer.unsupport);
            }
          }
        }
      });
    }
  }

  void onCoinPick(WidgetRef ref) async {
    final transferCoins = switch (widget.mode) {
      TransferMode.lantonPay => ref.read(getTransferConfigProvider()).value!,
      _ => ref.read(getBakongTransferConfigProvider('TRANSFER_BANK')).value!,
    };
    final coin = switch (widget.mode) {
      TransferMode.lantonPay => ref.read(
        lantonPayCoinProvider(widget.initCoin),
      ),
      _ => ref.read(bakongCoinProvider(widget.initCoin)),
    };
    final selectedCoin = await showAppSheet<String?>(
      ref.context,
      builder: (_) {
        return ListTileSheet(
          title: t.transfer.pickCoin,
          items: transferCoins.map((e) => e.currencyCode).toList(),
          selectedItem: coin.value?.currencyCode,
        );
      },
    );
    if (selectedCoin != null) {
      if (selectedCoin == coin.value?.currencyCode) {
        return;
      }
      final transferCoin = transferCoins.firstWhere(
        (e) => e.currencyCode == selectedCoin,
      );
      switch (widget.mode) {
        case TransferMode.lantonPay:
          ref
              .read(lantonPayCoinProvider(widget.initCoin).notifier)
              .set(transferCoin);
          break;
        default:
          ref
              .read(bakongCoinProvider(widget.initCoin).notifier)
              .set(transferCoin);
      }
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
      TransferCoin? coin;
      switch (widget.mode) {
        case TransferMode.lantonPay:
          coin = ref.read(lantonPayCoinProvider(widget.initCoin)).value;
          break;
        case TransferMode.bakongBank:
          coin = ref.read(bakongCoinProvider(widget.initCoin)).value;
          break;
        default:
      }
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
    AsyncValue<TransferCoin?>? coin;
    switch (widget.mode) {
      case TransferMode.lantonPay:
        coin = ref.watch(lantonPayCoinProvider(widget.initCoin));
        break;
      case TransferMode.bakongBank:
        coin = ref.watch(bakongCoinProvider(widget.initCoin));
        break;
      default:
    }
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
      AsyncData(:final value) => switch (widget.mode) {
        TransferMode.lantonPay when value != null => _CoinPickButton(
          coin: value,
          onPressed: () => onCoinPick(ref),
        ),
        _ => switch (value) {
          != null => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              value.currencyCode,
              style: const TextStyle(color: AppColors.grey8F, fontSize: 14),
            ),
          ),
          _ => const SizedBox(),
        },
      },
      _ => IconButton(
        onPressed: () {
          if (widget.mode == TransferMode.lantonPay) {
            ref.invalidate(lantonPayCoinProvider(widget.initCoin));
          } else {
            ref.invalidate(bakongCoinProvider(widget.initCoin));
          }
        },
        icon: const Icon(Icons.refresh, color: AppColors.grey8F),
      ),
    };

    TextInputFormatter? inputFormatter;
    final allCurrencies = ref.watch(apiGetCurrenciesProvider);
    switch (allCurrencies) {
      case AsyncData(:final value):
        final coin_ = coin?.value;
        if (coin_ != null) {
          final m = value
              .firstWhere((e) => e.currency == coin_.currencyCode)
              .displayDecimals;
          inputFormatter = digitsLimitedDecimalTextInputFormatter(13, m);
        }
        break;
      default:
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
    TransferCoin? coin;
    switch (widget.mode) {
      case TransferMode.lantonPay:
        coin = ref.read(lantonPayCoinProvider(widget.initCoin)).value;
        break;
      case TransferMode.bakongBank:
        coin = ref.read(bakongCoinProvider(widget.initCoin)).value;
        break;
      default:
        break;
    }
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
    if (widget.mode == TransferMode.lantonPay) {
      ref.listen(lantonPayCoinProvider(widget.initCoin), (_, _) => fetchFees());
    } else {
      ref.listen(bakongCoinProvider(widget.initCoin), (_, _) => fetchFees());
    }

    String? currency;
    if (widget.mode == TransferMode.lantonPay) {
      currency = ref
          .watch(lantonPayCoinProvider(widget.initCoin))
          .value
          ?.currencyCode;
    } else {
      currency = ref
          .watch(bakongCoinProvider(widget.initCoin))
          .value
          ?.currencyCode;
    }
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
  final VoidCallback onPressed;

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
