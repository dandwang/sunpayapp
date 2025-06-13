/// n is the max number of digits in integer part of decimal.
/// m is the max number of digits in fractional part of decimal.
/// For example: 123.45, n=3, m=2
RegExp regxDecimal(int n, int m) =>
    RegExp('^\\d{0,$n}(\\.\\d{0,$m})?\$|^-?\\d{1,$n}\\.\$');
