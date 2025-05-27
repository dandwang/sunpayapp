import '../common/extensions/string.dart';

extension StringExtension on String {
  String get desensitizedPhoneNumber {
    return desensitized(2, 4);
  }
}
