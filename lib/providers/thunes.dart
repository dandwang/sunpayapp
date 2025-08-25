import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../extensions/map.dart';
import '../models/thunes.dart';
import 'apis.dart';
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
// first name
final thunesPayerFirstNameProvider = inputProvider(
  InputClan.thunesPayerFirstName,
);
final thunesPayerFirstNameResetProvider = stringValueProvider(
  StringValueClan.thunesPayerFirstNameReset,
);
// last name
final thunesPayerLastNameProvider = inputProvider(
  InputClan.thunesPayerLastName,
);
final thunesPayerLastNameResetProvider = stringValueProvider(
  StringValueClan.thunesPayerLastNameReset,
);
// city
final thunesPayerCityProvider = inputProvider(InputClan.thunesPayerCity);
final thunesPayerCityResetProvider = stringValueProvider(
  StringValueClan.thunesPayerCityReset,
);
// address
final thunesPayerAddressProvider = inputProvider(InputClan.thunesPayerAddress);
final thunesPayerAddressResetProvider = stringValueProvider(
  StringValueClan.thunesPayerAddressReset,
);
// id card number
final thunesPayerIdCardNumberProvider = inputProvider(
  InputClan.thunesPayerIdCardNumber,
);
final thunesPayerIdCardNumberResetProvider = stringValueProvider(
  StringValueClan.thunesPayerIdCardNumberReset,
);
// nationality
final thunesPayerNationalityCodeProvider = stringValueProvider(
  StringValueClan.thunesPayerNationalityCode,
);
// birthday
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
final thunesSelectedPayeeProvider = anyObjectProvider(
  ObjectClan.selectedThunesPayee,
);

@riverpod
Future<String> thunesBalance(Ref ref) async {
  final balance = await ref.watch(
    apiGetBalanceProvider(thunesFiatCurrencyCode).future,
  );
  return balance;
}

@riverpod
Future<ThunesCurrencyConfig?> thunesCurrencyConfig(Ref ref) async {
  final currencyCode = ref.watch(thunesSelectedCurrencyCodeProvider);
  if (currencyCode.isEmpty) return null;
  final currencies = await ref.watch(
    apiThunesGetCurrencyConfigListProvider.future,
  );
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
  final currencies = await ref.watch(
    apiThunesGetCurrencyConfigListProvider.future,
  );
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
Future<ThunesPayer?> thunesPayer(Ref ref) async {
  final withdrawWayId = ref.watch(thunesSelectedWithdrawWayIdProvider);
  if (withdrawWayId.isEmpty) return null;
  final payer = await ref.watch(
    apiThunesGetPayerProvider(withdrawWayId: withdrawWayId).future,
  );
  return payer;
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

@riverpod
Future<ThunesLanguageCountry?> thunesPayerNationality(Ref ref) async {
  final countryCode = ref.watch(thunesPayerNationalityCodeProvider);
  if (countryCode.isEmpty) return null;
  final countries = await ref.watch(
    apiThunesGetCountryListProvider.future,
  );
  for (final country in countries) {
    if (country.code == countryCode) {
      return country;
    }
  }
  return null;
}

@riverpod
Future<ThunesLanguageCountry?> thunesSelectedCountry(Ref ref) async {
  final countryCode = ref.watch(thunesSelectedCountryCodeProvider);
  if (countryCode.isEmpty) return null;
  final countries = await ref.watch(
    apiThunesGetCountryListProvider.future,
  );
  for (final country in countries) {
    if (country.code == countryCode) {
      return country;
    }
  }
  return null;
}

@riverpod
Future<bool> thunesPayeeCreditCardNumberValid(Ref ref) async {
  final creditCardNumber = ref.watch(thunesPayeeCreditCardNumberProvider);
  if (creditCardNumber.isEmpty) return true;
  final valid = await ref.watch(
      apiThunesCheckCreditCardNumberProvider(creditCardNumber: creditCardNumber)
          .future);
  return valid;
}

@riverpod
Map thunesCreditInfo(Ref ref) {
  final creditCardNumber = ref.watch(thunesPayeeCreditCardNumberProvider);
  return makeThunesCreditInfo(creditCardNumber: creditCardNumber);
}

@riverpod
Map thunesPayeeInfo(Ref ref) {
  final firstName = ref.watch(thunesPayeeFirstNameProvider);
  final lastName = ref.watch(thunesPayeeLastNameProvider);
  final idCardNumber = ref.watch(thunesPayeeIdCardNumberProvider);
  return makeThunesPayeeInfo(
    firstName: firstName,
    lastName: lastName,
    idType: ThunesIdType.NATIONAL_ID.name,
    idCardNumber: idCardNumber,
  );
}

@riverpod
Map thunesPayerInfo(Ref ref) {
  final firstName = ref.watch(thunesPayerFirstNameProvider);
  final lastName = ref.watch(thunesPayerLastNameProvider);
  final idCardNumber = ref.watch(thunesPayerIdCardNumberProvider);
  final countryCode = ref.watch(thunesPayerNationalityCodeProvider);
  final city = ref.watch(thunesPayerCityProvider);
  final address = ref.watch(thunesPayerAddressProvider);
  final birthday = ref.watch(thunesPayerBirthdayProvider)!;
  return makeThunesPayerInfo(
    firstName: firstName,
    lastName: lastName,
    idType: ThunesIdType.NATIONAL_ID.name,
    idCardNumber: idCardNumber,
    country: countryCode,
    countryOfBirth: countryCode,
    nationality: countryCode,
    city: city,
    address: address,
    dateOfBirth: birthday,
  );
}
