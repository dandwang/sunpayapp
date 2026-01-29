import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../common/extensions/string.dart';
import '../common/providers/debounce.dart';
import '../common/providers/values.dart';
import '../extensions/date_time.dart';
import '../i18n/strings.g.dart';
import '../models/thunes/client.dart';
import '../models/thunes/dropdowns.dart';
import '../models/thunes/fields.dart';
import '../models/thunes/keys.dart';
import '../models/thunes/triple.dart';
import '../utils/constants.dart';
import '../utils/validators.dart';
import 'apis.dart';

part 'thunes.g.dart';

enum ThunesValueType {
  selectedCurrencyCode,
  selectedCountryCode,
  selectedWithdrawWayId,
  saveToRecentContacts,
  selectedContact,
  withdrawAmount;

  String get id => '$runtimeType.$name';
}

// selected currency code
final thunesSelectedCurrencyCodeProvider = nullableValueProvider<String>(
  ThunesValueType.selectedCurrencyCode.id,
);
// selected country code
final thunesSelectedCountryCodeProvider = nullableValueProvider<String>(
  ThunesValueType.selectedCountryCode.id,
);
// selected withdraw way id
final thunesSelectedWithdrawWayIdProvider = nullableValueProvider<String>(
  ThunesValueType.selectedWithdrawWayId.id,
);
// whether or not save as recent contacts
final thunesSaveToContactsProvider = valueProvider<bool>(
  ThunesValueType.saveToRecentContacts.id,
  initialValue: true,
);
// withdraw amount
final thunesWithdrawAmountProvider = valueProvider<String>(
  ThunesValueType.withdrawAmount.id,
  initialValue: '',
);
// selected contact from contact list
final thunesSelectedContactProvider = nullableValueProvider<ThunesContact>(
  ThunesValueType.selectedContact.id,
);

@riverpod
Future<String> thunesBalance(Ref ref) async {
  final balance = await ref.watch(
    apiGetBalanceProvider(thunesFiatCurrencyCode).future,
  );
  return balance;
}

@riverpod
Future<List<ThunesCurrencyConfig>> thunesConfig(Ref ref) async {
  final currencyConfigs = await ref.watch(
    apiThunesGetCurrencyConfigListProvider.future,
  );
  return currencyConfigs;
}

@riverpod
Future<ThunesCurrencyConfig?> thunesSelectedCurrencyConfig(Ref ref) async {
  final currencyCode = ref.watch(thunesSelectedCurrencyCodeProvider);
  if (currencyCode == null) return null;

  final currencyConfigs = await ref.watch(thunesConfigProvider.future);
  for (final config in currencyConfigs) {
    if (config.currencyCode == currencyCode) {
      return config;
    }
  }
  return null;
}

@riverpod
Future<ThunesCountryConfig?> thunesSelectedCountryConfig(Ref ref) async {
  final countryCode = ref.watch(thunesSelectedCountryCodeProvider);
  if (countryCode == null) return null;

  final currencyConfig = await ref.watch(
    thunesSelectedCurrencyConfigProvider.future,
  );
  if (currencyConfig == null) return null;
  for (final config in currencyConfig.countries) {
    if (config.countryCode == countryCode) {
      return config;
    }
  }
  return null;
}

@riverpod
Future<ThunesWithdrawConfig?> thunesSelectedWithdrawConfig(Ref ref) async {
  final withdrawWayId = ref.watch(thunesSelectedWithdrawWayIdProvider);
  if (withdrawWayId == null) return null;

  final countryConfig = await ref.watch(
    thunesSelectedCountryConfigProvider.future,
  );
  if (countryConfig == null) return null;

  for (final withdrawWay in countryConfig.withdrawWays) {
    if (withdrawWay.withdrawWayId == withdrawWayId) {
      return withdrawWay.detail;
    }
  }
  return null;
}

@riverpod
List<ThunesField> thunesSelectedFieldList(Ref ref, ThunesFieldType type) {
  final config = ref.watch(thunesSelectedWithdrawConfigProvider).value;
  final fieldsList = config?.fieldsList(type: type) ?? [];
  if (fieldsList.isEmpty) return [];
  final hasExtraSelection = fieldsList.length > 1;
  if (!hasExtraSelection) return fieldsList.first;
  final index = ref.watch(ThunesField.selectedIndexOfFieldsListProvider(type));
  return index == null ? [] : fieldsList[index];
}

@riverpod
Future<ThunesCountry?> thunesCountry(Ref ref, {String? countryCode}) async {
  if (countryCode == null) return null;
  final countries = await ref.watch(apiThunesGetCountryListProvider.future);
  for (final country in countries) {
    if (country.countryCode == countryCode) {
      return country;
    }
  }
  return null;
}

@riverpod
Future<ThunesSavedSender?> thunesSavedSender(Ref ref) async {
  final withdrawWayId = ref.watch(thunesSelectedWithdrawWayIdProvider);
  if (withdrawWayId == null) return null;
  final savedSender = await ref.watch(
    apiThunesGetSavedSenderProvider(withdrawWayId: withdrawWayId).future,
  );
  return savedSender;
}

