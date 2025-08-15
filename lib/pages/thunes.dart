import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../extensions/date_time.dart';
import '../i18n/strings.g.dart';
import '../providers/thunes.dart';
import '../utils/colors.dart';
import '../utils/overlays.dart';
import '../utils/routes.dart';
import '../utils/sheets.dart';
import '../utils/validators.dart';
import '../widgets/buttons.dart';
import '../widgets/inputs.dart';
import '../widgets/scaffold.dart';
import '../widgets/sheets.dart';
import '../widgets/wrappers.dart';
import 'thunes_country_picker.dart';

const _borderRadius = 12.0;
const _borderColor = AppColors.grey77;
const _spacing = SizedBox(height: 24);
final _divider = Container(color: AppColors.lightPrimary, height: 10);
final _formKey = GlobalKey<FormState>();

class ThunesPage extends ConsumerStatefulWidget {
  const ThunesPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ThunesPageState();
}

class _ThunesPageState extends ConsumerState<ThunesPage> {
  @override
  void initState() {
    super.initState();

    // final regex = RegExp(r'\d');
    // print(regex.hasMatch('中1'));
    // print(regex.hasMatch('sss'));
    // print(regex.hasMatch('中s5s文'));
    // print(regex.hasMatch('english'));

    ref.listenManual(thunesPayerProvider, (_, asyncValue) {
      if (asyncValue.hasValue) {
        // auto fill payer info
        final payer = asyncValue.requireValue;
        ref
          ..read(
            thunesPayerFirstNameResetProvider.notifier,
          ).set(payer?.firstName ?? '')
          ..read(
            thunesPayerLastNameResetProvider.notifier,
          ).set(payer?.lastName ?? '')
          ..read(thunesPayerCityResetProvider.notifier).set(payer?.city ?? '')
          ..read(
            thunesPayerAddressResetProvider.notifier,
          ).set(payer?.address ?? '')
          ..read(
            thunesPayerIdCardNumberResetProvider.notifier,
          ).set(payer?.idCardNumber ?? '')
          ..read(thunesPayerBirthdayProvider.notifier).set(payer?.dateOfBirth);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final allFieldsValid = _formKey.currentState?.validate() ?? false;
    final creditCardNumberError =
        ref.watch(thunesPayeeCreditCardNumberErrorProvider).valueOrNull;
    final enabled = allFieldsValid && creditCardNumberError == null;
    return Form(
      key: _formKey,
      child: AppScaffold(
        appBar: AppBar(
          title: Text(
            t.thunes.self,
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          systemOverlayStyle: SystemUiOverlayStyle.light,
          actions: [
            IconButton(
              onPressed: () {
                context.pushNamed(AppRoute.thunesOrderList.name);
              },
              icon: Image.asset('assets/thunes_order_list.png'),
            ),
          ],
        ),
        body: SafeArea(
          bottom: false,
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: ListView(
              shrinkWrap: true,
              children: [
                const SizedBox(height: 40),
                _top(context, ref),
                _divider,
                // _contacts(context, ref),
                // _divider,
                _payee(context, ref),
                _divider,
                _payer(context, ref),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: Container(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          width: double.infinity,
          child: ActionButton(
            text: t.common.next,
            onPressed:
                enabled
                    ? () async {
                      final payeeFirstName = ref.read(
                        thunesPayeeFirstNameProvider,
                      );
                      final payeeLastName = ref.read(
                        thunesPayeeLastNameProvider,
                      );
                      final payeeIdCardNumber = ref.read(
                        thunesPayeeIdCardNumberProvider,
                      );
                      final payeeCreditCardNumber = ref.read(
                        thunesPayeeCreditCardNumberProvider,
                      );
                      final payerFirstName = ref.read(
                        thunesPayerFirstNameProvider,
                      );
                      final payerLastName = ref.read(
                        thunesPayerLastNameProvider,
                      );
                      final payerIdCardNumber = ref.read(
                        thunesPayerIdCardNumberProvider,
                      );
                      final payerCity = ref.read(thunesPayerCityProvider);
                      final payerAddress = ref.read(thunesPayerAddressProvider);
                      final payerBirthday = ref.read(
                        thunesPayerBirthdayProvider,
                      );

                      if (payeeLastName.isEmpty ||
                          payeeFirstName.isEmpty ||
                          payeeIdCardNumber.isEmpty ||
                          payeeCreditCardNumber.isEmpty ||
                          payerLastName.isEmpty ||
                          payerFirstName.isEmpty ||
                          payerIdCardNumber.isEmpty ||
                          payerCity.isEmpty ||
                          payerAddress.isEmpty ||
                          payerBirthday == null) {
                        showErrorToast('字段不能为空');
                        return;
                      }
                      context.pushNamed(AppRoute.thunesInputAmount.name);
                    }
                    : null,
          ),
        ),
      ),
    );
  }

  Widget _top(BuildContext context, WidgetRef ref) {
    final country = ref.watch(thunesWithdrawCountryProvider)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          BoxWrapper(
            borderRadius: _borderRadius,
            borderColor: _borderColor,
            label: _label(t.thunes.country),
            child: CupertinoButton(
              onPressed: () {},
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    country.name,
                    style: const TextStyle(color: Colors.black, fontSize: 15),
                  ),
                  // Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          BoxWrapper(
            borderRadius: _borderRadius,
            borderColor: _borderColor,
            label: _label(t.thunes.currency),
            child: CupertinoButton(
              onPressed: () {},
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    ref.watch(thunesSelectedCurrencyCodeProvider),
                    style: const TextStyle(color: Colors.black, fontSize: 15),
                  ),
                  // Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          BoxWrapper(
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
                      Text(t.thunes.creditCard),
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
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // Widget _contacts(BuildContext context, WidgetRef ref) {
  //   return Padding(
  //     padding: const EdgeInsets.symmetric(horizontal: 16),
  //     child: Column(
  //       children: [
  //         const SizedBox(height: 16),
  //         Align(
  //           alignment: Alignment.centerLeft,
  //           child: Text(t.thunes.recentTransfers),
  //         ),
  //         const SizedBox(height: 16),
  //         ListTile(
  //           horizontalTitleGap: 4,
  //           contentPadding: EdgeInsets.zero,
  //           leading: Image.asset('assets/union_pay.png'),
  //           title: const Text(
  //             '张三',
  //             style: TextStyle(fontWeight: FontWeight.bold),
  //           ),
  //           subtitle: const Text('中国银行'),
  //         ),
  //         const SizedBox(height: 4),
  //         SizedBox(
  //           width: double.infinity,
  //           child: CupertinoButton(
  //             color: AppColors.lightPrimary,
  //             onPressed: () {},
  //             child: const Text(
  //               '显示更多',
  //               style: TextStyle(color: Colors.black, fontSize: 15),
  //             ),
  //           ),
  //         ),
  //         const SizedBox(height: 16),
  //       ],
  //     ),
  //   );
  // }

  Widget _payee(BuildContext context, WidgetRef ref) {
    ref
      ..watch(thunesPayeeFirstNameProvider)
      ..watch(thunesPayeeLastNameProvider)
      ..watch(thunesPayeeIdCardNumberProvider)
      ..watch(thunesPayeeCreditCardNumberProvider)
      ..watch(thunesPayeeFirstNameResetProvider)
      ..watch(thunesPayeeLastNameResetProvider)
      ..watch(thunesPayeeIdCardNumberResetProvider)
      // keep the selected payee
      ..watch(thunesSelectedPayeeProvider);

    final creditCardNumberError =
        ref.watch(thunesPayeeCreditCardNumberErrorProvider).valueOrNull;
    final saveAsRecentContacts = ref.watch(thunesSaveToRecentContactsProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(t.thunes.receiverInfo),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: BoxWrapper(
                  label: _label(t.thunes.lastName),
                  borderRadius: _borderRadius,
                  borderColor: _borderColor,
                  child: InputText(
                    inputProvider: thunesPayeeLastNameProvider,
                    resetProvider: thunesPayeeLastNameResetProvider,
                    hintText: t.thunes.hint.name,
                    autovalidateMode: AutovalidateMode.onUnfocus,
                    validator: thunesPersonNameValidator,
                    keyboardType: TextInputType.name,
                  ),
                ),
              ),
              IconButton(
                onPressed: () {
                  context.pushNamed(AppRoute.thunesContactList.name);
                },
                icon: Image.asset('assets/contacts.png'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          BoxWrapper(
            label: _label(t.thunes.firstName),
            borderRadius: _borderRadius,
            borderColor: _borderColor,
            child: InputText(
              inputProvider: thunesPayeeFirstNameProvider,
              resetProvider: thunesPayeeFirstNameResetProvider,
              hintText: t.thunes.hint.name,
              autovalidateMode: AutovalidateMode.onUnfocus,
              validator: thunesPersonNameValidator,
              keyboardType: TextInputType.name,
            ),
          ),
          _spacing,
          BoxWrapper(
            label: _label(t.thunes.idCardNumber),
            borderRadius: _borderRadius,
            borderColor: _borderColor,
            child: InputText(
              inputProvider: thunesPayeeIdCardNumberProvider,
              resetProvider: thunesPayeeIdCardNumberResetProvider,
              hintText: t.thunes.hint.input,
              autovalidateMode: AutovalidateMode.onUnfocus,
              validator: chinaIdCardNumberValidator,
            ),
          ),
          _spacing,
          BoxWrapper(
            label: _label(t.thunes.creditCardNumber),
            borderRadius: _borderRadius,
            borderColor: _borderColor,
            child: InputText(
              inputProvider: thunesPayeeCreditCardNumberProvider,
              resetProvider: thunesPayeeCreditCardNumberResetProvider,
              hintText: t.thunes.hint.input,
              errorText: creditCardNumberError,
              keyboardType: TextInputType.number,
              autovalidateMode: AutovalidateMode.onUnfocus,
              validator: nonBlankValidator,
            ),
          ),
          _spacing,
          Align(
            alignment: Alignment.centerRight,
            child: InkWell(
              onTap: () {
                ref.read(thunesSaveToRecentContactsProvider.notifier).toggle();
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.lightPrimary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    saveAsRecentContacts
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
                    Text(
                      t.thunes.saveAsContacts,
                      style: const TextStyle(
                        color: AppColors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _payer(BuildContext context, WidgetRef ref) {
    ref.watch(thunesPayerFirstNameProvider);
    ref.watch(thunesPayerLastNameProvider);
    ref.watch(thunesPayerCityProvider);
    ref.watch(thunesPayerAddressProvider);
    ref.watch(thunesPayerIdCardNumberProvider);
    final payerNationality = ref.watch(thunesPayerNationalityProvider)!;
    final payerBirthday = ref.watch(thunesPayerBirthdayProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(t.thunes.payerInfo),
          ),
          const SizedBox(height: 16),
          BoxWrapper(
            label: _label(t.thunes.lastName),
            borderRadius: _borderRadius,
            borderColor: _borderColor,
            child: InputText(
              inputProvider: thunesPayerLastNameProvider,
              resetProvider: thunesPayerLastNameResetProvider,
              hintText: t.thunes.hint.name,
              autovalidateMode: AutovalidateMode.onUnfocus,
              validator: thunesPersonNameValidator,
              keyboardType: TextInputType.name,
            ),
          ),
          _spacing,
          BoxWrapper(
            label: _label(t.thunes.firstName),
            borderRadius: _borderRadius,
            borderColor: _borderColor,
            child: InputText(
              inputProvider: thunesPayerFirstNameProvider,
              resetProvider: thunesPayerFirstNameResetProvider,
              hintText: t.thunes.hint.name,
              autovalidateMode: AutovalidateMode.onUnfocus,
              validator: thunesPersonNameValidator,
              keyboardType: TextInputType.name,
            ),
          ),
          _spacing,
          BoxWrapper(
            label: _label(t.thunes.city),
            borderRadius: _borderRadius,
            borderColor: _borderColor,
            child: InputText(
              inputProvider: thunesPayerCityProvider,
              resetProvider: thunesPayerCityResetProvider,
              hintText: t.thunes.hint.city,
              autovalidateMode: AutovalidateMode.onUnfocus,
              validator: thunesCityValidator,
            ),
          ),
          _spacing,
          BoxWrapper(
            label: _label(t.thunes.address),
            borderRadius: _borderRadius,
            borderColor: _borderColor,
            child: InputText(
              inputProvider: thunesPayerAddressProvider,
              resetProvider: thunesPayerAddressResetProvider,
              hintText: t.thunes.hint.address,
              autovalidateMode: AutovalidateMode.onUnfocus,
              validator: thunesAddressValidator,
            ),
          ),
          _spacing,
          BoxWrapper(
            borderRadius: _borderRadius,
            borderColor: _borderColor,
            label: _label(t.thunes.nationality),
            child: CupertinoButton(
              onPressed: () async {
                final country = await showThunesCountryPicker(
                  context: context,
                  selectedCountry: payerNationality.code,
                );
                if (country != null) {
                  ref
                      .read(thunesPayerNationalityProvider.notifier)
                      .set(country);
                }
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    payerNationality.name,
                    style: const TextStyle(color: Colors.black, fontSize: 15),
                  ),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
          _spacing,
          BoxWrapper(
            label: _label(t.thunes.idCardNumber),
            borderRadius: _borderRadius,
            borderColor: _borderColor,
            child: InputText(
              inputProvider: thunesPayerIdCardNumberProvider,
              resetProvider: thunesPayerIdCardNumberResetProvider,
              hintText: t.thunes.hint.input,
              autovalidateMode: AutovalidateMode.onUnfocus,
              validator: chinaIdCardNumberValidator,
            ),
          ),
          _spacing,
          BoxWrapper(
            borderRadius: _borderRadius,
            borderColor: _borderColor,
            label: _label(t.thunes.birthday),
            child: CupertinoButton(
              onPressed: () async {
                final date = await showAppSheet(
                  context,
                  builder: (_) => const SelectDateSheet(),
                );
                if (date != null) {
                  ref.read(thunesPayerBirthdayProvider.notifier).set(date);
                }
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    payerBirthday?.yyyyMMdd ?? t.thunes.hint.birthday,
                    style: TextStyle(
                      color:
                          payerBirthday != null
                              ? Colors.black
                              : AppColors.greyBB,
                      fontSize: 15,
                    ),
                  ),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text) =>
      Text(text, style: const TextStyle(color: AppColors.grey77));
}
