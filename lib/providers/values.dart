import 'package:lanton/providers/me.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/thunes.dart';
import '../utils/constants.dart' show isEnvProd;
import '../utils/logger.dart';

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
  thunesSelectedCurrencyCode,
  thunesSelectedCountryCode,
  thunesSelectedWithdrawWayId,
  thunesPayerNationalityCode,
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
  confirmLoading,
}

@riverpod
class StringValue extends _$StringValue {
  @override
  String build(StringValueClan clan) {
    logRef(ref, 'StringValueProvider $clan');
    return switch (clan) {
      StringValueClan.countryCode => '855',
      StringValueClan.countryCodeOnVerifyPhoneNumber ||
      StringValueClan.countryCodeOnVerifyOldPhoneNumber ||
      StringValueClan.countryCodeOnVerifyNewPhoneNumber =>
        ref.read(meProvider).value?.countryCode ?? '855',
      StringValueClan.thunesSelectedCurrencyCode => 'CNY',
      StringValueClan.thunesSelectedCountryCode =>
        ThunesCountry.china.countryCode,
      StringValueClan.thunesPayerNationalityCode =>
        ThunesCountry.china.countryCode,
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

@Riverpod(name: 'objectProvider')
class ObjectProvider<T> extends _$ObjectProvider<T> {
  @override
  T? build(ObjectClan clan) {
    return null;
  }

  void set(T? value) {
    state = value;
  }
}
