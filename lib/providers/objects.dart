import 'package:country_code_picker/country_code_picker.dart'
    as country_code_picker;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../utils/logger.dart';

part 'objects.g.dart';

enum CountryCodeClan { selected }

@riverpod
class CountryCode extends _$CountryCode {
  @override
  country_code_picker.CountryCode? build(CountryCodeClan clan) {
    logRef(ref, 'CountryCodeProvider $clan');
    return switch (clan) {
      CountryCodeClan.selected => country_code_picker.CountryCode(
        dialCode: '+84',
      ),
    };
  }

  void set(country_code_picker.CountryCode? value) {
    state = value;
  }
}
