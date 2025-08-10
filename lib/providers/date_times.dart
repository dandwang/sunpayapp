import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'date_times.g.dart';

enum DateTimeClan { thunesPayerBirthday }

@riverpod
class AppDateTime extends _$AppDateTime {
  @override
  DateTime? build(DateTimeClan clan) {
    return null;
  }

  void set(DateTime? value) {
    state = value;
  }
}
