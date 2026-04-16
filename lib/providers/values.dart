import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../providers/me.dart';

part 'values.g.dart';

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
  bakongPin,
  bakongPinVerifyPhoneNumber,
}

enum IntValueClan { general, cardType, refreshHome, theme }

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
  confirmLoading,
  bakongPinCodeSet,
  bakongPinModify,
  bakongPinCodeVerifying,
  bakongPinShow,
  bakongPinShowLoading,
}

@riverpod
class StringValue extends _$StringValue {
  @override
  String build(StringValueClan clan) {
    return switch (clan) {
      StringValueClan.countryCode => '855',
      StringValueClan.countryCodeOnVerifyPhoneNumber ||
      StringValueClan.countryCodeOnVerifyOldPhoneNumber ||
      StringValueClan.countryCodeOnVerifyNewPhoneNumber =>
        ref.read(meProvider).value?.countryCode ?? '855',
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
    return switch (clan) {
      _ => null,
    };
  }

  void set(String? value) {
    state = value;
  }
}

@riverpod
class IntValue extends _$IntValue {
  @override
  int build(IntValueClan clan) {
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
    return switch (clan) {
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

enum ObjectClan {
  thunesSelectedContact,
  thunesBeneficiaryBirthDate,
  thunesBeneficiaryIdDeliveryDate,
  thunesBeneficiaryIdExpirationDate,
  thunesSenderBirthDate,
  thunesSenderIdDeliveryDate,
  thunesSenderIdExpirationDate,
  exportBillsRequestTime,
  bakongLinkAccountVerifyPinResult,
  theme,
}

@riverpod
class ObjectValue<T> extends _$ObjectValue<T> {
  @override
  T? build(ObjectClan clan, {T? initValue}) {
    return initValue;
  }

  void set(T? value) {
    state = value;
  }
}
