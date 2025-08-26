import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/thunes.dart';
import '../utils/constants.dart' show isEnvProd;
import '../utils/logger.dart';

part 'values.g.dart';

enum InputClan {
  general,
  signupPhoneNumber,
  verificationCode,
  loginPhoneNumber,
  loginPassword,
  invitationCode,
  name,
  password,
  confirmPassword,
  setPinCodeFirst,
  setPinCodeAgain,
  forgotPasswordPhoneNumber,
  countryCode,
  changeNickname,
  remark,
  pinCode,
  exchange,
  rechargePhoneNumber,
  verifyPhoneNumber,
  verifyOldPhoneNumber,
  verifyNewPhoneNumber,
  changePassword,
  changePinCode,
  wwps,
  wwpsAmount,
  thunesPayeeFirstName,
  thunesPayeeLastName,
  thunesPayeeCreditCardNumber,
  thunesPayeeIdCardNumber,
  thunesPayerFirstName,
  thunesPayerLastName,
  thunesPayerCity,
  thunesPayerAddress,
  thunesPayerIdCardNumber,
  thunesWithdrawAmount,
  thunesSearchCountry,
}

enum StringValueClan {
  general,
  setPincodeError,
  countryCode,
  region,
  birthday,
  pinCodeError,
  exchangeInCoin,
  exchangeOutCoin,
  receiveQrcodeAmount,
  scanQrcodeAmount,
  rechargeError,
  transferUser,
  transferAccountError,
  transferAmountError,
  transferFees,
  exchangeError,
  countryCodeOnVerifyPhoneNumber,
  countryCodeOnVerifyOldPhoneNumber,
  countryCodeOnVerifyNewPhoneNumber,
  countryCodeOnThunesPayer,
  nameError,
  passwordError,
  transferBank,
  thunesSelectedCurrencyCode,
  thunesSelectedCountryCode,
  thunesSelectedWithdrawWayId,
  thunesPayerNationalityCode,
}

enum TextResetClan {
  huioneTransferAmount,
  thunesPayeeFirstName,
  thunesPayeeLastName,
  thunesPayeeIdCardNumber,
  thunesPayeeCreditCardNumber,
  thunesPayerFirstName,
  thunesPayerLastName,
  thunesPayerIdCardNumber,
  thunesPayerCity,
  thunesPayerAddress,
}

enum IntValueClan { general, cardType, refreshHome }

enum BoolValueClan {
  general,
  userAgreementChecked,
  signinShowPassword,
  signinPasswordVisible,
  signinLoading,
  signupLoading,
  setNameLoading,
  setNamePasswordVisible,
  setPinCodeFirst,
  setPinCodeLoading,
  setPasswordLoading,
  setPasswordVisible,
  confirmPasswordVisible,
  forgotPasswordLoading,
  assetVisible,
  pinCodeVerifying,
  pinCodeLocked,
  addFavorite,
  receiveViewHidden,
  transferEnabled,
  transferLoading,
  exchangeLoading,
  transferUserLoading,
  rechargeLoading,
  thunesSaveToRecentContacts,
}

@riverpod
class Input extends _$Input {
  @override
  String build(InputClan clan) {
    logRef(ref, 'InputProvider $clan');
    return '';
  }

  void set(String value) {
    state = value;
  }
}

@riverpod
class StringValue extends _$StringValue {
  @override
  String build(StringValueClan clan) {
    logRef(ref, 'StringValueProvider $clan');
    return switch (clan) {
      StringValueClan.countryCode ||
      StringValueClan.countryCodeOnVerifyPhoneNumber ||
      StringValueClan.countryCodeOnVerifyOldPhoneNumber ||
      StringValueClan.countryCodeOnVerifyNewPhoneNumber => '855',
      StringValueClan.thunesSelectedCurrencyCode => 'CNY',
      StringValueClan.thunesSelectedCountryCode => ThunesCountry.china.countryCode,
      StringValueClan.thunesPayerNationalityCode => ThunesCountry.china.countryCode,
      StringValueClan.thunesSelectedWithdrawWayId =>
        isEnvProd ? '2136' : '2067',
      _ => '',
    };
  }

  void set(String value) {
    state = value;
  }
}

@riverpod
class NullableStringValue extends _$NullableStringValue {
  @override
  String? build(StringValueClan clan) {
    logRef(ref, 'NullableStringValueProvider $clan');
    return null;
  }

  void set(String? value) {
    state = value;
  }
}

@riverpod
class TextReset extends _$TextReset {
  @override
  String build(TextResetClan clan) {
    return '';
  }

  void set(String value) {
    state = value;
  }

  @override
  bool updateShouldNotify(String previous, String next) {
    return true;
  }
}

@riverpod
class IntValue extends _$IntValue {
  @override
  int build(IntValueClan clan) {
    logRef(ref, 'IntValueProvider $clan');
    return 0;
  }

  void set(int value) {
    state = value;
  }

  void increase() {
    state = state + 1;
  }

  void decrease() {
    state = state - 1;
  }
}

@riverpod
class NullableIntValue extends _$NullableIntValue {
  @override
  int? build(IntValueClan clan) {
    logRef(ref, 'NullableIntValueProvider $clan');
    return null;
  }

  void set(int? value) {
    state = value;
  }

  void increase() {
    state = _value + 1;
  }

  void decrease() {
    state = _value - 1;
  }

  int get _value => state ?? 0;
}

@riverpod
class BoolValue extends _$BoolValue {
  @override
  bool build(BoolValueClan clan) {
    logRef(ref, 'BoolValueProvider $clan');
    return switch (clan) {
      BoolValueClan.thunesSaveToRecentContacts => true,
      _ => false,
    };
  }

  void set(bool value) {
    state = value;
  }

  void toggle() {
    state = !state;
  }
}

@riverpod
class NullableBoolValue extends _$NullableBoolValue {
  @override
  bool? build(BoolValueClan clan) {
    logRef(ref, 'NullableBoolValueProvider $clan');
    return null;
  }

  void set(bool? value) {
    state = value;
  }

  void toggle() {
    state = !_value;
  }

  bool get _value => state ?? false;
}

enum ObjectClan { selectedThunesPayee }

@riverpod
class AnyObject extends _$AnyObject {
  @override
  dynamic build(ObjectClan clan) {
    return null;
  }

  void set(dynamic value) {
    state = value;
  }
}
