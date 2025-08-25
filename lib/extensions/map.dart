// ignore_for_file: constant_identifier_names

import '../extensions/date_time.dart';
import 'string.dart';

const _firstNameKey = 'firstname'; // 名
const _lastNameKey = 'lastname'; // 姓
const _idTypeKey = 'id_type'; // 身份类型
const _idCardNumberKey = 'id_number'; // 身份证号
const _creditCardNumberKey = 'card_number'; // 银行卡号
const _dateOfBirthKey = 'date_of_birth';
const _countryKey = 'country_iso_code'; //
const _countryOfBirthKey = 'country_of_birth_iso_code'; // 出生地
const _nationalityKey = 'nationality_country_iso_code'; // 国籍
const _cityKey = 'city';
const _addressKey = 'address';
const _timestampKey = 'code'; // 时间戳

enum ThunesIdType { NATIONAL_ID }

extension Thunes on Map {
  String? get firstName => this[_firstNameKey];
  String? get lastName => this[_lastNameKey];
  String? get idType => this[_idTypeKey];
  String? get idCardNumber => this[_idCardNumberKey];
  String? get creditCardNumber => this[_creditCardNumberKey];
  String? get city => this[_cityKey];
  String? get address => this[_addressKey];
  String? get nationality => this[_nationalityKey];
  DateTime? get dateOfBirth {
    final dateString = this[_dateOfBirthKey];
    return dateString != null ? DateTime.parse(dateString) : null;
  }

  String get fullName => makeFullName(firstName, lastName);

  Map addTimestamp() {
    this[_timestampKey] = DateTime.now().microsecondsSinceEpoch.toString();
    return this;
  }
}

Map makeThunesCreditInfo({String? creditCardNumber}) {
  return {if (creditCardNumber != null) _creditCardNumberKey: creditCardNumber};
}

Map makeThunesPayeeInfo({
  String? firstName,
  String? lastName,
  String? idType,
  String? idCardNumber,
}) {
  return {
    if (firstName != null) _firstNameKey: firstName,
    if (lastName != null) _lastNameKey: lastName,
    if (idType != null) _idTypeKey: idType,
    if (idCardNumber != null) _idCardNumberKey: idCardNumber,
  };
}

Map makeThunesPayerInfo({
  String? firstName,
  String? lastName,
  String? idType,
  String? idCardNumber,
  DateTime? dateOfBirth,
  String? country,
  String? countryOfBirth,
  String? nationality,
  String? address,
  String? city,
}) {
  final info = {
    if (firstName != null) _firstNameKey: firstName,
    if (lastName != null) _lastNameKey: lastName,
    if (idType != null) _idTypeKey: idType,
    if (idCardNumber != null) _idCardNumberKey: idCardNumber,
    if (dateOfBirth != null) _dateOfBirthKey: dateOfBirth.yyyyMMdd,
    if (country != null) _countryKey: country,
    if (countryOfBirth != null) _countryOfBirthKey: countryOfBirth,
    if (nationality != null) _nationalityKey: nationality,
    if (address != null) _addressKey: address,
    if (city != null) _cityKey: city,
  };
  return info.addTimestamp();
}
