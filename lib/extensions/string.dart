import '../common/extensions/string.dart';

extension StringExtension on String {
  String get desensitizedPhoneNumber {
    return desensitized(2, 4);
  }

  bool canBeInputted(RegExp? regExp) {
    if (regExp == null) return true;
    return regExp.stringMatch(this) != null;
  }

  String get removeLast => isEmpty ? '' : substring(0, length - 1);
}
