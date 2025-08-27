import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../extensions/map.dart';
import '../models/thunes.dart';
import 'apis.dart';
import 'date_times.dart';
import 'inputs.dart';
import 'values.dart';

part 'thunes.g.dart';

// PAYEE
// first name
final thunesPayeeFirstNameProvider = textInputProvider(
  TextInputClan.thunesPayeeFirstName,
);
final thunesPayeeFirstNameResetProvider = textResetProvider(
  TextResetClan.thunesPayeeFirstName,
);
// last name
final thunesPayeeLastNameProvider = textInputProvider(
  TextInputClan.thunesPayeeLastName,
);
final thunesPayeeLastNameResetProvider = textResetProvider(
  TextResetClan.thunesPayeeLastName,
);
// id card number
final thunesPayeeIdCardNumberProvider = textInputProvider(
  TextInputClan.thunesPayeeIdCardNumber,
);
final thunesPayeeIdCardNumberResetProvider = textResetProvider(
  TextResetClan.thunesPayeeIdCardNumber,
);
// credit card number
final thunesPayeeCreditCardNumberProvider = textInputProvider(
  TextInputClan.thunesPayeeCreditCardNumber,
);
final thunesPayeeCreditCardNumberResetProvider = textResetProvider(
  TextResetClan.thunesPayeeCreditCardNumber,
);
// PAYER
// first name
final thunesPayerFirstNameProvider = textInputProvider(
  TextInputClan.thunesPayerFirstName,
);
final thunesPayerFirstNameResetProvider = textResetProvider(
  TextResetClan.thunesPayerFirstName,
);
// last name
final thunesPayerLastNameProvider = textInputProvider(
  TextInputClan.thunesPayerLastName,
);
final thunesPayerLastNameResetProvider = textResetProvider(
  TextResetClan.thunesPayerLastName,
);
// city
final thunesPayerCityProvider = textInputProvider(TextInputClan.thunesPayerCity);
final thunesPayerCityResetProvider = textResetProvider(
  TextResetClan.thunesPayerCity,
);
// address
final thunesPayerAddressProvider = textInputProvider(TextInputClan.thunesPayerAddress);
final thunesPayerAddressResetProvider = textResetProvider(
  TextResetClan.thunesPayerAddress,
);
// id card number
final thunesPayerIdCardNumberProvider = textInputProvider(
  TextInputClan.thunesPayerIdCardNumber,
);
final thunesPayerIdCardNumberResetProvider = textResetProvider(
  TextResetClan.thunesPayerIdCardNumber,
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
final thunesWithdrawAmountProvider = textInputProvider(
  TextInputClan.thunesWithdrawAmount,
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
Future<ThunesCountry?> thunesPayerNationality(Ref ref) async {
  final countryCode = ref.watch(thunesPayerNationalityCodeProvider);
  if (countryCode.isEmpty) return null;
  final countries = await ref.watch(
    apiThunesGetCountryListProvider.future,
  );
  for (final country in countries) {
    if (country.countryCode == countryCode) {
      return country;
    }
  }
  return null;
}

@riverpod
Future<ThunesCountry?> thunesSelectedCountry(Ref ref) async {
  final countryCode = ref.watch(thunesSelectedCountryCodeProvider);
  if (countryCode.isEmpty) return null;
  final countries = await ref.watch(
    apiThunesGetCountryListProvider.future,
  );
  for (final country in countries) {
    if (country.countryCode == countryCode) {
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
