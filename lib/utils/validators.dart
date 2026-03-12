import 'package:flutter/material.dart';

import '../common/regular_expressions.dart';
import '../i18n/strings.g.dart';

typedef Validator = String? Function(String?);
typedef Desensitizer = String? Function(String?);

FormFieldValidator<dynamic> nonNullValidator = (input) {
  if (input == null) {
    return t.error.input.mustNotBeEmpty;
  }
  return null;
};

FormFieldValidator<String> notEmptyValidator = (input) {
  if (input == null || input.trim().isEmpty) {
    return t.error.input.mustNotBeEmpty;
  }
  return null;
};

FormFieldValidator<String> phoneNumberValidator = (input) {
  final error = notEmptyValidator(input);
  if (error != null) return error;
  if (!regexPhoneNumber.hasMatch(input!)) {
    return t.error.input.invalidPhoneNumber;
  }
  return null;
};

FormFieldValidator<String> emailValidator = (input) {
  final error = notEmptyValidator(input);
  if (error != null) return error;
  if (!regexEmail.hasMatch(input!)) {
    return t.error.input.invalidEmail;
  }
  return null;
};

FormFieldValidator<String> englishLettersValidator = (input) {
  final error = notEmptyValidator(input);
  if (error != null) return error;
  if (!regexEnglishLetters.hasMatch(input!)) {
    return t.error.input.mustBeEnglishLetters;
  }
  return null;
};

FormFieldValidator<String> englishValidator = (input) {
  final error = notEmptyValidator(input);
  if (error != null) return error;
  if (!regexAlphanumericWithPunctuation.hasMatch(input!)) {
    return t.error.input.mustBeEnglish;
  }
  return null;
};

FormFieldValidator<String> chinaResidentIdNumberValidator = (input) {
  final error = notEmptyValidator(input);
  if (error != null) return error;
  if (!regexChinaResidentIdNumber.hasMatch(input!)) {
    return t.error.input.invalidIdCardNumber;
  }
  return null;
};

FormFieldValidator<String> thunesPersonNameValidator = (input) {
  final error = notEmptyValidator(input);
  if (error != null) return error;
  if (!regexEnglishLettersWithoutBlank.hasMatch(input!)) {
    return t.error.input.mustBeEnglishLetters;
  }
  return null;
};

FormFieldValidator<String> thunesAddressValidator = (input) {
  final error = notEmptyValidator(input);
  if (error != null) return error;
  if (!regexAlphanumericWithPunctuation.hasMatch(input!)) {
    return t.error.input.mustBeEnglish;
  }
  return null;
};