@riverpod
Future<ThunesRate?> thunesRate(Ref ref) async {
  final withdraw = await ref.watch(thunesSelectedWithdrawConfigProvider.future);
  if (withdraw == null) return null;
  final rate = await ref.watch(
    apiThunesGetRateProvider(
      currencyCode: withdraw.currencyCode,
      detailConfigCode: withdraw.detailConfigCode,
      withdrawWayId: withdraw.withdrawWayId,
    ).future,
  );
  return rate;
}

@riverpod
Future<ThunesFee?> thunesFee(Ref ref) async {
  final withdrawAmount = ref
      .watch(debounceProvider(ref.watch(thunesWithdrawAmountProvider)))
      .value;
  if (withdrawAmount == null || withdrawAmount.isEmpty) return null;
  final withdraw = await ref.watch(thunesSelectedWithdrawConfigProvider.future);
  if (withdraw == null) return null;
  final rate = await ref.watch(thunesRateProvider.future);
  if (rate == null) return null;
  final fee = await ref.watch(
    apiThunesGetFeeProvider(
      calculateRate: rate.calculateRate,
      detailConfigCode: withdraw.detailConfigCode,
      withdrawAmount: withdrawAmount,
    ).future,
  );
  return fee;
}

@riverpod
Map<String, String> thunesEditingFieldInfo(Ref ref, ThunesFieldType type) {
  final notifier = ref.read(thunesUtilsProvider.notifier);
  final fields = ref.watch(thunesSelectedFieldListProvider(type));
  return {
    for (final field in fields)
      field.key.underlyingValue: notifier.readField(field)!,
  };
}

@riverpod
ThunesCredit thunesEditingCredit(Ref ref) {
  final map = ref.watch(thunesEditingFieldInfoProvider(ThunesFieldType.credit));
  return ThunesCredit.fromJson(map);
}

@riverpod
ThunesBeneficiary thunesEditingBeneficiary(Ref ref) {
  final map = ref.watch(
    thunesEditingFieldInfoProvider(ThunesFieldType.beneficiary),
  );
  return ThunesBeneficiary.fromJson(map);
}

@riverpod
ThunesSender thunesEditingSender(Ref ref) {
  final map = ref.watch(thunesEditingFieldInfoProvider(ThunesFieldType.sender));
  return ThunesSender.fromJson(map);
}

@riverpod
class ThunesUtils extends _$ThunesUtils {
  @override
  void build() {}

  String? preferredCurrencyCode(List<ThunesCurrencyConfig> currencyConfigs) {
    const chinaCurrencyCode = 'CNY';
    final config = currencyConfigs.firstWhereOrNull(
      (e) => e.currencyCode == chinaCurrencyCode,
    );
    if (config != null) {
      return chinaCurrencyCode;
    }
    return currencyConfigs.firstOrNull?.currencyCode;
  }

  String? preferredCountryCode(ThunesCurrencyConfig currencyConfig) {
    const chinaCountryCode = 'CHN';
    final countryConfig = currencyConfig.countries.firstWhereOrNull(
      (e) => e.countryCode == chinaCountryCode,
    );
    if (countryConfig != null) {
      return chinaCountryCode;
    }
    return currencyConfig.countries.firstOrNull?.countryCode;
  }

  String? preferredWithdrawWayId(ThunesCountryConfig countryConfig) {
    const chinaUnionPayWithdrawWayId = isEnvProd ? '2136' : '2067';
    final withdrawWayConfig = countryConfig.withdrawWays.firstWhereOrNull(
      (e) => e.withdrawWayId == chinaUnionPayWithdrawWayId,
    );
    if (withdrawWayConfig != null) {
      return chinaUnionPayWithdrawWayId;
    }
    return countryConfig.withdrawWays.firstOrNull?.withdrawWayId;
  }

  int? findIndexOfFieldsList(
    ThunesFieldType type,
    Set<ThunesField> targetFields,
  ) {
    final config = ref.read(thunesSelectedWithdrawConfigProvider).value;
    if (config == null) return null;
    final fieldsList = config.fieldsList(type: type);
    final setList = fieldsList.map((e) => e.toSet()).toList();
    for (final (index, fields) in setList.indexed) {
      // find the corresponding fields in the fields list
      if (setEquals(fields, targetFields)) return index;
    }
    return null;
  }

  void setAllFields(ThunesFieldType type, Map<String, dynamic> map) {
    final fields = <ThunesField>{};
    for (final e in map.entries) {
      final field = ThunesField.fromType(type: type, underlyingValue: e.key);
      fields.add(field);
      setField(field, e.value);
    }
    // setting fields may not equal to the selected fields
    // we should switch to the correct index of fields list
    final index = findIndexOfFieldsList(type, fields);
    if (index != null) {
      final provider = ThunesField.selectedIndexOfFieldsListProvider(type);
      ref.read(provider.notifier).set(index);
    }
  }

