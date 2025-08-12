import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../extensions/date_time.dart';
import '../models/thunes.dart';
import 'apis.dart';
import 'countries.dart';
import 'date_times.dart';
import 'values.dart';

part 'thunes.g.dart';

// PAYEE
// first name
final thunesPayeeFirstNameProvider = inputProvider(
  InputClan.thunesPayeeFirstName,
);
final thunesPayeeFirstNameResetProvider = stringValueProvider(
  StringValueClan.thunesPayeeFirstNameReset,
);
// last name
final thunesPayeeLastNameProvider = inputProvider(
  InputClan.thunesPayeeLastName,
);
final thunesPayeeLastNameResetProvider = stringValueProvider(
  StringValueClan.thunesPayeeLastNameReset,
);
// id card number
final thunesPayeeIdCardNumberProvider = inputProvider(
  InputClan.thunesPayeeIdCardNumber,
);
final thunesPayeeIdCardNumberResetProvider = stringValueProvider(
  StringValueClan.thunesPayeeIdCardNumberReset,
);
// credit card number
final thunesPayeeCreditCardNumberProvider = inputProvider(
  InputClan.thunesPayeeCreditCardNumber,
);
final thunesPayeeCreditCardNumberResetProvider = stringValueProvider(
  StringValueClan.thunesPayeeCreditCardNumberReset,
);
// PAYER
final thunesPayerFirstNameProvider = inputProvider(
  InputClan.thunesPayerFirstName,
);
final thunesPayerLastNameProvider = inputProvider(
  InputClan.thunesPayerLastName,
);
final thunesPayerCityProvider = inputProvider(InputClan.thunesPayerCity);
final thunesPayerAddressProvider = inputProvider(InputClan.thunesPayerAddress);
final thunesPayerIdCardNumberProvider = inputProvider(
  InputClan.thunesPayerIdCardNumber,
);
final thunesPayerNationalityProvider = thunesLanguageCountryProvider(
  ThunesLanguageCountryClan.nationality,
);
final thunesWithdrawCountryProvider = thunesLanguageCountryProvider(
  ThunesLanguageCountryClan.withdraw,
);
final thunesPayerBirthdayProvider = appDateTimeProvider(
  DateTimeClan.thunesPayerBirthday,
);
// GENERAL
final thunesSaveToRecentContactsProvider = boolValueProvider(
  BoolValueClan.thunesSaveToRecentContacts,
);
final thunesWithdrawAmountProvider = inputProvider(
  InputClan.thunesWithdrawAmount,
);
final thunesSelectedCurrencyCodeProvider = stringValueProvider(
  StringValueClan.thunesSelectedCurrencyCode,
);
final thunesSelectedCountryCodeProvider = stringValueProvider(
  StringValueClan.thunesSelectedCountryCode,
);
final thunesSelectedWithdrawWayIdProvider = stringValueProvider(
  StringValueClan.thunesSelectedWithdrawWayId,
);

@riverpod
Future<String?> thunesBalance(Ref ref) async {
  final balance = await ref.watch(
    apiGetBalanceProvider(thunesFiatCurrencyCode).future,
  );
  return balance;
}

@riverpod
Future<ThunesCurrencyConfig?> thunesCurrencyConfig(Ref ref) async {
  final currencyCode = ref.watch(thunesSelectedCurrencyCodeProvider);
  if (currencyCode.isEmpty) return null;
  final currencies = await ref.watch(apiGetThunesCurrencyConfigListProvider.future);
  for (final currency in currencies) {
    if (currency.currencyCode == currencyCode) {
      return currency;
    }
  }
  return null;
}

@riverpod
Future<ThunesWithdrawConfig?> thunesWithdrawConfig(Ref ref) async {
  final currencyCode = ref.watch(thunesSelectedCurrencyCodeProvider);
  if (currencyCode.isEmpty) return null;
  final countryCode = ref.watch(thunesSelectedCountryCodeProvider);
  if (countryCode.isEmpty) return null;
  final withdrawWayId = ref.watch(thunesSelectedWithdrawWayIdProvider);
  if (withdrawWayId.isEmpty) return null;
  final currencies = await ref.watch(apiGetThunesCurrencyConfigListProvider.future);
  for (final currency in currencies) {
    if (currency.currencyCode == currencyCode) {
      for (final country in currency.enableCountryList) {
        if (country.countryCode == countryCode) {
          for (final withdrawWay in country.enableTypeList) {
            if (withdrawWay.withdrawWayId == withdrawWayId) {
              return withdrawWay.detail;
            }
          }
        }
      }
    }
  }
  return null;
}

@riverpod
Future<ThunesRate?> thunesRate(Ref ref) async {
  final withdraw = await ref.watch(thunesWithdrawConfigProvider.future);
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
  final withdrawAmount = ref.watch(thunesWithdrawAmountProvider);
  if (withdrawAmount.isEmpty) return null;
  final withdraw = await ref.watch(thunesWithdrawConfigProvider.future);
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

Map makeCreditInfo(WidgetRef ref) {
  final payeeCreditCardNumber = ref.read(thunesPayeeCreditCardNumberProvider);
  return {'card_number': payeeCreditCardNumber};
}

Map makePayeeInfo(WidgetRef ref) {
  final payeeFirstName = ref.read(thunesPayeeFirstNameProvider);
  final payeeLastName = ref.read(thunesPayeeLastNameProvider);
  final payeeIdCardNumber = ref.read(thunesPayeeIdCardNumberProvider);
  return {
    'firstname': payeeFirstName,
    'lastname': payeeLastName,
    'id_type': 'NATIONAL_ID',
    'id_number': payeeIdCardNumber,
  };
}

Map makePayerInfo(WidgetRef ref) {
  final payerFirstName = ref.read(thunesPayerFirstNameProvider);
  final payerLastName = ref.read(thunesPayerLastNameProvider);
  final payerIdCardNumber = ref.read(thunesPayerIdCardNumberProvider);
  final payerCity = ref.read(thunesPayerCityProvider);
  final payerAddress = ref.read(thunesPayerAddressProvider);
  final countryCode = ref.read(thunesPayerNationalityProvider)!.code;
  final birthday = ref.read(thunesPayerBirthdayProvider)!;
  return {
    'lastname': payerLastName,
    'firstname': payerFirstName,
    'code': DateTime.now().microsecondsSinceEpoch.toString(),
    'date_of_birth': birthday.yyyyMMdd,
    'country_of_birth_iso_code': countryCode,
    'nationality_country_iso_code': countryCode,
    'address': payerAddress,
    'city': payerCity,
    'country_iso_code': countryCode,
    'id_type': 'NATIONAL_ID',
    'id_number': payerIdCardNumber,
  };
}
