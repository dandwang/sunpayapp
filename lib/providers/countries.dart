import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/thunes.dart' as model;

part 'countries.g.dart';

enum ThunesLanguageCountryClan { nationality, withdraw }

@riverpod
class ThunesLanguageCountry extends _$ThunesLanguageCountry {
  @override
  model.ThunesLanguageCountry? build(ThunesLanguageCountryClan clan) {
    return switch (clan) {
      ThunesLanguageCountryClan.nationality ||
      ThunesLanguageCountryClan.withdraw => model.ThunesLanguageCountry.china,
    };
  }

  void set(model.ThunesLanguageCountry? value) {
    state = value;
  }
}