  void resetAllFields(ThunesFieldType type) {
    final map = switch (type) {
      ThunesFieldType.credit => const ThunesCredit().toJson(),
      ThunesFieldType.beneficiary => const ThunesBeneficiary().toJson(),
      ThunesFieldType.sender => const ThunesSender().toJson(),
    };
    for (final e in map.entries) {
      final field = ThunesField.fromType(type: type, underlyingValue: e.key);
      setField(field, null);
    }
  }

  /// read the field value from the corresponding triple providers
  String? readField(ThunesField field) => switch (field.key) {
    ThunesKey.msisdn => _readFullPhoneNumber(field),
    ThunesKey.dateOfBirth ||
    ThunesKey.idDeliveryDate ||
    ThunesKey.idExpirationDate => _readDate(field),
    ThunesKey.idType ||
    ThunesKey.countryIsoCode ||
    ThunesKey.idCountryIsoCode ||
    ThunesKey.countryOfBirthIsoCode ||
    ThunesKey.nationalityCountryIsoCode ||
    ThunesKey.beneficiaryRelationship ||
    ThunesKey.sourceOfFunds ||
    ThunesKey.accountType ||
    ThunesKey.gender => _readSelectedValue(field),
    _ => _readInputTextValue(field),
  };

  /// set the field value to the corresponding triple providers
  void setField(ThunesField field, String? value) {
    switch (field.key) {
      case ThunesKey.msisdn:
        _setFullPhoneNumber(field, value);
      case ThunesKey.idType:
      case ThunesKey.dateOfBirth:
      case ThunesKey.idDeliveryDate:
      case ThunesKey.idExpirationDate:
      case ThunesKey.countryIsoCode:
      case ThunesKey.idCountryIsoCode:
      case ThunesKey.countryOfBirthIsoCode:
      case ThunesKey.nationalityCountryIsoCode:
      case ThunesKey.beneficiaryRelationship:
      case ThunesKey.sourceOfFunds:
      case ThunesKey.accountType:
      case ThunesKey.gender:
        _setSelectedValue(field, value);
      default:
        _setInputTextValue(field, value);
    }
  }

  String? _readFullPhoneNumber(ThunesField field) {
    final countryDialCode = ref.read(field.selectedValueProvider) ?? '';
    final phoneNumber = ref.read(field.inputTextProvider);
    if (countryDialCode.isEmpty && phoneNumber.isEmpty) return '';
    final countryDialCodeWithoutPlus = countryDialCode.trimStart('+');
    return '+$countryDialCodeWithoutPlus $phoneNumber';
  }

  String? _readDate(ThunesField field) =>
      ref.read(field.selectedValueProvider)?.toThunesDate();

  String? _readSelectedValue(ThunesField field) =>
      ref.read(field.selectedValueProvider);
  String? _readInputTextValue(ThunesField field) =>
      ref.read(field.inputTextProvider);

  void _setFullPhoneNumber(ThunesField field, String? fullPhoneNumber) {
    if (fullPhoneNumber == null) {
      ref.read(field.selectedValueProvider.notifier).set(null);
      ref.read(field.resetInputProvider.notifier).set('');
    } else {
      final (countryDialCode, phoneNumber) =
          fullPhoneNumber.extractCountryDialCodeAndPhoneNumber;
      ref.read(field.selectedValueProvider.notifier).set(countryDialCode);
      ref.read(field.resetInputProvider.notifier).set(phoneNumber ?? '');
    }
  }

  void _setSelectedValue(ThunesField field, String? fieldValue) {
    ref.read(field.selectedValueProvider.notifier).set(fieldValue);
  }

  void _setInputTextValue(ThunesField field, String? fieldValue) {
    ref.read(field.resetInputProvider.notifier).set(fieldValue ?? '');
  }
}

@riverpod
Future<String?> thunesChinaUnionPayCardNumberForceErrorText(
  Ref ref,
  String? cardNumber,
) async {
  final hasCardNumber = cardNumber?.isNotEmpty ?? false;
  final valid = hasCardNumber
      ? ref
                .watch(
                  apiThunesCheckCreditCardNumberProvider(
                    creditCardNumber: cardNumber!,
                  ),
                )
                .value ??
            true
      : true;
  return valid ? null : t.error.input.invalidCreditCardNumber;
}

@riverpod
Future<Validator?> thunesIdNumberFieldValidator(
  Ref ref,
  ThunesFieldType type,
) async {
  final countryCode = ref.watch(thunesSelectedCountryCodeProvider);
  if (countryCode == null || countryCode != ThunesCountry.china.countryCode) {
    return null;
  }
  final idTypeField = switch (type) {
    ThunesFieldType.beneficiary => const ThunesBeneficiaryField(
      ThunesKey.idType,
    ),
    ThunesFieldType.sender => const ThunesSenderField(ThunesKey.idType),
    _ => null,
  };
  if (idTypeField == null) return null;
  final value = ref.watch(idTypeField.selectedValueProvider);
  return value == ThunesDropdownIdType.nationalId.underlyingValue
      ? chinaResidentIdNumberValidator
      : null;
}

extension on String {
  String toThunesDate() {
    final date = DateTime.tryParse(this);
    if (date == null) return '';
    return date.yyyyMMdd;
  }
}
