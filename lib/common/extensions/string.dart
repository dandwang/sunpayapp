extension StringExtension on String {
  String desensitized(int leading, int trailing, [String mask = '****']) {
    if (length <= leading + trailing) {
      return this;
    }
    return '${substring(0, leading)}$mask${substring(length - trailing, length)}';
  }
}
