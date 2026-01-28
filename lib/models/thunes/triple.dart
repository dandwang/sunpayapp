import 'dart:convert' as convert;

import 'package:freezed_annotation/freezed_annotation.dart';

import '../../common/extensions/string.dart';
import '../../extensions/string.dart';

part 'triple.freezed.dart';
part 'triple.g.dart';

@freezed
abstract class ThunesCredit with _$ThunesCredit {
  const ThunesCredit._();

  const factory ThunesCredit({
    @JsonKey(name: 'msisdn') String? msisdn,
    @JsonKey(name: 'bank_account_number') String? bankAccountNumber,
    @JsonKey(name: 'iban') String? iban,
    @JsonKey(name: 'clabe') String? clabe,
    @JsonKey(name: 'cbu') String? cbu,
    @JsonKey(name: 'cbu_alias') String? cbuAlias,
    @JsonKey(name: 'swift_bic_code') String? swiftBicCode,
    @JsonKey(name: 'bik_code') String? bikCode,
    @JsonKey(name: 'ifs_code') String? ifsCode,
    @JsonKey(name: 'sort_code') String? sortCode,
    @JsonKey(name: 'aba_routing_number') String? abaRoutingNumber,
    @JsonKey(name: 'bsb_number') String? bsbNumber,
    @JsonKey(name: 'branch_number') String? branchNumber,
    @JsonKey(name: 'routing_code') String? routingCode,
    @JsonKey(name: 'entity_tt_id') String? entityTtId,
    @JsonKey(name: 'account_type') String? accountType,
    @JsonKey(name: 'account_number') String? accountNumber,
    @JsonKey(name: 'email') String? email,
    @JsonKey(name: 'card_number') String? cardNumber,
  }) = _ThunesCredit;

  factory ThunesCredit.fromString(String jsonString) {
    final json = convert.jsonDecode(jsonString) as Map<String, dynamic>;
    return ThunesCredit.fromJson(json);
  }

  factory ThunesCredit.fromJson(Map<String, dynamic> json) =>
      _$ThunesCreditFromJson(json);

  String? get recipient =>
      cardNumber ??
      bankAccountNumber ??
      accountNumber ??
      msisdn ??
      email ??
      iban ??
      clabe ??
      cbu ??
      cbuAlias ??
      swiftBicCode ??
      bikCode ??
      ifsCode ??
      sortCode ??
      abaRoutingNumber ??
      bsbNumber ??
      branchNumber ??
      routingCode ??
      entityTtId ??
      accountType;
  String? get desensitizedRecipient =>
      cardNumber?.desensitizedThunesCreditCardNumber ??
      bankAccountNumber?.desensitizedThunesBankAccountNumber ??
      accountNumber?.desensitizedThunesBankAccountNumber ??
      desensitizedPhoneNumber(msisdn) ??
      email?.desensitizedEmail;

  String? desensitizedPhoneNumber(String? fullPhoneNumber) {
    if (fullPhoneNumber == null) return null;
    final (countryDialCode, phoneNumber) =
        fullPhoneNumber.extractCountryDialCodeAndPhoneNumber;
    return '+$countryDialCode ${phoneNumber?.desensitizedPhoneNumber}';
  }
}

@freezed
abstract class ThunesBeneficiary with _$ThunesBeneficiary {
  const ThunesBeneficiary._();

