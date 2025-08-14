import 'package:flutter/material.dart';

import '../common/regular_expressions.dart';

FormFieldValidator<String> nonBlankValidator = (value) {
  if (value == null || value.isEmpty) return 'Can not be blank';
  return null;
};

FormFieldValidator<String>? chinaIdCardNumberValidator = (value) {
  final error = nonBlankValidator(value);
  if (error != null) return error;
  if (!regexChinaIdCardNumber.hasMatch(value!)) {
    return 'Invalid Id Card Number';
  }
  return null;
};

FormFieldValidator<String>? thunesPersonNameValidator = (value) {
  final error = nonBlankValidator(value);
  if (error != null) return error;
  if (regexChineseWord.hasMatch(value!)) {
    return 'Chinese word is not allowed';
  }
  if (regexDigit.hasMatch(value)) {
    return 'Digit is not allowed';
  }
  return null;
};

FormFieldValidator<String>? thunesCityValidator = (value) {
  final error = nonBlankValidator(value);
  if (error != null) return error;
  if (regexChineseWord.hasMatch(value!)) {
    return 'Chinese word is not allowed';
  }
  return null;
};

FormFieldValidator<String>? thunesAddressValidator = (value) {
  final error = nonBlankValidator(value);
  if (error != null) return error;
  if (regexChineseWord.hasMatch(value!)) {
    return 'Chinese word is not allowed';
  }
  return null;
};
