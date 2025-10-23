import '../common/extensions/string.dart';
import '../i18n/strings.g.dart';

extension StringExt on String {
  String get desensitizedTxHash => desensitized(2, 6);
  String get desensitizedPhoneNumber => desensitized(3, 2);
  String get desensitizedEmail {
    final index = indexOf('@');
    if (index == -1) return desensitized(1, 1);
    final firstPart = substring(0, index);
    final secondPart = substring(index, length);
    return '${firstPart.desensitized(1, 1)}$secondPart';
  }
  String get desensitizedThunesPersonName => desensitized(1, 0);
  String get desensitizedThunesIdNumber => desensitized(4, 4);
  String get desensitizedThunesCreditCardNumber => desensitized(4, 4);
  String get desensitizedThunesBankAccountNumber => desensitized(4, 4);

  bool canBeInput(RegExp? regExp) {
    if (regExp == null) return true;
    return regExp.stringMatch(this) != null;
  }

  String get removeLast => isEmpty ? '' : substring(0, length - 1);

  String get displayedAccount => grouped(3).join(' ');

  DateTime extractBirthday() {
    final year = int.parse(substring(6, 10));
    final month = int.parse(substring(10, 12));
    final day = int.parse(substring(12, 14));
    return DateTime(year, month, day);
  }

  static String makeFullName(String? firstName, String? lastName) {
    final langCode = LocaleSettings.currentLocale.languageCode;
    final isChinese = langCode == 'zh';
    final left = isChinese ? lastName : firstName;
    final right = isChinese ? firstName : lastName;
    final hasLeft = left?.isNotEmpty ?? false;
    final hasRight = right?.isNotEmpty ?? false;
    if (hasLeft) {
      if (hasRight) {
        return '$left $right';
      } else {
        return left!;
      }
    } else {
      if (hasRight) {
        return right!;
      } else {
        return '';
      }
    }
  }
}
