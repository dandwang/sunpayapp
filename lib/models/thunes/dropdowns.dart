import 'package:flutter/material.dart';

import '../../i18n/strings.g.dart';

abstract class ThunesDropdown {
  String get value;
  String get label;

  static List<DropdownMenuEntry<String>> entries(
    List<ThunesDropdown> values,
  ) => values
      .map((e) => DropdownMenuEntry(value: e.value, label: e.label))
      .toList();
}

enum ThunesDropdownIdType implements ThunesDropdown {
  passport('PASSPORT'),
  nationalId('NATIONAL_ID'),
  drivingLicense('DRIVING_LICENSE'),
  socialSecurity('SOCIAL_SECURITY'),
  taxId('TAX_ID'),
  seniorCitizenId('SENIOR_CITIZEN_ID'),
  birthCertificate('BIRTH_CERTIFICATE'),
  villageElderId('VILLAGE_ELDER_ID'),
  residentCard('RESIDENT_CARD'),
  alienRegistration('ALIEN_REGISTRATION'),
  panCard('PAN_CARD'),
  votersId('VOTERS_ID'),
  healthCard('HEALTH_CARD'),
  employerId('EMPLOYER_ID'),
  other('OTHER');

  final String underlyingValue;
  static Map<String, ThunesDropdownIdType>? cachedValues;

  const ThunesDropdownIdType(this.underlyingValue);

  factory ThunesDropdownIdType.fromValue(String value) {
    cachedValues ??= {for (final e in values) e.value: e};
    return cachedValues![value]!;
  }

  @override
  String get value => underlyingValue;

  @override
  String get label => t['thunes.idType.$underlyingValue'] ?? underlyingValue;
}

enum ThunesDropdownBankAccountType implements ThunesDropdown {
  checking('CHECKING'),
  saving('SAVINGS'),
  deposit('DEPOSIT'),
  others('OTHERS');

  final String underlyingValue;
  static Map<String, ThunesDropdownBankAccountType>? cachedValues;

  const ThunesDropdownBankAccountType(this.underlyingValue);

  factory ThunesDropdownBankAccountType.fromValue(String value) {
    cachedValues ??= {for (final e in values) e.value: e};
    return cachedValues![value]!;
  }

  @override
  String get value => underlyingValue;

  @override
  String get label =>
      t['thunes.bankAccountType.$underlyingValue'] ?? underlyingValue;
}

enum ThunesDropdownGender implements ThunesDropdown {
  male('MALE'),
  female('FEMALE');

  final String underlyingValue;
  static Map<String, ThunesDropdownGender>? cachedValues;

  const ThunesDropdownGender(this.underlyingValue);

  factory ThunesDropdownGender.fromValue(String value) {
    cachedValues ??= {for (final e in values) e.value: e};
    return cachedValues![value]!;
  }

  @override
  String get value => underlyingValue;

  @override
  String get label => t['thunes.gender.$underlyingValue'] ?? underlyingValue;
}

enum ThunesDropdownBeneficiaryRelationship implements ThunesDropdown {
  aunt('AUNT'),
  brother('BROTHER'),
  brotherInLaw('BROTHER_IN_LAW'),
  cousin('COUSIN'),
  daughter('DAUGHTER'),
  father('FATHER'),
  fatherInLaw('FATHER_IN_LAW'),
  friend('FRIEND'),
  grandFather('GRAND_FATHER'),
  grandMother('GRAND_MOTHER'),
  husband('HUSBAND'),
  mother('MOTHER'),
  motherInLaw('MOTHER_IN_LAW'),
  nephew('NEPHEW'),
  niece('NIECE'),
  self('SELF'),
  sister('SISTER'),
  sisterInLaw('SISTER_IN_LAW'),
  son('SON'),
  uncle('UNCLE'),
  wife('WIFE'),
  other('OTHER');

  final String underlyingValue;
  static Map<String, ThunesDropdownBeneficiaryRelationship>? cachedValues;

  const ThunesDropdownBeneficiaryRelationship(this.underlyingValue);

  factory ThunesDropdownBeneficiaryRelationship.fromValue(String value) {
    cachedValues ??= {for (final e in values) e.value: e};
    return cachedValues![value]!;
  }

  @override
  String get value => underlyingValue;

  @override
  String get label =>
      t['thunes.beneficiaryRelationship.$underlyingValue'] ?? underlyingValue;
}

enum ThunesDropdownSourceOfFunds implements ThunesDropdown {
  cash('CASH'),
  business('BUSINESS'),
  gift('GIFT'),
  salary('SALARY'),
  lottery('LOTTERY'),
  savings('SAVINGS'),
  other('OTHER');

  final String underlyingValue;
  static Map<String, ThunesDropdownSourceOfFunds>? cachedValues;

  const ThunesDropdownSourceOfFunds(this.underlyingValue);

  factory ThunesDropdownSourceOfFunds.fromValue(String value) {
    cachedValues ??= {for (final e in values) e.value: e};
    return cachedValues![value]!;
  }

  @override
  String get value => underlyingValue;

  @override
  String get label => t['thunes.sourceOfFunds.$underlyingValue'] ?? underlyingValue;
}
