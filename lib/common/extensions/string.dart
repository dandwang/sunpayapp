extension StringExtension on String {
  String desensitized(int leading, int trailing, [String mask = '****']) {
    if (length <= leading + trailing) {
      return this;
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

  String get capitalized {
    if (isEmpty) return this;
    return this[0].toUpperCase() + substring(1).toLowerCase();
  }

  String get wordCapitalized {
    if (isEmpty) return this;
    return split(' ').map((word) => word.capitalized).join(' ');
  }
}
