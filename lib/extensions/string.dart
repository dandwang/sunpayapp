import '../common/extensions/string.dart';
import '../i18n/strings.g.dart';

extension StringExtension on String {
  String get desensitizedPhoneNumber => desensitized(2, 4);
  String get desensitizedThunesPersonName => desensitized(1, 0);
  String get desensitizedThunesIdCardNumber => desensitized(4, 4);
  String get desensitizedThunesCreditCardNumber => desensitized(4, 4);
  String get desensitizedTxHash => desensitized(2, 6);
  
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
}

String makeFullName(String? firstName, String? lastName) {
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
