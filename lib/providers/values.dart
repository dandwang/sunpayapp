import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../utils/logger.dart' show logRef;

part 'values.g.dart';

enum InputFamilies {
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
  editNickname,
  remark,
  pinCode,
  exchange,
  rechargePhoneNumber,
}

enum StringValueFamilies { 
  general,
  setPincodeError,
  countryCode,
  region,
  birthday,
  pinCodeError,
  exchangeInCoin,
  exchangeOutCoin,
  khqrReceiveAmount,
  rechargeError,
}

enum IntValueFamilies { 
  general,
  cardType
}

enum BoolValueFamilies { 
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
}

@riverpod
class Input extends _$Input {
  @override
  String build(InputFamilies family) {
    logRef(ref, 'InputProvider $family');
    return '';
  }

  void set(String value) {
    state = value;
  }
}

@riverpod
class StringValue extends _$StringValue {
  @override
  String build(StringValueFamilies type) {
    logRef(ref, 'StringValueProvider $type');
    return '';
  }

  void set(String value) {
    state = value;
  }
}

@riverpod
class NullableStringValue extends _$NullableStringValue {
  @override
  String? build(StringValueFamilies type) {
    logRef(ref, 'NullableStringValueProvider $type');
    return null;
  }

  void set(String? value) {
    state = value;
  }
}

@riverpod
class IntValue extends _$IntValue {
  @override
  int build(IntValueFamilies type) {
    logRef(ref, 'IntValueProvider $type');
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
  int? build(IntValueFamilies type) {
    logRef(ref, 'NullableIntValueProvider $type');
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
  bool build(BoolValueFamilies type) {
    logRef(ref, 'BoolValueProvider $type');
    return false;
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
  bool? build(BoolValueFamilies type) {
    logRef(ref, 'NullableBoolValueProvider $type');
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
