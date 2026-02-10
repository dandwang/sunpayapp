import 'package:flutter/services.dart';

import 'regular_expressions.dart';

TextInputFormatter digitsLimitedDecimalTextInputFormatter(int n, int m) =>
    TextInputFormatter.withFunction(
      (TextEditingValue oldValue, TextEditingValue newValue) =>
          regexDigitsLimitedDecimal(n, m).hasMatch(newValue.text)
          ? newValue
          : oldValue,
    );

final trimmedTextInputFormatter = FilteringTextInputFormatter.deny(RegExp(r'\s|\n|\r'));