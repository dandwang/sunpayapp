import 'package:intl/intl.dart';
import 'package:jiffy/jiffy.dart';

import '../i18n/strings.g.dart';

extension DateTimeExtension on DateTime {
  DateTime min(DateTime? other) {
    return other?.isBefore(this) == true ? other! : this;
  }

  DateTime max(DateTime? other) {
    return other?.isAfter(this) == true ? other! : this;
  }

  bool isSame(DateTime? other) {
    return other == this;
  }

  int get secondsSinceEpoch {
    return (microsecondsSinceEpoch / 1000).round();
  }

  String get formatted {
    return DateFormat.yMd('zh').add_Hms().format(toLocal());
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

  String get yyyyMMdd2 {
    return DateFormat('yyyy.MM.dd').format(toLocal());
  }

  String get yyyyMMddHHmm {
    return DateFormat('yyyy/MM/dd HH:mm').format(toLocal());
  }

  String get yyyyMMddHHmmss {
    return DateFormat('yyyy-MM-dd HH:mm:ss').format(toLocal());
  }

  String get yyyyMMddHHmmss2 {
    return DateFormat('yyyy.MM.dd HH:mm:ss').format(toLocal());
  }

  /// y year
  /// M month
  /// d day
  /// H hour
  /// m minute
  /// s second
  /// S millsecond
  String format(String formatter, [bool padding = true]) {
    String dateText = formatter;
    final width = padding ? 2 : 1;
    final kvs = {
      'y': year,
      'M': month.toString().padLeft(width, '0'),
      'd': day.toString().padLeft(width, '0'),
      'H': hour.toString().padLeft(width, '0'),
      'm': minute.toString().padLeft(width, '0'),
      's': second.toString().padLeft(width, '0'),
      'S': millisecond.toString().padLeft(width + 1, '0'),
    };
    for (final kv in kvs.entries) {
      if (dateText.contains(kv.key)) {
        dateText = dateText.replaceAll(kv.key, kv.value.toString());
      }
    }
    return dateText;
  }

  DateTime get startOfDay {
    return Jiffy.parseFromDateTime(this).startOf(Unit.day).dateTime;
  }

  DateTime get endOfDay {
    return Jiffy.parseFromDateTime(this).endOf(Unit.day).dateTime;
  }

  DateTime get startOfWeek {
    return Jiffy.parseFromDateTime(this).startOf(Unit.week).dateTime;
  }

  DateTime get endOfWeek {
    return Jiffy.parseFromDateTime(this).endOf(Unit.week).dateTime;
  }

  DateTime get startOfMonth {
    return Jiffy.parseFromDateTime(this).startOf(Unit.month).dateTime;
  }

  DateTime get endOfMonth {
    return Jiffy.parseFromDateTime(this).endOf(Unit.month).dateTime;
  }

  DateTime get startOfYear {
    return Jiffy.parseFromDateTime(this).startOf(Unit.year).dateTime;
  }

  DateTime get endOfYear {
    return Jiffy.parseFromDateTime(this).endOf(Unit.year).dateTime;
  }

  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(this);
    final diffInMinutes = difference.inMinutes;
    if (diffInMinutes < 60) {
      return t.dateTime.timeAgo.minutes(minutes: diffInMinutes);
    }
    final diffInHours = difference.inHours;
    if (diffInHours < 24) {
      return t.dateTime.timeAgo.hours(hours: diffInHours);
    }
    return t.dateTime.timeAgo.days(days: difference.inDays);
  }
}
