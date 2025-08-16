import 'package:flutter/material.dart';

import '../common/regular_expressions.dart';
import '../i18n/strings.g.dart';

FormFieldValidator<String> nonBlankValidator = (value) {
  if (value == null || value.trim().isEmpty) return t.error.common.fieldBlank;
  return null;
};

FormFieldValidator<String>? chinaIdCardNumberValidator = (value) {
  final error = nonBlankValidator(value);
  if (error != null) return error;
  if (!regexChinaIdCardNumber.hasMatch(value!)) {
    return t.error.common.idCardNumber;
  }
  return null;
};

FormFieldValidator<String>? thunesPersonNameValidator = (value) {
  final error = nonBlankValidator(value);
  if (error != null) return error;
  if (regexChineseWord.hasMatch(value!)) {
    return t.error.common.chineseWord;
  }
  if (regexDigit.hasMatch(value)) {
    return t.error.common.digit;
  }
  return null;
};

FormFieldValidator<String>? thunesCityValidator = (value) {
  final error = nonBlankValidator(value);
  if (error != null) return error;
  if (regexChineseWord.hasMatch(value!)) {
    return t.error.common.chineseWord;
  }
  return null;
};

FormFieldValidator<String>? thunesAddressValidator = (value) {
  final error = nonBlankValidator(value);
  if (error != null) return error;
  if (regexChineseWord.hasMatch(value!)) {
    return t.error.common.chineseWord;
  }
  return null;
};
