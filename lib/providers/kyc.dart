import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../common/providers/values.dart';
import '../common/regular_expressions.dart';
import '../i18n/strings.g.dart';
import '../models/kyc.dart';
import '../providers/dio.dart';

part 'kyc.g.dart';

final kycFirstNameErrorProvider = nullableValueProvider<String>(
  'kycFirstNameError',
);
final kycLastNameErrorProvider = nullableValueProvider<String>(
  'kycLastNameError',
);

@riverpod
Future<KycData> kycData(Ref ref) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get('/user/center/findKycStatus');
  return KycData.from(response.data['data']);
}

/// 提交KYC认证信息
@riverpod
Future<bool> submitKycAuth(Ref ref, Object userData) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.post('/user/center/addKyc', data: userData);
  return response.data != null && response.data['data'] == true;
}

@riverpod
class KycFirstName extends _$KycFirstName {
  @override
  TextEditingController build(String? initValue) {
    return TextEditingController(text: initValue);
  }

  void set(String text) {
    state.text = text;
  }
}

@riverpod
class KycLastName extends _$KycLastName {
  @override
  TextEditingController build(String? initValue) {
    return TextEditingController(text: initValue);
  }

  void set(String text) {
    state.text = text;
  }
}

@riverpod
class KycCard extends _$KycCard {
  @override
  KycCardType? build(KycCardType? initCardType) {
    return initCardType;
  }

  void set(KycCardType value) {
    state = value;
  }
}

@riverpod
class KycCardNumber extends _$KycCardNumber {
  @override
  TextEditingController build(String? initValue) {
    return TextEditingController(text: initValue);
  }

  void set(String text) {
    state.text = text;
  }
}

@Riverpod(keepAlive: true)
class KycImages extends _$KycImages {
  @override
  List<String?>? build(List<String?>? images) {
    return images;
  }

  void setImage(String? url, {required int index}) {
    switch (index) {
      case 0:
        state = [url, state?[1], state?[2]];
        break;
      case 1:
        state = [state?[0], url, state?[2]];
        break;
      default:
        state = [state?[0], state?[1], url];
    }
  }
}

@riverpod
class KycEnabledNextStep extends _$KycEnabledNextStep {
  @override
  bool build() {
    final kycData = ref.watch(kycDataProvider).value;
    final firstNameC = ref.watch(kycFirstNameProvider(kycData?.firstName));
    final lastNameC = ref.watch(kycLastNameProvider(kycData?.lastName));
    final cardType = ref.watch(kycCardProvider(kycData?.cardType));
    final cardNoC = ref.watch(kycCardNumberProvider(kycData?.cardNunber));
    firstNameC.removeListener(onTextChanged);
    lastNameC.removeListener(onTextChanged);
    cardNoC.removeListener(onTextChanged);
    firstNameC.addListener(onTextChanged);
    lastNameC.addListener(onTextChanged);
    cardNoC.addListener(onTextChanged);
    final firstNameOk = _checkPersonName(firstNameC.text, true, false);
    final lastNameOk = _checkPersonName(lastNameC.text, false, false);
    if (!firstNameOk || !lastNameOk) {
      return false;
    }
    if (cardType == null || cardNoC.text.isEmpty) {
      return false;
    }
    return true;
  }

  void onTextChanged() {
    final kycData = ref.read(kycDataProvider).value;
    final firstNameC = ref.read(kycFirstNameProvider(kycData?.firstName));
    final lastNameC = ref.read(kycLastNameProvider(kycData?.lastName));
    final cardType = ref.read(kycCardProvider(kycData?.cardType));
    final cardNoC = ref.read(kycCardNumberProvider(kycData?.cardNunber));
    final firstNameOk = _checkPersonName(firstNameC.text, true, true);
    final lastNameOk = _checkPersonName(lastNameC.text, false, true);
    if (!firstNameOk || !lastNameOk) {
      state = false;
      return;
    }
    if (cardType == null || cardNoC.text.isEmpty) {
      state = false;
      return;
    }
    state = true;
  }

  bool _checkPersonName(String name, bool isFirstName, bool showError) {
    final errorProvider = isFirstName
        ? kycFirstNameErrorProvider
        : kycLastNameErrorProvider;
    if (name.isEmpty) {
      if (showError) {
        Future(() {
          ref.read(errorProvider.notifier).set(t.error.input.canNotBeEmpty);
        });
      }
      return false;
    }
    const twoSpaces = '  ';
    if (name.trim().contains(twoSpaces)) {
      Future(() {
        ref
            .read(errorProvider.notifier)
            .set(t.error.input.onlyOneSpaceBetweenWords);
      });
      return false;
    }

    if (!regexKhmerLetters.hasMatch(name) &&
        !regexEnglishLetters.hasMatch(name)) {
      Future(() {
        ref.read(errorProvider.notifier).set(t.error.input.onlyEnglishOrKhmer);
      });
      return false;
    } else {
      Future(() {
        ref.read(errorProvider.notifier).set(null);
      });
      return true;
    }
  }
}
