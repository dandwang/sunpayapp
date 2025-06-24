import '../common/extensions/string.dart';

extension StringExtension on String {
  String get desensitizedPhoneNumber {
    return desensitized(2, 4);
  }

  bool canBeInput(RegExp? regExp) {
    if (regExp == null) return true;
    return regExp.stringMatch(this) != null;
  }

  String get removeLast => isEmpty ? '' : substring(0, length - 1);

  String get displayedAccount => grouped(3).join(' ');
}
