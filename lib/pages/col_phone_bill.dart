import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../extensions/text_style.dart';
import '../i18n/strings.g.dart';
import '../models/cost_of_living.dart';
import '../pages/payment_process.dart';
import '../pages/pin_code_verify.dart';
import '../providers/apis.dart';
import '../providers/inputs.dart';
import '../providers/me.dart';
import '../providers/pay_crypto.dart';
import '../providers/cost_of_living.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import '../utils/overlays.dart';
import '../utils/pay_crypto.dart';
import '../utils/sheets.dart';
import '../widgets/buttons.dart';
import '../widgets/sheets.dart';
import '../widgets/views.dart';
import '../models/payment.dart';

/// 话费
class PhoneBillPage extends ConsumerWidget {
  const PhoneBillPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(getPhoneBillConfigProvider);
    final child = switch (config) {
      AsyncValue(isLoading: true) => const Center(
        child: CupertinoActivityIndicator(),
      ),
      AsyncData(:final value) => SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          children: [
            _Header(),
            _PhoneNumberInput(value),
            _CoinSelector(),
            const SizedBox(height: 20),
            _AmountSelector(data: value),
            const SizedBox(height: 20),
            // _AddToFavorite(),
            const Divider(
              indent: 15,
              endIndent: 15,
              color: AppColors.greyEE,
              thickness: 0.5,
            ),
            _Summary(),
            const SizedBox(height: 30),
            _SubmitButton(),
          ],
        ),
      ),
      AsyncValue(:final error) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('$error', style: const TextStyle().small().grey8F()),
            FilledButton.icon(
              onPressed: () {
                ref.invalidate(getPhoneBillConfigProvider);
              },
              label: Text(t.common.reload),
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
      ),
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(t.costOfLiving.phone.selfSample),
        backgroundColor: Colors.white,
      ),
      backgroundColor: Colors.white,
      body: child,
    );
  }
}