  const factory ThunesBeneficiary({
    @JsonKey(name: 'lastname') String? lastname,
    @JsonKey(name: 'lastname2') String? lastname2,
    @JsonKey(name: 'middlename') String? middlename,
    @JsonKey(name: 'firstname') String? firstname,
    @JsonKey(name: 'nativename') String? nativename,
    @JsonKey(name: 'nationality_country_iso_code')
    String? nationalityCountryIsoCode,
    @JsonKey(name: 'code') String? code,
    @JsonKey(name: 'date_of_birth') String? dateOfBirth,
    @JsonKey(name: 'country_of_birth_iso_code') String? countryOfBirthIsoCode,
    @JsonKey(name: 'gender') String? gender,
    @JsonKey(name: 'address') String? address,
    @JsonKey(name: 'postal_code') String? postalCode,
    @JsonKey(name: 'city') String? city,
    @JsonKey(name: 'country_iso_code') String? countryIsoCode,
    @JsonKey(name: 'msisdn') String? msisdn,
    @JsonKey(name: 'email') String? email,
    @JsonKey(name: 'id_type') String? idType,
    @JsonKey(name: 'id_country_iso_code') String? idCountryIsoCode,
    @JsonKey(name: 'id_number') String? idNumber,
    @JsonKey(name: 'id_delivery_date') String? idDeliveryDate,
    @JsonKey(name: 'id_expiration_date') String? idExpirationDate,
    @JsonKey(name: 'occupation') String? occupation,
    @JsonKey(name: 'bank_account_number') String? bankAccountNumber,
    @JsonKey(name: 'province_state') String? provinceState,
    @JsonKey(name: 'beneficiary_relationship') String? beneficiaryRelationship,
    @JsonKey(name: 'source_of_funds') String? sourceOfFunds,
  }) = _ThunesBeneficiary;

  factory ThunesBeneficiary.fromString(String jsonString) {
    final json = convert.jsonDecode(jsonString) as Map<String, dynamic>;
    return ThunesBeneficiary.fromJson(json);
  }

  factory ThunesBeneficiary.fromJson(Map<String, dynamic> json) =>
      _$ThunesBeneficiaryFromJson(json);

  String get fullName => StringExt.makeFullName(firstname, lastname);
  String get desensitizedFullName => StringExt.makeFullName(
    firstname?.desensitizedThunesPersonName,
    lastname?.desensitizedThunesPersonName,
  );
}

@freezed
abstract class ThunesSender with _$ThunesSender {
  const ThunesSender._();

  const factory ThunesSender({
    @JsonKey(name: 'lastname') String? lastname,
    @JsonKey(name: 'lastname2') String? lastname2,
    @JsonKey(name: 'middlename') String? middlename,
    @JsonKey(name: 'firstname') String? firstname,
    @JsonKey(name: 'nativename') String? nativename,
    @JsonKey(name: 'nationality_country_iso_code')
    String? nationalityCountryIsoCode,
    @JsonKey(name: 'code') String? code,
    @JsonKey(name: 'date_of_birth') String? dateOfBirth,
    @JsonKey(name: 'country_of_birth_iso_code') String? countryOfBirthIsoCode,
    @JsonKey(name: 'gender') String? gender,
    @JsonKey(name: 'address') String? address,
    @JsonKey(name: 'postal_code') String? postalCode,
    @JsonKey(name: 'city') String? city,
    @JsonKey(name: 'country_iso_code') String? countryIsoCode,
    @JsonKey(name: 'msisdn') String? msisdn,
    @JsonKey(name: 'email') String? email,
    @JsonKey(name: 'id_type') String? idType,
    @JsonKey(name: 'id_country_iso_code') String? idCountryIsoCode,
    @JsonKey(name: 'id_number') String? idNumber,
    @JsonKey(name: 'id_delivery_date') String? idDeliveryDate,
    @JsonKey(name: 'id_expiration_date') String? idExpirationDate,
    @JsonKey(name: 'occupation') String? occupation,
    @JsonKey(name: 'bank_account_number') String? bankAccountNumber,
    @JsonKey(name: 'province_state') String? provinceState,
    @JsonKey(name: 'beneficiary_relationship') String? beneficiaryRelationship,
    @JsonKey(name: 'source_of_funds') String? sourceOfFunds,
  }) = _ThunesSender;

  factory ThunesSender.fromString(String jsonString) {
    final json = convert.jsonDecode(jsonString) as Map<String, dynamic>;
    return ThunesSender.fromJson(json);
  }

  factory ThunesSender.fromJson(Map<String, dynamic> json) =>
      _$ThunesSenderFromJson(json);

  String get fullName => StringExt.makeFullName(firstname, lastname);
  String get desensitizedFullName => StringExt.makeFullName(
    firstname?.desensitizedThunesPersonName,
    lastname?.desensitizedThunesPersonName,
  );
}
