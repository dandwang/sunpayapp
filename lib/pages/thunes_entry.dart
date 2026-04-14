import 'package:collection/collection.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../common/extensions/async_value.dart';
import '../common/providers/debounce.dart';
import '../common/providers/values.dart';
import '../common/widgets/inputs.dart';
import '../extensions/date_time.dart';
import '../extensions/string.dart';
import '../i18n/strings.g.dart';
import '../models/thunes/dropdowns.dart';
import '../models/thunes/fields.dart';
import '../models/thunes/keys.dart';
import '../models/thunes/triple.dart';
import '../providers/apis.dart';
import '../providers/thunes.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';
import '../utils/logger.dart';
import '../utils/overlays.dart';
import '../utils/routes.dart';
import '../utils/sheets.dart';
import '../utils/validators.dart';
import '../widgets/buttons.dart';
import '../widgets/scaffolds.dart';
import '../widgets/sheets.dart';
import '../widgets/wrappers.dart';
import 'country_picker.dart';
import 'thunes_country_picker.dart';
import '/modules/theme/providers.dart';

final _formKey = GlobalKey<FormState>();

class ThunesEntryPage extends ConsumerStatefulWidget {
  const ThunesEntryPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _ThunesEntryPageState();
}

class _ThunesEntryPageState extends ConsumerState<ThunesEntryPage> {
  @override
  void initState() {
    super.initState();

    ref.listenManual(thunesSelectedWithdrawWayIdProvider, (_, withdrawWayId) {
      for (final type in ThunesFieldType.values) {
        final provider = ThunesField.selectedIndexOfFieldsListProvider(type);
        ref.read(provider.notifier).set(0);
      }
      for (final type in ThunesFieldType.values) {
        ref.read(thunesUtilsProvider.notifier).resetAllFields(type);
      }
      final isChinaUnionPay = withdrawWayId == chinaUnionPayWithdrawWayId;
      if (isChinaUnionPay) {
        const idType = 'NATIONAL_ID';
        ref
          ..read(
            const ThunesBeneficiaryField(
              ThunesKey.idType,
            ).selectedValueProvider.notifier,
          ).set(idType)
          ..read(
            const ThunesSenderField(
              ThunesKey.idType,
            ).selectedValueProvider.notifier,
          ).set(idType);
      }
    });

    ref.listenManual(thunesSavedSenderProvider, (_, asyncValue) {
      if (!asyncValue.ready) return;
      // autofill sender fields
      final savedSender = asyncValue.requireValue;
      final type = ThunesFieldType.sender;
      if (savedSender == null) {
        ref.read(thunesUtilsProvider.notifier).resetAllFields(type);
      } else {
        final sender = ThunesSender.fromString(savedSender.payerInfo);
        ref
            .read(thunesUtilsProvider.notifier)
            .setAllFields(type, sender.toJson());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    _watchAllFieldProviders();
    ref
      ..watch(thunesUtilsProvider)
      ..watch(thunesSelectedContactProvider)
      ..watch(apiGetCountryListProvider)
      ..watch(apiThunesGetCountryListProvider);
    final withdrawWayId = ref.watch(thunesSelectedWithdrawWayIdProvider);
    return Form(
      key: _formKey,
      child: ThunesAppScaffold(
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
              children: [
                const SizedBox(height: 24),
                const _Currency(),
                const _Country(),
                const _WithdrawWay(),
                const _Divider(),
                const _ThunesTrinity(type: ThunesFieldType.beneficiary),
                const _ThunesTrinity(type: ThunesFieldType.credit),
                const _Divider(),
                const _ThunesTrinity(type: ThunesFieldType.sender),
                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: KeyboardVisibilityWrapper(
          child: SizedBox(
            width: double.infinity,
            child: ActionButton(
              text: t.common.next,
              onPressed: () {
                final isChinaUnionPay =
                    withdrawWayId == chinaUnionPayWithdrawWayId;
                if (isChinaUnionPay) {
                  // special process for china union pay,
                  // use idNumber as china resident id number
                  _copyIdNumberToCode(
                    const ThunesBeneficiaryField(ThunesKey.idNumber),
                    const ThunesBeneficiaryField(ThunesKey.code),
                  );
                  _copyIdNumberToCode(
                    const ThunesSenderField(ThunesKey.idNumber),
                    const ThunesSenderField(ThunesKey.code),
                  );
                }
                _changePersonNameToUpperCase(ThunesFieldType.beneficiary);
                _changePersonNameToUpperCase(ThunesFieldType.sender);

                final enabled = _formKey.currentState!.validate();
                if (!enabled) {
                  showToast(t.error.input.completeFilling);
                  return;
                }
                for (final type in ThunesFieldType.values) {
                  logger.d(
                    '💡💡💡 $type ${ref.read(thunesEditingFieldInfoProvider(type))}',
                  );
                }

                context.pushNamed(AppRoute.thunesInputAmount.name);

                // const field = ThunesCreditField(ThunesKey.idNumber);
                // final inputValue = ref.read(field.inputTextProvider);
                // final resetValue = ref.read(field.resetInputProvider);
                // final selectedValue = ref.read(field.selectedValueProvider);
                // print(
                //   '💡💡💡 ${field.key}: inputValue: $inputValue, resetValue: $resetValue, selectedValue: $selectedValue',
                // );
              },
            ),
          ),
        ),
      ),
    );
  }

  void _copyIdNumberToCode(ThunesField idNumberField, ThunesField codeField) {
    final idNumber = ref.read(idNumberField.inputTextProvider);
    // NOTE: we must set reset provider and input provider explicitly
    // because code field widget is absent and only it's providers exist
    ref.read(codeField.resetInputProvider.notifier).set(idNumber);
    ref.read(codeField.inputTextProvider.notifier).set(idNumber);
  }

  void _changePersonNameToUpperCase(ThunesFieldType type) {
    final fields = ref.read(thunesSelectedFieldListProvider(type));
    for (final field in fields) {
      if (field.key == ThunesKey.lastname ||
          field.key == ThunesKey.firstname ||
          field.key == ThunesKey.middlename ||
          field.key == ThunesKey.lastname2) {
        final inputValue = ref.read(field.inputTextProvider);
        ref
            .read(field.inputTextProvider.notifier)
            .set(inputValue.toUpperCase());
      }
    }
  }

  void _watchAllFieldProviders() {
    for (final type in ThunesFieldType.values) {
      final provider = ThunesField.selectedIndexOfFieldsListProvider(type);
      ref.watch(provider);
    }
    for (final type in ThunesFieldType.values) {
      _watchFieldProviders(type);
    }
  }

  void _watchFieldProviders(ThunesFieldType type) {
    final map = switch (type) {
      ThunesFieldType.credit => const ThunesCredit().toJson(),
      ThunesFieldType.beneficiary => const ThunesBeneficiary().toJson(),
      ThunesFieldType.sender => const ThunesSender().toJson(),
    };
    for (final e in map.entries) {
      final field = ThunesField.fromType(type: type, underlyingValue: e.key);
      ref.watch(field.inputTextProvider);
      ref.watch(field.resetInputProvider);
      ref.watch(field.selectedValueProvider);
    }
  }
}

class _Currency extends ConsumerStatefulWidget {
  const _Currency();

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _CurrencyState();
}

class _CurrencyState extends ConsumerState<_Currency>
    with AutomaticKeepAliveClientMixin {
  final _controller = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();

    final currencyCode = ref.read(thunesSelectedCurrencyCodeProvider);
    _controller.text = currencyCode ?? '';

    ref.listenManual(thunesSelectedCurrencyCodeProvider, (_, currencyCode) {
      _controller.text = currencyCode ?? '';
    });

    ref.listenManual(thunesConfigProvider, (_, asyncValue) {
      if (!asyncValue.ready) return;
      final currencyConfigs = asyncValue.requireValue;
      final currencyCode = ref
          .read(thunesUtilsProvider.notifier)
          .preferredCurrencyCode(currencyConfigs);
      ref.read(thunesSelectedCurrencyCodeProvider.notifier).set(currencyCode);
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final currencyConfigs = ref.watch(thunesConfigProvider).value ?? [];
    final entries = currencyConfigs
        .map(
          (e) =>
              DropdownMenuEntry(value: e.currencyCode, label: e.currencyCode),
        )
        .toList();
    return _Box(
      title: t.thunes.currency,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return DropdownMenu<String>(
            controller: _controller,
            width: constraints.maxWidth,
            inputDecorationTheme: const InputDecorationTheme(
              contentPadding: EdgeInsets.only(left: 12),
            ),
            dropdownMenuEntries: entries,
            onSelected: (value) => ref
                .read(thunesSelectedCurrencyCodeProvider.notifier)
                .set(value),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class _Country extends ConsumerStatefulWidget {
  const _Country();

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _CountryState();
}

class _CountryState extends ConsumerState<_Country>
    with AutomaticKeepAliveClientMixin {
  final _controller = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();

    final countryConfig = ref.read(thunesSelectedCountryConfigProvider).value;
    _controller.text = countryConfig?.countryName ?? '';

    ref.listenManual(thunesSelectedCountryConfigProvider, (_, asyncValue) {
      if (!asyncValue.ready) return;
      final countryConfig = asyncValue.requireValue;
      _controller.text = countryConfig?.countryName ?? '';
    });

    ref.listenManual(thunesSelectedCurrencyConfigProvider, (_, asyncValue) {
      if (!asyncValue.ready) return;
      final currencyConfig = asyncValue.requireValue;
      if (currencyConfig == null) return;
      final countryCode = ref
          .read(thunesUtilsProvider.notifier)
          .preferredCountryCode(currencyConfig);
      ref.read(thunesSelectedCountryCodeProvider.notifier).set(countryCode);
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final currencyConfig = ref
        .watch(thunesSelectedCurrencyConfigProvider)
        .value;
    final entries = currencyConfig?.countryEntries ?? [];
    return _Box(
      title: t.thunes.country,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return DropdownMenu<String>(
            controller: _controller,
            width: constraints.maxWidth,
            inputDecorationTheme: const InputDecorationTheme(
              contentPadding: EdgeInsets.only(left: 12),
            ),
            dropdownMenuEntries: entries,
            onSelected: (value) =>
                ref.read(thunesSelectedCountryCodeProvider.notifier).set(value),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class _WithdrawWay extends ConsumerStatefulWidget {
  const _WithdrawWay();

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _WithdrawWayState();
}

class _WithdrawWayState extends ConsumerState<_WithdrawWay>
    with AutomaticKeepAliveClientMixin {
  final _controller = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();

    final withdrawConfig = ref.read(thunesSelectedWithdrawConfigProvider).value;
    _controller.text = withdrawConfig?.withdrawWayName ?? '';

    ref.listenManual(thunesSelectedWithdrawConfigProvider, (_, asyncValue) {
      if (!asyncValue.ready) return;
      final withdrawConfig = asyncValue.requireValue;
      _controller.text = withdrawConfig?.withdrawWayName ?? '';
    });

    ref.listenManual(thunesSelectedCountryConfigProvider, (_, asyncValue) {
      if (!asyncValue.ready) return;
      final countryConfig = asyncValue.requireValue;
      if (countryConfig == null) return;
      final countryCode = ref
          .read(thunesUtilsProvider.notifier)
          .preferredWithdrawWayId(countryConfig);
      ref.read(thunesSelectedWithdrawWayIdProvider.notifier).set(countryCode);
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final countryConfig = ref.watch(thunesSelectedCountryConfigProvider).value;
    final entries = countryConfig?.widthwarWayEntries ?? [];
    return _Box(
      title: t.thunes.withdrawWay,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return DropdownMenu<String>(
            controller: _controller,
            width: constraints.maxWidth,
            inputDecorationTheme: const InputDecorationTheme(
              contentPadding: EdgeInsets.only(left: 12),
            ),
            dropdownMenuEntries: entries,
            onSelected: (value) => ref
                .read(thunesSelectedWithdrawWayIdProvider.notifier)
                .set(value),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class _ThunesTrinity extends ConsumerWidget {
  final ThunesFieldType type;

  const _ThunesTrinity({required this.type});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(thunesSelectedWithdrawConfigProvider).value;
    if (config == null) return const SizedBox.shrink();
    final fieldsList = config.fieldsList(type: type);
    if (fieldsList.isEmpty) return const SizedBox.shrink();
    return _ThunesFieldsList(type: type, fieldsList: fieldsList);
  }
}

class _ThunesFieldsList extends ConsumerWidget {
  final ThunesFieldType type;
  final List<List<ThunesField>> fieldsList;

  const _ThunesFieldsList({required this.type, required this.fieldsList});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedFields = ref.watch(thunesSelectedFieldListProvider(type));
    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        if (type == ThunesFieldType.beneficiary)
          const _BeneficiaryHeader()
        else if (type == ThunesFieldType.sender)
          const _SenderHeader(),
        if (fieldsList.length > 1)
          _FieldListSelection(type: type, fieldsList: fieldsList),
        for (final field in selectedFields)
          _ThunesField(type: type, field: field),
        if (type == ThunesFieldType.credit) const _SaveToContacts(),
      ],
    );
  }
}

class _BeneficiaryHeader extends ConsumerWidget {
  const _BeneficiaryHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final withdrawWayId = ref.watch(thunesSelectedWithdrawWayIdProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(t.thunes.receiverInfo),
          CupertinoButton(
            onPressed: () {
              context.pushNamed(
                AppRoute.thunesContactList.name,
                queryParameters: {
                  AppRouteQueryParameter.id.name: withdrawWayId,
                },
              );
            },
            padding: const EdgeInsets.all(12),
            color: AppColors.lightPrimary,
            child: Row(
              spacing: 10,
              children: [
                Image.asset('assets/contacts.png'),
                Text(
                  t.thunes.contacts,
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SenderHeader extends ConsumerWidget {
  const _SenderHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      child: Text(t.thunes.payerInfo),
    );
  }
}

class _SaveToContacts extends ConsumerWidget {
  const _SaveToContacts();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saveToContacts = ref.watch(thunesSaveToContactsProvider);
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: InkWell(
        onTap: () {
          ref.read(thunesSaveToContactsProvider.notifier).toggle();
        },
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.lightPrimary,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              saveToContacts
                  ? Icon(
                      size: 18,
                      Icons.check_circle,
                      color: AppColors.primary,
                    )
                  : const Icon(
                      size: 18,
                      Icons.circle_outlined,
                      color: AppColors.greyBB,
                    ),
              const SizedBox(width: 4),
              Text(
                t.thunes.saveAsContacts,
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThunesField extends ConsumerWidget {
  final ThunesFieldType type;
  final ThunesField field;

  const _ThunesField({required this.type, required this.field});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCountryCode = ref.watch(thunesSelectedCountryCodeProvider);
    final withdrawWayId = ref.watch(thunesSelectedWithdrawWayIdProvider);
    final isChinaUnionPay = withdrawWayId == chinaUnionPayWithdrawWayId;
    return switch (field.key) {
      ThunesKey.msisdn => _PhoneNumberField(
        field,
        key: ValueKey(ref.watch(thunesSelectedWithdrawWayIdProvider)),
      ),
      ThunesKey.dateOfBirth ||
      ThunesKey.idDeliveryDate ||
      ThunesKey.idExpirationDate => _DateField(field),
      ThunesKey.countryIsoCode ||
      ThunesKey.idCountryIsoCode ||
      ThunesKey.countryOfBirthIsoCode ||
      ThunesKey.nationalityCountryIsoCode => _CountryField(field),
      ThunesKey.idType =>
        isChinaUnionPay
            ? const SizedBox.shrink()
            : _DropdownMenu(
                field: field,
                entries: ThunesDropdown.entries(ThunesDropdownIdType.values),
              ),
      ThunesKey.gender => _DropdownMenu(
        field: field,
        entries: ThunesDropdown.entries(ThunesDropdownGender.values),
      ),
      ThunesKey.accountType => _DropdownMenu(
        field: field,
        entries: ThunesDropdown.entries(ThunesDropdownBankAccountType.values),
      ),
      ThunesKey.beneficiaryRelationship => _DropdownMenu(
        field: field,
        entries: ThunesDropdown.entries(
          ThunesDropdownBeneficiaryRelationship.values,
        ),
      ),
      ThunesKey.sourceOfFunds => _DropdownMenu(
        field: field,
        entries: ThunesDropdown.entries(ThunesDropdownSourceOfFunds.values),
      ),
      // china union pay card number
      ThunesKey.cardNumber => Consumer(
        builder: (context, ref, _) {
          final cardNumber = ref
              .watch(debounceProvider(ref.watch(field.inputTextProvider)))
              .value;
          final forceErrorText = ref
              .watch(
                thunesChinaUnionPayCardNumberForceErrorTextProvider(cardNumber),
              )
              .value;
          return _TextInput(
            field: field,
            forceErrorText: forceErrorText,
            desensitizer: (text) => text?.desensitizedThunesCreditCardNumber,
          );
        },
      ),
      // china resident id number
      ThunesKey.code =>
        isChinaUnionPay
            ? const SizedBox.shrink()
            : _TextInput(
                field: field,
                validator: selectedCountryCode == 'CHN'
                    ? chinaResidentIdNumberValidator
                    : null,
                desensitizer: (text) => text?.desensitizedThunesIdNumber,
              ),
      ThunesKey.idNumber => Consumer(
        builder: (context, ref, _) {
          final validator = ref
              .watch(thunesIdNumberFieldValidatorProvider(type))
              .value;
          return _TextInput(
            field: field,
            validator: validator,
            desensitizer: (text) => text?.desensitizedThunesIdNumber,
          );
        },
      ),
      ThunesKey.bankAccountNumber => _TextInput(
        field: field,
        desensitizer: (text) => text?.desensitizedThunesBankAccountNumber,
      ),
      ThunesKey.email => _TextInput(
        field: field,
        validator: emailValidator,
        desensitizer: (text) => text?.desensitizedEmail,
      ),
      ThunesKey.lastname ||
      ThunesKey.firstname ||
      ThunesKey.middlename ||
      ThunesKey.lastname2 => _TextInput(
        field: field,
        validator: thunesPersonNameValidator,
        desensitizer: (text) => text?.desensitizedThunesPersonName,
        textCapitalization: TextCapitalization.characters,
      ),
      ThunesKey.nativename => _TextInput(
        field: field,
        desensitizer: (text) => text?.desensitizedThunesPersonName,
      ),
      ThunesKey.city || ThunesKey.address => _TextInput(
        field: field,
        validator: thunesAddressValidator,
      ),
      _ => _TextInput(field: field),
    };
  }
}

class _FieldListSelection extends ConsumerStatefulWidget {
  final ThunesFieldType type;
  final List<List<ThunesField>> fieldsList;

  const _FieldListSelection({required this.type, required this.fieldsList});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _FieldListSelectionState();

  List<DropdownMenuEntry<int>> get entries => fieldsList
      .mapIndexed(
        (i, fields) => DropdownMenuEntry(
          value: i,
          label: fields.map((field) => field.localizedKeyName).join(' + '),
        ),
      )
      .toList();
}

class _FieldListSelectionState extends ConsumerState<_FieldListSelection> {
  final _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final index = ref.watch(_selectedIndexOfFieldsListProvider);
    final selectedEntry = widget.entries.firstWhereOrNull(
      (e) => e.value == index,
    );
    _controller.text = selectedEntry?.label ?? '';
    return _Box(
      title: t.thunes.selectRequiredFields,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return DropdownMenu<int>(
            controller: _controller,
            width: constraints.maxWidth,
            inputDecorationTheme: const InputDecorationTheme(
              contentPadding: EdgeInsets.only(left: 12),
            ),
            dropdownMenuEntries: widget.entries,
            onSelected: (value) {
              ref.read(_selectedIndexOfFieldsListProvider.notifier).set(value!);
            },
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  NullableValueProvider<int> get _selectedIndexOfFieldsListProvider =>
      ThunesField.selectedIndexOfFieldsListProvider(widget.type);
}

class _TextInput extends ConsumerWidget {
  final ThunesField field;
  final Validator? validator;
  final String? forceErrorText;
  final Desensitizer? desensitizer;
  final TextCapitalization? textCapitalization;

  const _TextInput({
    required this.field,
    this.validator,
    this.forceErrorText,
    this.desensitizer,
    this.textCapitalization,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final withdrawWayId = ref.watch(thunesSelectedWithdrawWayIdProvider);
    final isChinaUnionPay = withdrawWayId == chinaUnionPayWithdrawWayId;
    final isIdNumberField = field.key == ThunesKey.idNumber;
    return _Box(
      title: isChinaUnionPay && isIdNumberField
          ? t.thunes.sender.code
          : field.localizedKeyName,
      child: TextFieldInput(
        inputProvider: field.inputTextProvider,
        resetProvider: field.resetInputProvider,
        desensitizer: desensitizer,
        desensitizedTextCover: (text) => _DesensitizedTextCover(text),
        hintText: field.hint,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        validator: validator ?? notEmptyValidator,
        forceErrorText: forceErrorText,
        keyboardType: field.keyboardType,
        textCapitalization: textCapitalization,
        inputFormatters: [LengthLimitingTextInputFormatter(field.maxLength)],
      ),
    );
  }
}

class _PhoneNumberField extends ConsumerWidget {
  final ThunesField field;

  const _PhoneNumberField(this.field, {super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final countryDialCode = ref.watch(_countryDialCodeProvider);
    return _Box(
      title: field.localizedKeyName,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: PhoneNumberInput(
              key: key,
              countryDialCodeProvider: _countryDialCodeProvider,
              phoneNumberInputProvider: field.inputTextProvider,
              phoneNumberResetProvider: field.resetInputProvider,
              initialCountryDialCode: '86',
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: phoneNumberValidator,
              desensitizer: (text) => text?.desensitizedPhoneNumber,
              desensitizedTextCover: (text) => _DesensitizedTextCover(text),
              onSelectCountryCode: () async {
                final country = await showCountryPicker(
                  context: context,
                  selectedCountry: countryDialCode,
                );
                if (country != null) {
                  ref.read(_countryDialCodeProvider.notifier).set(country.code);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  NullableValueProvider<String> get _countryDialCodeProvider =>
      field.selectedValueProvider;
}

class _DateField extends ConsumerStatefulWidget {
  final ThunesField field;

  const _DateField(this.field);

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _DateFieldState();
}

class _DateFieldState extends ConsumerState<_DateField> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final provider = widget.field.selectedValueProvider;
    final dateString = ref.watch(provider);
    final date = dateString != null ? DateTime.tryParse(dateString) : null;
    return FormField(
      initialValue: dateString,
      validator: nonNullValidator,
      builder: (FormFieldState fieldState) => Consumer(
        builder: (context, ref, _) {
          ref.listen(provider, (_, newValue) {
            fieldState
              ..reset()
              ..didChange(newValue);
          });
          return _Box(
            title: widget.field.localizedKeyName,
            child: Column(
              children: [
                CupertinoButton(
                  onPressed: () async {
                    final date = await showAppSheet(
                      context,
                      builder: (_) => const SelectDateSheet(),
                    );
                    if (date != null) {
                      ref.read(provider.notifier).set(date?.toIso8601String());
                    }
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        date?.yyyyMMdd ?? t.thunes.hint.select,
                        style: TextStyle(
                          color: dateString != null
                              ? Colors.black
                              : AppColors.greyBB,
                          fontSize: 15,
                        ),
                      ),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                ),
                if (fieldState.hasError) _ErrorText(fieldState.errorText!),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CountryField extends ConsumerStatefulWidget {
  final ThunesField field;

  const _CountryField(this.field);

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _CountryFieldState();
}

class _CountryFieldState extends ConsumerState<_CountryField> {
  @override
  Widget build(BuildContext context) {
    final provider = widget.field.selectedValueProvider;
    final countryCode = ref.watch(provider);
    final country = ref
        .watch(thunesCountryProvider(countryCode: countryCode))
        .value;
    return FormField(
      initialValue: countryCode,
      validator: nonNullValidator,
      builder: (FormFieldState fieldState) => Consumer(
        builder: (context, ref, _) {
          ref.listen(provider, (_, newValue) {
            fieldState
              ..reset()
              ..didChange(newValue);
          });
          return _Box(
            title: widget.field.localizedKeyName,
            child: Column(
              children: [
                CupertinoButton(
                  onPressed: () async {
                    final newCountry = await showThunesCountryPicker(
                      context: context,
                      selectedCountry: country?.countryCode,
                    );
                    if (newCountry != null) {
                      ref.read(provider.notifier).set(newCountry.countryCode);
                    }
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        country?.name ?? t.thunes.hint.select,
                        style: TextStyle(
                          color: country != null
                              ? Colors.black
                              : AppColors.greyBB,
                          fontSize: 15,
                        ),
                      ),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                ),
                if (fieldState.hasError) _ErrorText(fieldState.errorText!),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DropdownMenu extends ConsumerStatefulWidget {
  final ThunesField field;
  final List<DropdownMenuEntry<String>> entries;

  const _DropdownMenu({required this.field, required this.entries});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _DropdownMenuState();
}

class _DropdownMenuState extends ConsumerState<_DropdownMenu> {
  final _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final provider = widget.field.selectedValueProvider;
    final selectedValue = ref.watch(provider);
    final selectedEntry = widget.entries.firstWhereOrNull(
      (e) => e.value == selectedValue,
    );
    _controller.text = selectedEntry?.label ?? '';
    return FormField(
      initialValue: selectedValue,
      validator: nonNullValidator,
      builder: (FormFieldState fieldState) => Consumer(
        builder: (context, ref, _) {
          ref.listen(provider, (_, newValue) {
            fieldState
              ..reset()
              ..didChange(newValue);
          });
          return _Box(
            title: widget.field.localizedKeyName,
            child: Column(
              children: [
                LayoutBuilder(
                  builder: (context, constraints) {
                    return DropdownMenu<String>(
                      controller: _controller,
                      width: constraints.maxWidth,
                      menuHeight: 500,
                      hintText: t.thunes.hint.select,
                      inputDecorationTheme: const InputDecorationTheme(
                        contentPadding: EdgeInsets.only(left: 12),
                      ),
                      dropdownMenuEntries: widget.entries,
                      onSelected: (value) =>
                          ref.read(provider.notifier).set(value),
                    );
                  },
                ),
                if (fieldState.hasError) _ErrorText(fieldState.errorText!),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class _Box extends StatelessWidget {
  final String title;
  final Widget child;
  const _Box({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return BoxWrapper(
      label: Text(title, style: const TextStyle(color: AppColors.grey77)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      borderRadius: 12,
      borderColor: AppColors.grey77,
      backgroundColor: Colors.white,
      child: child,
    );
  }
}

class _DesensitizedTextCover extends StatelessWidget {
  final String desensitizedText;

  const _DesensitizedTextCover(this.desensitizedText);

  @override
  Widget build(BuildContext context) => Positioned(
    left: 4,
    right: 48, // clear button
    top: MediaQuery.of(context).textScaler.scale(14) / 2, // title on box
    height: MediaQuery.of(context).textScaler.scale(14) + 20,
    child: IgnorePointer(
      child: Container(
        padding: const EdgeInsets.all(8),
        color: Colors.white,
        child: Text(desensitizedText),
      ),
    ),
  );
}

class _ErrorText extends StatelessWidget {
  final String errorText;
  const _ErrorText(this.errorText);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Text(
            errorText,
            style: const TextStyle(color: AppColors.error, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Container(color: AppColors.lightPrimary, height: 10);
  }
}
