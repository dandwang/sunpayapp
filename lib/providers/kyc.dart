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

final kycCardNumberErrorProvider = nullableValueProvider<String>(
  'kycCardNumberError',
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

  void clear() {
    state = [null, null, null];
  }
}