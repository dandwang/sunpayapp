import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../utils/logger.dart';
import 'shared_preferences.dart';

part 'access_token.g.dart';

@riverpod
class AccessToken extends _$AccessToken {
  @override
  String? build() {
    logRef(ref, 'AccessTokenProvider');
    final accessToken = ref.watch(sharedPrefsProvider).accessToken;
    logger.d('AccessTokenProvider init with: $accessToken');
    return accessToken;
  }

  void set(String? value) {
    state = value;
    ref.read(sharedPrefsProvider).saveAccessToken(value);
  }
}
