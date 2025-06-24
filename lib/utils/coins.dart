  String getSymbolLetter(String symbol) => switch (symbol) {
    'USD' => '\$',
    'CNY' => '¥',
    'KHR' => '៛',
    _ => '',
  };
