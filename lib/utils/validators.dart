import 'package:flutter/material.dart';

import '../common/regular_expressions.dart';
import '../i18n/strings.g.dart';

FormFieldValidator<String> nonBlankValidator = (input) {
  if (input == null || input.trim().isEmpty) {
    return t.error.input.fieldMustNotBeBlank;
  }
  return null;
};

FormFieldValidator<String>? chinaIdCardNumberValidator = (input) {
  final error = nonBlankValidator(input);
  if (error != null) return error;
  if (!regexChinaIdCardNumber.hasMatch(input!)) {
    return t.error.input.invalidIdCardNumber;
  }
  return null;
};

FormFieldValidator<String>? thunesPersonNameValidator = (input) {
  final error = nonBlankValidator(input);
  if (error != null) return error;
  if (regexAChineseWord.hasMatch(input!)) {
    return t.error.input.noChineseWord;
  }
  if (regexADigit.hasMatch(input)) {
    return t.error.input.noDigit;
  }
  return null;
};

FormFieldValidator<String>? thunesCityValidator = (input) {
  final error = nonBlankValidator(input);
  if (error != null) return error;
  if (regexAChineseWord.hasMatch(input!)) {
    return t.error.input.noChineseWord;
  }
  return null;
};

FormFieldValidator<String>? thunesAddressValidator = (input) {
  final error = nonBlankValidator(input);
  if (error != null) return error;
  if (regexAChineseWord.hasMatch(input!)) {
    return t.error.input.noChineseWord;
  }
  return null;
};
