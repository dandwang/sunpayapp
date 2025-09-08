import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/overlays.dart';

extension WidgetRefExtension on WidgetRef {
  void checkAsyncError(List<ProviderListenable<AsyncValue>> providers) {
    for (final provider in providers) {
      listenManual(provider, (_, asyncValue) {
        if (asyncValue.hasError) {
          showErrorToast(asyncValue.error!);
        }
      });
    }
  }
}
