import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lanton/models/payment.dart';

import '../i18n/strings.g.dart';
import '../providers/apis.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import '../utils/overlays.dart';
import '../utils/routes.dart';
import '../widgets/buttons.dart';
import '../widgets/inputs.dart';
import '../widgets/scaffold.dart';
import '../widgets/wrappers.dart';
import 'country_picker.dart';
import 'payment_process.dart';
import 'pin_code_verify.dart';

InputProvider get _payeeFirstNameProvider =>
    inputProvider(InputClan.thunesPayeeFirstName);
InputProvider get _payeeLastNameProvider =>
    inputProvider(InputClan.thunesPayeeLastName);
InputProvider get _payerFirstNameProvider =>
    inputProvider(InputClan.thunesPayerFirstName);
InputProvider get _payerLastNameProvider =>
    inputProvider(InputClan.thunesPayerLastName);
InputProvider get _payerAddressProvider =>
    inputProvider(InputClan.thunesPayerAddress);
InputProvider get _payerIdCardNumberProvider =>
    inputProvider(InputClan.thunesPayerIdCardNumber);

class ThunesPage extends ConsumerWidget {
  final _saveAsRecentContactNotifier = ValueNotifier(false);
  final _selectedCountryNotifier = ValueNotifier(
    CountryCode(name: t.thunes.china, code: '86'),
  );

  ThunesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(_payeeFirstNameProvider);
    ref.watch(_payeeLastNameProvider);
    ref.watch(_payerFirstNameProvider);
    ref.watch(_payerLastNameProvider);
    ref.watch(_payerAddressProvider);
    ref.watch(_payerIdCardNumberProvider);

    const height = 58.0;
    const padding = EdgeInsets.symmetric(horizontal: 16);

