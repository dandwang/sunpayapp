import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'inputs.g.dart';

enum TextInputClan {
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
  remarkWarning,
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

  thunesBeneficiaryFirstName,
  thunesBeneficiaryLastName,
  thunesBeneficiaryIdNumber,

  thunesCreditBankAccountNumber,
  thunesCreditCardNumber,
  thunesCreditPhoneNumber,
  thunesCreditEmail,

  thunesPayerFirstName,
  thunesPayerLastName,
  thunesPayerCity,
  thunesPayerAddress,
  thunesPayerIdCardNumber,
  thunesWithdrawAmount,
  thunesSearchCountry,

  bakongPinCodeSet,
  bakongPinVerifyPhoneNumber,
}

enum TextResetClan {
  huioneTransferAmount,

  thunesBeneficiaryFirstName,
  thunesBeneficiaryLastName,
  thunesBeneficiaryIdNumber,

  thunesCreditBankAccountNumber,
  thunesCreditCardNumber,
  thunesCreditPhoneNumber,
  thunesCreditEmail,

  thunesPayerFirstName,
  thunesPayerLastName,
  thunesPayerIdCardNumber,
  thunesPayerCity,
  thunesPayerAddress,
}

@riverpod
class TextInput extends _$TextInput {
  @override
  String build(TextInputClan clan) {
    return '';
  }

  void set(String value) {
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
