/// n is the max number of digits in integer part of decimal.
/// m is the max number of digits in fractional part of decimal.
/// For example: 123.45, n=3, m=2
RegExp regexDigitsLimitedDecimal(int n, int m) => RegExp('^(?!0\\d)\\d{0,$n}(?:\\.\\d{0,$m})?\$|^\\.\\d{0,$m}\$');

final regexChinaIdCardNumber = RegExp(
  '^[1-9]\\d{5}(18|19|20)\\d{2}(0[1-9]|1[0-2])(0[1-9]|[12]\\d|3[01])\\d{3}[\\dXx]\$',
);
final regexAChineseWord = RegExp(r'[\u4e00-\u9fff]');
final regexADigit = RegExp(r'\d');
final regexAllUpperCaseLetters = RegExp(r'^[A-Z\W\d_]*$');