    return AppScaffold(
      appBar: AppBar(
        title: Text(t.thunes.self, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      body: SafeArea(
        bottom: false,
        child: Container(
          // padding: const EdgeInsets.fromLTRB(0, 24, 0, 0),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: ListView(
            shrinkWrap: true,
            children: [
              const SizedBox(height: 60),
              Padding(
                padding: padding,
                child: BoxWrapper(
                  borderRadius: _borderRadius,
                  borderColor: _borderColor,
                  label: _label('国家'),
                  child: CupertinoButton(
                    minSize: height,
                    onPressed: () {},
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '中国',
                          style: TextStyle(color: Colors.black, fontSize: 15),
                        ),
                        // Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Padding(
                padding: padding,
                child: BoxWrapper(
                  borderRadius: _borderRadius,
                  borderColor: _borderColor,
                  label: _label('币种'),
                  child: CupertinoButton(
                    minSize: height,
                    onPressed: () {},
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'CNY',
                          style: TextStyle(color: Colors.black, fontSize: 15),
                        ),
                        // Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: padding,
                child: BoxWrapper(
                  borderRadius: _borderRadius,
                  borderColor: AppColors.primary,
                  borderWidth: 2,
                  child: Stack(
                    children: [
                      Center(
                        child: Column(
                          children: [
                            const SizedBox(height: 24),
                            Image.asset('assets/union_pay.png'),
                            const SizedBox(height: 6),
                            const Text('银行卡'),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Image.asset('assets/checked_filled.png'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _divider,
              // const Padding(
              //   padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              //   child: Text('最近转账伙伴'),
              // ),
              // ListTile(
              //   horizontalTitleGap: 4,
              //   leading: Image.asset('assets/union_pay.png'),
              //   title: const Text(
              //     '张三',
              //     style: TextStyle(fontWeight: FontWeight.bold),
              //   ),
              //   subtitle: const Text('中国银行'),
              // ),
              // const SizedBox(height: 4),
              // Padding(
              //   padding: padding,
              //   child: CupertinoButton(
              //     color: AppColors.lightPrimary,
              //     onPressed: () {},
              //     child: const Text(
              //       '显示更多',
              //       style: TextStyle(color: Colors.black, fontSize: 15),
              //     ),
              //   ),
              // ),
              // const SizedBox(height: 16),
              // _divider,
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Text('收款人信息'),
              ),
              Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 16, right: 4),
                      child: BoxWrapper(
                        label: _label('姓'),
                        borderRadius: _borderRadius,
                        borderColor: _borderColor,
                        child: InputText(inputProvider: _payeeLastNameProvider),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      context.pushNamed(AppRoute.thunesContacts.name);
                    },
                    icon: Image.asset('assets/contacts.png'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Padding(
                padding: padding,
                child: BoxWrapper(
                  label: _label('名'),
                  borderRadius: _borderRadius,
                  borderColor: _borderColor,
                  child: InputText(inputProvider: _payeeFirstNameProvider),
                ),
              ),
              _spacing,
              Padding(
                padding: padding,
                child: BoxWrapper(
                  label: _label('银行卡号'),
                  borderRadius: _borderRadius,
                  borderColor: _borderColor,
                  child: InputText(inputProvider: _payeeFirstNameProvider),
                ),
              ),
              const SizedBox(height: 16),
              ValueListenableBuilder(
                valueListenable: _saveAsRecentContactNotifier,
                builder: (context, saveAsRecentContact, _) {
                  return Align(
                    alignment: Alignment.centerRight,
                    child: InkWell(
                      onTap: () {
                        _saveAsRecentContactNotifier.value =
                            !saveAsRecentContact;
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 16),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.lightPrimary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            saveAsRecentContact
                                ? const Icon(
                                  size: 18,
                                  Icons.check_circle,
                                  color: AppColors.green,
                                )
                                : const Icon(
                                  size: 18,
                                  Icons.circle_outlined,
                                  color: AppColors.greyBB,
                                ),
                            const SizedBox(width: 4),
                            const Text(
                              '保存为常用转账伙伴',
                              style: TextStyle(
                                color: AppColors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              _divider,
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Text('付款人信息'),
              ),
              const SizedBox(height: 6),
              Padding(
                padding: padding,
                child: BoxWrapper(
                  label: _label('姓'),
                  borderRadius: _borderRadius,
                  borderColor: _borderColor,
                  child: InputText(inputProvider: _payerLastNameProvider),
                ),
              ),
              _spacing,
              Padding(
                padding: padding,
                child: BoxWrapper(
                  label: _label('名'),
                  borderRadius: _borderRadius,
                  borderColor: _borderColor,
                  child: InputText(inputProvider: _payerFirstNameProvider),
                ),
              ),
              _spacing,
              Padding(
                padding: padding,
                child: BoxWrapper(
                  label: _label('地址'),
                  borderRadius: _borderRadius,
                  borderColor: _borderColor,
                  child: InputText(inputProvider: _payerAddressProvider),
                ),
              ),
              _spacing,
              ValueListenableBuilder<CountryCode>(
                valueListenable: _selectedCountryNotifier,
                builder: (context, selectedCountry, _) {
                  return Padding(
                    padding: padding,
                    child: BoxWrapper(
                      borderRadius: _borderRadius,
                      borderColor: _borderColor,
                      label: _label('国籍'),
                      child: CupertinoButton(
                        minSize: height,
                        onPressed: () async {
                          final country = await showCountryPicker(
                            context: ref.context,
                            selectedCountry: selectedCountry.code,
                          );
                          if (country != null) {
                            _selectedCountryNotifier.value = country;
                          }
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              selectedCountry.name,
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 15,
                              ),
                            ),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              _spacing,
              Padding(
                padding: padding,
                child: BoxWrapper(
                  label: _label('身份证号'),
                  borderRadius: _borderRadius,
                  borderColor: _borderColor,
                  child: InputText(inputProvider: _payerIdCardNumberProvider),
                ),
              ),
              _spacing,
              Padding(
                padding: padding,
                child: BoxWrapper(
                  borderRadius: _borderRadius,
                  borderColor: _borderColor,
                  label: _label('生日'),
                  child: CupertinoButton(
                    minSize: height,
                    onPressed: () {},
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '2002/02/10',
                          style: TextStyle(color: Colors.black, fontSize: 15),
                        ),
                        Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        width: double.infinity,
        child: ActionButton(
          text: t.common.next,
          onPressed: () async {
            // context.pushNamed(AppRoute.thunesInputAmount.name);
            final pinCode = await showPinCodeVerify(ref);
            if (pinCode == null) return;
            final creditInfo = {'card_number': '6222040000030100'};
            final payerInfo = {
              'lastname': 'from',
              'firstname': 'from',
              'code': '1779994364131463169',
              'date_of_birth': '2008-12-01',
              'country_of_birth_iso_code': 'CHN',
              'nationality_country_iso_code': 'CHN',
              'address': 'chengdu',
              'city': 'chengdu',
              'country_iso_code': 'CHN',
              'id_number': '510525198908100310',
              'id_type': 'NATIONAL_ID',
            };
            final receiverInfo = {
              'lastname': 'LIU',
              'firstname': 'XIOS',
              'id_type': 'NATIONAL_ID',
              'id_number': '510525198908100310',
            };
            await showPaymentProcess(
              context: context,
              accountId: creditInfo['card_number']!,
              asyncPayment: () async {
                try {
                  final order = await ref.read(
                    apiThunesCreateOrderProvider(
                      creditInfo: creditInfo,
                      payerInfo: payerInfo,
                      receiverInfo: receiverInfo,
                      calculateRate: '6.97156798029556',
                      detailConfigCode: '735',
                      payAmount: '6.44',
                      feeAmount: '5',
                      withdrawAmount: '10',
                      withdrawCountryCode: 'CHN',
                      withdrawCountryName: 'China',
                      withdrawCurrencyCode: 'CNY',
                      withdrawWayId: '2067',
                      withdrawWayName: 'UnionPay',
                    ).future,
                  );
                  // sign order
                  final signature = await ref.read(
                    apiClientSignProvider(clientSign: order.clientSign).future,
                  );
                  // pay order
                  await ref.read(
                    apiPayThunesOrderProvider(
                      orderId: order.id,
                      password: pinCode,
                      clientSign: signature,
                    ).future,
                  );
                  return ThunesTransferResult(
                    orderId: order.id,
                    status: PaymentStatus.succeed,
                    coin: order.currency,
                    amount: order.payAmount,
                    fee: order.feeAmount,
                    rate: order.calculateRate,
                  );
                } catch (e) {
                  showErrorToast(e);
                  return ThunesTransferResult.failed('');
                }
              },
            );
          },
        ),
      ),
    );
  }

  Widget get _divider => Container(color: AppColors.lightPrimary, height: 10);
  double get _borderRadius => 12;
  Color get _borderColor => AppColors.grey77;
  Widget _label(String text) =>
      Text(text, style: const TextStyle(color: AppColors.grey77));
  Widget get _spacing => const SizedBox(height: 24);
}
