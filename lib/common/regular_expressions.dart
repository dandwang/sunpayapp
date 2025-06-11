RegExp regxDecimal({required int fractionDigits}) =>
    fractionDigits == 0
        ? RegExp(r'^\d+$')
        : RegExp('^\\d+\\.?\\d{0,$fractionDigits}\$');
