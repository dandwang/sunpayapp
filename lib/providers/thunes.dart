import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lanton/extensions/date_time.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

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
final thunesPayerNationalityProvider = thunesCountryProvider(
  ThunesCountryClan.nationality,
);
final thunesPayerBirthdayProvider = appDateTimeProvider(
  DateTimeClan.thunesPayerBirthday,
);
// GENERAL
final thunesSaveToRecentContactsProvider = boolValueProvider(
  BoolValueClan.saveToRecentContacts,
);
final thunesWithdrawAmountProvider = inputProvider(
  InputClan.thunesWithdrawAmount,
);

@riverpod
Future<ThunesCurrency?> thunesCurrency(
  Ref ref, {
  required String currencyCode,
}) async {
  final currencies = await ref.watch(apiGetThunesCurrencyListProvider.future);
  return findThuneCurrency(currencies: currencies, currencyCode: currencyCode);
}

@riverpod
Future<ThunesWithdraw?> thunesWithdraw(
  Ref ref, {
  required ThunesWithdraw match,
}) async {
  final currencies = await ref.watch(apiGetThunesCurrencyListProvider.future);
  return findThuneWithdraw(
    currencies: currencies,
    currencyCode: match.currencyCode,
    countryCode: match.countryCode,
    withdrawWayId: match.withdrawWayId,
  );
}

@riverpod
Future<ThunesRate?> thunesRate(Ref ref, {required ThunesWithdraw match}) async {
  final withdraw = await ref.watch(thunesWithdrawProvider(match: match).future);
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
Future<ThunesFee?> thunesFee(Ref ref, {required ThunesWithdraw match}) async {
  final withdrawAmount = ref.watch(thunesWithdrawAmountProvider);
  if (withdrawAmount.isEmpty) return null;
  final withdraw = await ref.watch(thunesWithdrawProvider(match: match).future);
  if (withdraw == null) return null;
  final rate = await ref.watch(thunesRateProvider(match: match).future);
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
