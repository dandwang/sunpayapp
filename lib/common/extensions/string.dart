extension StringExtension on String {
  String desensitized(int leading, int trailing, [String mask = '***']) {
    if (isEmpty) return '';
    if (length <= leading + trailing) {
      return mask;
    }
    return '${substring(0, leading)}$mask${substring(length - trailing, length)}';
  }

  List<String> grouped(int groupLength) {
    List<String> list = [];
    final numberOfGroups = length ~/ groupLength;
    for (int i = 0; i < numberOfGroups; i++) {
      final start = i * groupLength;
      final end = start + groupLength;
      final sub = substring(start, end);
      list.add(sub);
    }
    final remaining = length - (numberOfGroups * groupLength);
    if (remaining > 0) {
      final start = numberOfGroups * groupLength;
      final sub = substring(start);
      list.add(sub);
    }
    return list;
  }

  bool get isChineseChar {
    if (isEmpty) return false;
    int code = runes.first;
    return code >= 0x4E00 && code <= 0x9FFF;
  }

  String get capitalized {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1).toLowerCase();
  }

  String get wordCapitalized {
    if (isEmpty) return this;
    return split(' ').map((word) => word.capitalized).join(' ');
  }

  String camel2AllCase({String separator = '_', bool allLowerCase = false}) {
    final s = replaceAllMapped(
      RegExp(r'([a-z])([A-Z])'),
      (Match m) => '${m[1]}$separator${m[2]}',
    );
    return allLowerCase ? s.toLowerCase() : s.toUpperCase();
  }

  String trimStart(String s) => startsWith(s) ? substring(s.length) : this;
  String trimEnd(String s) =>
      endsWith(s) ? substring(0, length - s.length) : this;

  (String?, String?) get extractCountryDialCodeAndPhoneNumber {
    final list = trim().split(' ');
    if (list.isEmpty) return (null, null);
    if (list.length == 1) return (null, list[0]);
    return (list[0].trimStart('+'), list[1]);
  }

  bool? get toBool => bool.tryParse(this);
}
