import 'package:country_code_picker/country_code_picker.dart'
    as country_code_picker;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../utils/logger.dart';

part 'objects.g.dart';

enum CountryCodeFamilies { selected }

@riverpod
class CountryCode extends _$CountryCode {
  @override
  country_code_picker.CountryCode? build(CountryCodeFamilies families) {
    logRef(ref, 'CountryCodeProvider $families');
    return switch (families) {
      CountryCodeFamilies.selected => country_code_picker.CountryCode(
        dialCode: '+84',
      ),
    };
  }

  void set(country_code_picker.CountryCode? value) {
    state = value;
  }
}
