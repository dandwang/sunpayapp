import 'package:intl/intl.dart';

import '../i18n/strings.g.dart';

extension DateTimeExtension on DateTime {
  int get secondsSinceEpoch {
    return (microsecondsSinceEpoch / 1000).round();
  }

  String formatted({String? languageCode, bool week = true}) {
    final localDateTime = toLocal();
    final lang = languageCode ?? LocaleSettings.currentLocale.languageCode;
    if (week) {
      return DateFormat('yMMMMEEEEd', lang).format(localDateTime);
    } else {
      return DateFormat('yMMMMd', lang).format(localDateTime);
    }
  }

  String get yearMonth {
    return DateFormat('y-MM', 'zh').format(toLocal());
  }

  String get ymdhm {
    return DateFormat.yMd('zh').add_Hm().format(toLocal());
  }

  String get ymd {
    return DateFormat.yMd('zh').format(toLocal());
  }

  String get yyyyMMdd {
    return DateFormat('yyyy-MM-dd').format(toLocal());
  }
}
