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
import '../providers/pay_crypto.dart';
import '../providers/cost_of_living.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import '../utils/overlays.dart';
import '../utils/sheets.dart';
import '../widgets/buttons.dart';
import '../widgets/sheets.dart';
import '../widgets/views.dart';
import '../models/payment.dart';
import '/widgets/scaffolds.dart';
import '/modules/theme/providers.dart';

final _selectedCoinProvider = colSelectedCoinProvider(mode: .phone);

/// 话费
class PhoneBillPage extends ConsumerWidget {
  const PhoneBillPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final country = ref.watch(phoneBillSelectedCountryProvider);
    final child = switch (country) {
      AsyncValue(isLoading: true) => const Center(
        child: CupertinoActivityIndicator(),
      ),
      AsyncData(:final value) => switch (ref.watch(
        getPhoneBillConfigProvider(value.countryId),
      )) {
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
              const SizedBox(height: 20),
              _BottomHints(),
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
      },
      AsyncValue(:final error) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('$error', style: const TextStyle().small().grey8F()),
            FilledButton.icon(
              onPressed: () {
                ref.invalidate(phoneBillSelectedCountryProvider);
              },
              label: Text(t.common.reload),
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
      ),
    };

    return AppScaffold(
      useInverse: true,
      appBar: ScaffoldAppBar(
        title: Text(t.costOfLiving.phone.selfSample),
      ),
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
    // Future(() {
    //   final me = ref.read(meProvider).value;
    //   controller.text = me?.phoneNumber ?? '';
    //   ref.read(telNoProvider.notifier).set(controller.text);
    //   isValidate(controller.text);
    // });
  }

  void isValidate(String telNo) {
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
    final prefix = telNo.startsWith('0')
        ? telNo.substring(0, 3)
        : '0${telNo.substring(0, 2)}';
    final products = widget.data.findProducts(prefix);
    if (products != null && products.isNotEmpty) {
      ref.read(errorProvider.notifier).set('');
    } else {
      ref.read(errorProvider.notifier).set(t.error.phoneNumber.invalid);
    }
  }

  void onPickingCountry() async {
    final countries = ref.read(supportCountriesProvider).value!;
    final country = ref.read(phoneBillSelectedCountryProvider).value!;
    final countryAreaNumber = await showAppSheet<String>(
      ref.context,
      builder: (_) => ListTileSheet(
        title: t.transfer.pickCoin,
        items: countries.map((e) => e.areaNumber).toList(),
        selectedItem: country.areaNumber,
      ),
    );
    if (countryAreaNumber == null) {
      return;
    }
    if (countryAreaNumber == country.areaNumber) {
      return;
    }
    final selectedCountry = countries.firstWhere((e) => e.areaNumber == countryAreaNumber);
    ref.read(phoneBillSelectedCountryProvider.notifier).set(selectedCountry);
  }

  @override
  Widget build(BuildContext context) {
    final countries = ref.read(supportCountriesProvider).value!;
    final country = ref.watch(phoneBillSelectedCountryProvider).value!;
    final textColor = countries.length == 1 ? AppColors.grey8F : Colors.black;
    Widget leading = Text(
      '  ${country.areaNumber}  ',
      style: TextStyle(fontSize: 15, color: textColor),
    );
    if (countries.length > 1) {
      leading = GestureDetector(
        onTap: onPickingCountry,
        child: Row(
          children: [
            leading,
            Icon(
              Icons.arrow_drop_down,
              size: 18,
              color: textColor,
            ),
            const SizedBox(width: 5,),
          ],
        ),
      );
    }

    final error = ref.watch(errorProvider);
    return TextInputView(
      useInverse: true,
      controller: controller,
      title: t.costOfLiving.telNo,
      placeholder: t.costOfLiving.pTelNo,
      errorText: error.isEmpty ? null : error,
      maxLength: 10,
      leading: leading,
      onChanged: (text) {
        ref.read(telNoProvider.notifier).set(text);
        isValidate(text);
        if (text.isEmpty) {
          ref.invalidate(selectedPhoneBillProductProvider);
        }
      },
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9]'))],
      keyboardType: TextInputType.number,
    );
  }
}

class _CoinSelector extends ConsumerWidget {
  void onCoinPick(WidgetRef ref) async {
    final country = ref.read(phoneBillSelectedCountryProvider).value!;
    final selectedCoin = ref.watch(_selectedCoinProvider);
    final config = ref.read(getPhoneBillConfigProvider(country.countryId)).value!;
    final coin = await showAppSheet<String>(
      ref.context,
      builder: (_) => ListTileSheet(
        title: t.transfer.pickCoin,
        items: config.availableCoins,
        selectedItem: selectedCoin,
      ),
    );
    if (coin != null) {
      ref.read(_selectedCoinProvider.notifier).set(coin);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final country = ref.watch(phoneBillSelectedCountryProvider).value!;
    final coin = ref.watch(_selectedCoinProvider);
    final config = ref.read(getPhoneBillConfigProvider(country.countryId)).value!;
    final coins = config.availableCoins;
    return SelectorView(
      useInverse: true,
      title: t.costOfLiving.coin,
      placeholder: t.costOfLiving.pCoin,
      value: coin,
      onTap: coins.length == 1 ? null : () => onCoinPick(ref),
    );
  }
}

class _AmountSelector extends ConsumerWidget with _Providers {
  const _AmountSelector({required this.data});
  final PhoneBillConfig data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final telNo = ref.watch(telNoProvider);
    if (!telNo.startsWith('0') && telNo.length < 2) {
      return const SizedBox();
    }
    if (telNo.startsWith('0') && telNo.length < 3) {
      return const SizedBox();
    }
    final product = ref.watch(selectedPhoneBillProductProvider);
    final prefix = telNo.startsWith('0')
        ? telNo.substring(0, 3)
        : '0${telNo.substring(0, 2)}';
    final products = data.findProducts(prefix);
    if (products == null || products.isEmpty) {
      return const SizedBox();
    }

