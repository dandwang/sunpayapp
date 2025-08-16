import 'package:flutter/material.dart';

import '../common/regular_expressions.dart';
import '../i18n/strings.g.dart';

FormFieldValidator<String> nonBlankValidator = (value) {
  if (value == null || value.trim().isEmpty) {
    return t.error.common.fieldMustNotBeBlank;
  }
  return null;
};

FormFieldValidator<String>? chinaIdCardNumberValidator = (value) {
  final error = nonBlankValidator(value);
  if (error != null) return error;
  if (!regexChinaIdCardNumber.hasMatch(value!)) {
    return t.error.common.invalidIdCardNumber;
  }
  return null;
};

FormFieldValidator<String>? thunesPersonNameValidator = (value) {
  final error = nonBlankValidator(value);
  if (error != null) return error;
  if (regexAChineseWord.hasMatch(value!)) {
    return t.error.common.noChineseWord;
  }
  if (regexADigit.hasMatch(value)) {
    return t.error.common.noDigit;
  }
  if (!regexAllUpperCaseLetters.hasMatch(value)) {
    return t.error.common.mustBeAllUpperCaseLetters;
  }
  return null;
};

FormFieldValidator<String>? thunesCityValidator = (value) {
  final error = nonBlankValidator(value);
  if (error != null) return error;
  if (regexAChineseWord.hasMatch(value!)) {
    return t.error.common.noChineseWord;
  }
  return null;
};

FormFieldValidator<String>? thunesAddressValidator = (value) {
  final error = nonBlankValidator(value);
  if (error != null) return error;
  if (regexAChineseWord.hasMatch(value!)) {
    return t.error.common.noChineseWord;
  }
  return null;
};
