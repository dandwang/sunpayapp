/// n is the max number of digits in integer part of decimal.
/// m is the max number of digits in fractional part of decimal.
/// For example: 123.45, n=3, m=2
RegExp regexDigitsLimitedDecimal(int n, int m) {
  if (m == 0) {
    return RegExp('^(?!0\\d)\\d{0,$n}\$');
  }
  return RegExp('^(?!0\\d)\\d{0,$n}(?:\\.\\d{0,$m})?\$|^\\.\\d{0,$m}\$');
}

final regexChinaResidentIdNumber = RegExp(
  r'^[1-9]\d{5}(18|19|20)\d{2}(0[1-9]|1[0-2])(0[1-9]|[12]\d|3[01])\d{3}[\dXx]$',
);
final regexPhoneNumber = RegExp(
  r'^\+?[1-9]\d{0,2}?[ -]?\(?\d{1,4}\)?[ -]?\d{5,14}$',
);
final regexChineseWord = RegExp(r'[\u4e00-\u9fff]');
final regexEnglishLetters = RegExp(r'^[a-zA-Z\s]+$');
final regexAlphanumericWithPunctuation = RegExp(r'^[a-zA-Z0-9\s.,!?;:-]+$');
final regexAllUpperCaseLetters = RegExp(r'^[A-Z\W\d_]+$');
final regexThunesFieldsList = RegExp(r'\[[^\[\]]+\]');
final regexEmail = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
final regexKhmerLetters = RegExp(r'^[\u1780-\u17FF\s]+$');
final regexEnglishLettersWithoutBlank = RegExp(r'^[a-zA-Z]+$');