    final textStyle = Theme.of(context).textTheme.bodyMedium;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t.costOfLiving.amount, style: textStyle),
          GridView.count(
            shrinkWrap: true,
            crossAxisCount: 4,
            mainAxisSpacing: 10,
            crossAxisSpacing: 15,
            childAspectRatio: 2,
            physics: const NeverScrollableScrollPhysics(),
            children: List.generate(products.length, (index) {
              return _ProductTile(
                product: products[index],
                selected: products[index].id == product?.id,
                onTap: () {
                  ref.read(selectedPhoneBillProductProvider.notifier).set(products[index]);
                },
              );
            }),
          ),
        ],
      ),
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
    final currencies = ref.watch(apiGetCurrenciesProvider).value;
    final coin = ref.watch(_selectedCoinProvider);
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
          subtitle: product != null
              ? '${product.amount} ${product.coin}'
              : '--',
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

class _BottomHints extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    late final textStyle = Theme.of(context).textTheme.bodyMedium;
    final desc = ref.watch(fetchBillsDescriptionProvider(ColMode.phone));
    return switch (desc) {
      AsyncData(:final value) when value.bizDesc != null => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        margin: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFAE5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          spacing: 10,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Text(
            //   t.bills.introduce,
            //   style: textStyle,
            // ),
            Text(
              value.bizDesc!,
              style: textStyle?.copyWith(color: const Color(0xFFF66F00)),
            ),
          ],
        ),
      ),
      _ => const SizedBox(),
    };
  }
}

class _SubmitButton extends ConsumerWidget with _Providers {
  void onSubmit(WidgetRef ref) async {
    final telNo = ref.read(telNoProvider);
    final coin = ref.read(_selectedCoinProvider);
    final product = ref.read(selectedPhoneBillProductProvider);
    final country = ref.read(phoneBillSelectedCountryProvider).value!;
    try {
      final data = {
        'mobileArea': country.areaNumber,
        'mobileNo': telNo,
        'payCurrency': coin,
        'productId': product!.id,
        'countryId': country.countryId
      };
      ref.read(loadingProvider.notifier).set(true);
      var order = await ref.read(createPhoneBillOrderProvider(data).future);
      ref.read(loadingProvider.notifier).set(false);
      final pinCode = await showPinCodeVerify(ref);
      if (!ref.context.mounted) return;
      if (pinCode != null) {
        showPaymentProcess(
          context: ref.context,
          accountId: telNo,
          asyncPayment: () async {
            String orderId = order['orderNo'];
            try {
              final signature = await ref
                  .read(payCryptoInstanceProvider.notifier)
                  .sign(order['clientSign']);
              order['clientSign'] = signature;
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
    final coin = ref.watch(_selectedCoinProvider);
    final product = ref.watch(selectedPhoneBillProductProvider);
    final loading = ref.watch(loadingProvider);
    var state = coin == null || product == null
        ? ButtonState.disabled
        : ButtonState.enabled;
    if (telNo.length < 6) {
      state = ButtonState.disabled;
    }
    return StateButton(
      label: t.life.mobile,
      state: loading ? ButtonState.loading : state,
      onPressed: () => onSubmit(ref),
    );
  }
}

class _ProductTile extends ConsumerWidget {
  const _ProductTile({
    required this.product,
    this.selected = false,
    required this.onTap
  });
  final PhoneBillProduct product;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeData = ref.read(appThemeProvider);
    final isDefaultTheme = themeData.code == null;
    final bgColor = switch (selected) {
      true => AppColors.primary,
      _ => switch(isDefaultTheme) {
        true => themeData.colorSchemeExtensions.inverseSurfaceContainer,
        _ => themeData.colorScheme.surfaceContainer
      },
    };
    final textColor = switch (selected) {
      true => Colors.white,
      _ => Colors.black,
    };
    return GestureDetector(
      onTap: onTap,
      child: Container(
        color: bgColor,
        child: Center(
          child: Text(
            '\$${product.amount}',
            style: TextStyle(color: textColor),
          ),
        ),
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
        Flexible(child: Text(subtitle, style: textStyle)),
      ],
    );
  }
}

mixin _Providers {
  TextInputProvider get telNoProvider =>
      textInputProvider(TextInputClan.rechargePhoneNumber);
  StringValueProvider get errorProvider =>
      stringValueProvider(StringValueClan.rechargeError);
  TextInputProvider get favoriteRemarkProvider =>
      textInputProvider(TextInputClan.remark);
  BoolValueProvider get isFavoriteProvider =>
      boolValueProvider(BoolValueClan.addFavorite);
  BoolValueProvider get loadingProvider =>
      boolValueProvider(BoolValueClan.rechargeLoading);
}