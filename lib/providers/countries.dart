import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/thunes.dart';

part 'countries.g.dart';

enum ThunesCountryClan { nationality }

@riverpod
class ThunesCountry extends _$ThunesCountry {
  @override
  ThunesCountryCode? build(ThunesCountryClan clan) {
    return switch (clan) {
      ThunesCountryClan.nationality => ThunesCountryCode.china,
    };
  }

  void set(ThunesCountryCode? value) {
    state = value;
  }
}