/// Header
class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: Image.asset('assets/mobile.png'),
          title: Text(
            t.costOfLiving.fillLabel,
            style: const TextStyle().large().w500(),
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

class _PhoneNumberInput extends ConsumerStatefulWidget {
  const _PhoneNumberInput(this.data);
  final PhoneBillConfig data;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _PhoneNumberInputState();
}

class _PhoneNumberInputState extends ConsumerState<_PhoneNumberInput>
    with _Providers {
  final controller = TextEditingController();
  @override
  void initState() {
    super.initState();
    Future(() {
      final me = ref.read(meProvider).valueOrNull;
      controller.text = me?.phoneNumber ?? '';
      ref.read(telNoProvider.notifier).set(controller.text);
      isValidate(controller.text);
    });
  }

  isValidate(String telNo) {
    if (telNo.isEmpty) {
      ref.read(errorProvider.notifier).set('');
      return;
    }
    if (!telNo.startsWith('0') && telNo.length < 2) {
      return;
    }
    if (telNo.startsWith('0') && telNo.length < 3) {
      return;
    }
    final prefix =
        telNo.startsWith('0')
            ? telNo.substring(0, 3)
            : '0${telNo.substring(0, 2)}';
    final products = widget.data.findProducts(prefix);
    if (products != null && products.isNotEmpty) {
      ref.read(errorProvider.notifier).set('');
    } else {
      ref.read(errorProvider.notifier).set(t.error.phoneNumber.invalid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final error = ref.watch(errorProvider);
    return TextInputView(
      controller: controller,
      title: t.costOfLiving.telNo,
      placeholder: t.costOfLiving.pTelNo,
      errorText: error.isEmpty ? null : error,
      maxLength: 10,
      leading: const Text(
        '  +855  ',
        style: TextStyle(fontSize: 15, color: AppColors.grey8F),
      ),
      onChanged: (text) {
        ref.read(telNoProvider.notifier).set(text);
        isValidate(text);
      },
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9]'))],
    );
  }
}

class _CoinSelector extends ConsumerWidget {
  onCoinPick(WidgetRef ref) async {
    final selectedCoin = ref.watch(colSelectedCoinProvider);
    final config = ref.read(getPhoneBillConfigProvider).valueOrNull!;
    final coin = await showAppSheet<String>(
      ref.context,
      builder:
          (_) => ListTileSheet(
            title: t.transfer.pickCoin,
            items: config.availableCoins,
            selectedItem: selectedCoin,
          ),
    );
    if (coin != null) {
      ref.read(colSelectedCoinProvider.notifier).set(coin);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coin = ref.watch(colSelectedCoinProvider);
    return SelectorView(
      title: t.costOfLiving.coin,
      placeholder: t.costOfLiving.pCoin,
      value: coin,
      onTap: () => onCoinPick(ref),
    );
  }
}

class _AmountSelector extends ConsumerWidget with _Providers {
  const _AmountSelector({required this.data});
  final PhoneBillConfig data;

  onProductPick(WidgetRef ref) async {
    final telNo = ref.watch(telNoProvider);
    final selectedProduct = ref.read(selectedPhoneBillProductProvider);
    if (!telNo.startsWith('0') && telNo.length < 2) {
      return;
    }
    if (telNo.startsWith('0') && telNo.length < 3) {
      return;
    }
    final prefix =
        telNo.startsWith('0')
            ? telNo.substring(0, 3)
            : '0${telNo.substring(0, 2)}';
    final products = data.findProducts(prefix);
    if (products == null || products.isEmpty) {
      showToast(t.costOfLiving.toast.unsupport);
      return;
    }
    final product = await showAppSheet<PhoneBillProduct>(
      ref.context,
      builder: (_) {
        return _ProductSheet(products: products, selected: selectedProduct);
      },
    );
    if (product != null) {
      ref.read(selectedPhoneBillProductProvider.notifier).set(product);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(telNoProvider, (_, code) {
      final telNo = ref.watch(telNoProvider);
      final selectedProduct = ref.read(selectedPhoneBillProductProvider);
      if (selectedProduct == null) {
        return;
      }
      if (!telNo.startsWith('0') && telNo.length < 2) {
        ref.invalidate(selectedPhoneBillProductProvider);
        return;
      }
      if (telNo.startsWith('0') && telNo.length < 3) {
        ref.invalidate(selectedPhoneBillProductProvider);
        return;
      }
      final prefix =
          telNo.startsWith('0')
              ? telNo.substring(0, 3)
              : '0${telNo.substring(0, 2)}';
      final products = data.findProducts(prefix);
      if (products != null && products.isNotEmpty) {
        final index = products.indexWhere((e) => e.id == selectedProduct.id);
        if (index < 0) {
          ref.invalidate(selectedPhoneBillProductProvider);
        }
      }
    });
    final product = ref.watch(selectedPhoneBillProductProvider);
    return SelectorView(
      title: t.costOfLiving.amount,
      placeholder: t.costOfLiving.pAmount,
      value: product != null ? '${product.amount} ${product.coin}' : null,
      onTap: () => onProductPick(ref),
    );
  }
}

/// Favorite
// class _AddToFavorite extends ConsumerWidget with _Providers {
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final textStyle = Theme.of(context).textTheme.bodyMedium;
//     final added = ref.watch(isFavoriteProvider);
//     if (added) {
//       ref.listen(favoriteRemarkProvider, (_, __) {});
//     }
//     return Container(
//       height: 44,
//       padding: const EdgeInsets.symmetric(horizontal: 15),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           if (added)
//             Expanded(
//               child: TextInputView(
//                 margin: const EdgeInsets.only(right: 15),
//                 placeholder: t.recharge.pName,
//                 ignoreError: true,
//                 onChanged: (text) {},
//               ),
//             )
//           else
//             Text(t.recharge.addToFavorite, style: textStyle,),
//           CupertinoSwitch(
//             value: added,
//             onChanged: (_) {
//               ref.read(isFavoriteProvider.notifier).set(!added);
//             }
//           ),
//         ],
//       ),
//     );
//   }
// }

/// Summary
class _Summary extends ConsumerWidget with _Providers {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final currencies = ref.watch(apiGetCurrenciesProvider).valueOrNull;
    final coin = ref.watch(colSelectedCoinProvider);
    final product = ref.watch(selectedPhoneBillProductProvider);
    String billAmount = '--';
    String rate = '--';
    if (coin != null && product != null && currencies != null) {
      final index = currencies.indexWhere((e) => e.currency == coin);
      if (index >= 0) {
        rate = '1 USD = ${currencies[index].liveRate} $coin';
        final amount1 = Decimal.parse(product.amount);
        final amount2 = Decimal.parse(currencies[index].liveRate);
        billAmount = '${(amount1 * amount2).toString()} $coin';
      }
    }
    Widget child = Column(
      spacing: 10,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t.common.summary, style: textTheme.bodyLarge),
        _SummaryTile(
          isPrimary: false,
          title: '${t.costOfLiving.amount}: ',
          subtitle:
              product != null ? '${product.amount} ${product.coin}' : '--',
        ),
        if (coin != null && coin != product?.coin)
          Column(
            spacing: 10,
            children: [
              _SummaryTile(
                isPrimary: false,
                title: '${t.costOfLiving.payAmount}: ',
                subtitle: billAmount,
              ),
              _SummaryTile(
                isPrimary: false,
                title: '${t.costOfLiving.rate}: ',
                subtitle: rate,
              ),
            ],
          ),
        _SummaryTile(
          isPrimary: true,
          title: '${t.costOfLiving.debitAmount}:',
          subtitle: billAmount,
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: child,
    );
  }
}

class _SubmitButton extends ConsumerWidget with _Providers {
  onSubmit(WidgetRef ref) async {
    final telNo = ref.read(telNoProvider);
    final coin = ref.read(colSelectedCoinProvider);
    final product = ref.read(selectedPhoneBillProductProvider);
    try {
      final data = {
        'mobileArea': '855',
        'mobileNo': telNo,
        'payCurrency': coin,
        'productId': product!.id,
      };
      ref.read(loadingProvider.notifier).set(true);
      var order = await ref.read(createPhoneBillOrderProvider(data).future);
      ref.read(loadingProvider.notifier).set(false);
      final pinCode = await showPinCodeVerify(ref);
      if (pinCode != null) {
        showPaymentProcess(
          context: ref.context,
          accountId: telNo,
          asyncPayment: () async {
            String orderId = order['orderNo'];
            try {
              final cryptoObj = PayCrypto();
              await ref.read(guardSafeProvider(cryptoObj).future);
              order['clientSign'] = cryptoObj.sign(order['clientSign']);
              order['payPassword'] = pinCode;
              await ref.read(payPhoneBillOrderProvider(order).future);
              final result = await ref.read(
                getPhoneBillOrderProvider(order['orderNo']).future,
              );
              return result;
            } catch (e) {
              if (ref.context.mounted) {
                showErrorToast(e);
              }
              return ColBillResult.failed(orderId, PaymentType.phoneBill);
            }
          },
        );
      }
    } catch (e) {
      if (ref.context.mounted) {
        showErrorToast(e);
        ref.read(loadingProvider.notifier).set(false);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final telNo = ref.watch(telNoProvider);
    final coin = ref.watch(colSelectedCoinProvider);
    final product = ref.watch(selectedPhoneBillProductProvider);
    final loading = ref.watch(loadingProvider);
    var state =
        coin == null || product == null
            ? ButtonState.disabled
            : ButtonState.enabled;
    if (telNo.length < 6) {
      state = ButtonState.disabled;
    }
    return StateButton(
      label: t.costOfLiving.self,
      state: loading ? ButtonState.loading : state,
      onPressed: () => onSubmit(ref),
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
    var textStyle =
        isPrimary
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

mixin _Providers {
  TextInputProvider get telNoProvider =>
      textInputProvider(TextInputClan.rechargePhoneNumber);
  StringValueProvider get errorProvider =>
      stringValueProvider(StringValueClan.rechargeError);
  TextInputProvider get favoriteRemarkProvider => textInputProvider(TextInputClan.remark);
  BoolValueProvider get isFavoriteProvider =>
      boolValueProvider(BoolValueClan.addFavorite);
  BoolValueProvider get loadingProvider =>
      boolValueProvider(BoolValueClan.rechargeLoading);
}

class _ProductSheet extends ConsumerWidget {
  const _ProductSheet({required this.products, this.selected});
  final List<PhoneBillProduct> products;
  final PhoneBillProduct? selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = MediaQuery.of(context).size.width;
    const columns = 5;
    final itemWidth = (size - 30 - (columns - 1) * 10) / columns;

    Widget child = Column(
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
          title: Text(t.costOfLiving.pAmount, style: const TextStyle().large()),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: List.generate(products.length, (index) {
              return _ProductTile(
                products[index],
                selected: selected,
                width: itemWidth,
                onTap: () {
                  Navigator.of(
                    context,
                    rootNavigator: true,
                  ).pop(products[index]);
                },
              );
            }),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: AppColors.greyF6,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: child,
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile(
    this.product, {
    this.selected,
    required this.width,
    required this.onTap,
  });
  final PhoneBillProduct product;
  final PhoneBillProduct? selected;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isSelected = selected?.id == product.id;
    Widget child = SizedBox(
      width: width,
      child: AspectRatio(
        aspectRatio: 1.2,
        child: Container(
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Center(
            child: Text(
              '\$ ${product.amount}',
              style: const TextStyle().medium().colored(
                isSelected ? Colors.white : Colors.black,
              ),
            ),
          ),
        ),
      ),
    );
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onTap,
      child: child,
    );
  }
}
