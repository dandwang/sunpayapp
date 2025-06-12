import '../common/extensions/string.dart';

extension StringExtension on String {
  String get desensitizedPhoneNumber {
    return desensitized(2, 4);
  }

  bool isAllowedToEnter(RegExp? regExp) {
    if (regExp == null) return true;
    return regExp.stringMatch(this) != null;
  }
}
