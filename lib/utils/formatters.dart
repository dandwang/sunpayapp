import '../common/text_input_formatters.dart';

/// n is the max number of digits in integer part of decimal.
/// m is the max number of digits in fractional part of decimal.
/// For example: 123.45, n=3, m=2
final usdAmountTextInputFormatter = digitsLimitedDecimalTextInputFormatter(
  10,
  2,
);
final cnyAmountTextInputFormatter = digitsLimitedDecimalTextInputFormatter(
  10,
  2,
);
