/// N is the total number of digits of decimal.
/// M is the number of digits of decimal fractional part.
/// For example: 1234.56, n=6, m=2
RegExp regxDecimal(int n, int m) =>
    m == 0 ? RegExp('^\\d{1,$n}\$') : RegExp('^\\d{1,$n}\\.?\\d{0,$m}\$');
