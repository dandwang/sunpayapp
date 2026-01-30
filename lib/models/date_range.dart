import '../extensions/date_time.dart';
import '../i18n/strings.g.dart';

sealed class DateRange {
  static const all = 'all';
  static const oneMonth = 'oneMonth';
  static const threeMonth = 'threeMonth';
  static const halfYear = 'halfYear';
  static const oneYear = 'oneYear';
  static const custom = 'custom';

  String get id => switch (this) {
        DateRangeAll() => all,
        DateRangeOneMonth() => oneMonth,
        DateRangeThreeMonth() => threeMonth,
        DateRangeHalfYear() => halfYear,
        DateRangeOneYear() => oneYear,
        DateRangeCustom() => custom,
      };

  DateTime? get start => switch (this) {
        DateRangeAll() => null,
        DateRangeOneMonth() =>
          DateTime.now().subtract(const Duration(days: 30)),
        DateRangeThreeMonth() =>
          DateTime.now().subtract(const Duration(days: 90)),
        DateRangeHalfYear() =>
          DateTime.now().subtract(const Duration(days: 183)),
        DateRangeOneYear() =>
          DateTime.now().subtract(const Duration(days: 365)),
        DateRangeCustom(:final startDate) => startDate,
      };
  DateTime? get end => switch (this) {
        DateRangeAll() => null,
        DateRangeCustom(:final endDate) => endDate,
        _ => DateTime.now(),
      };

  String get title => switch (this) {
        DateRangeAll() => t.dateTime.noFilter,
        DateRangeOneMonth() => t.dateTime.month,
        DateRangeThreeMonth() => t.dateTime.threeMonth,
        DateRangeHalfYear() => t.dateTime.halfYear,
        DateRangeOneYear() => t.dateTime.year,
        DateRangeCustom() =>
          '${start?.yearMonth ?? ""} - ${end?.yearMonth ?? ""}',
      };

  bool get isCustom => id == custom;

  bool get hasValue => start != null && end != null;

  bool get isNull => start == null && end == null;

  bool isSame(DateRange other) {
    return other.start == start && other.end == end;
  }

  DateRangeCustom toDateRangeCustom() {
    return .new(
      startDate: start,
      endDate: end,
    );
  }
}

class DateRangeAll extends DateRange {}

class DateRangeOneMonth extends DateRange {}

class DateRangeThreeMonth extends DateRange {}

class DateRangeHalfYear extends DateRange {}

class DateRangeOneYear extends DateRange {}

class DateRangeCustom extends DateRange {
  final DateTime? startDate;
  final DateTime? endDate;

  DateRangeCustom({this.startDate, this.endDate});
}
