import 'package:lanton/i18n/strings.g.dart';

/// Delay throwing exception in [future].
/// In some situations, we don't want program breaks on exceptions.
/// LoadMore, for example, should be completed normally.
/// After completion, then throw exception if any.
/// Or UI will stuck on loading state.
Future<void> delayThrowingException<T>(Future<void> Function() future) async {
  try {
    await future();
  } catch (e) {
    Future(() => throw (e));
  }
}

String makeFullName(String? firstName, String? lastName) {
  final langCode = LocaleSettings.currentLocale.languageCode;
  final isChinese = langCode == 'zh';
  final left = isChinese ? lastName : firstName;
  final right = isChinese ? firstName : lastName;
  if (left?.isNotEmpty ?? false) {
    if (right?.isNotEmpty ?? false) {
      return '$left $right';
    } else {
      return left!;
    }
  } else {
    if (right?.isNotEmpty ?? false) {
      return right!;
    } else {
      return '';
    }
  }
}
