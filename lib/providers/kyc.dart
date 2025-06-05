import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sunpay/models/kyc.dart';
import 'package:sunpay/providers/dio.dart';

part 'kyc.g.dart';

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
  String build(String? initValue) {
    return initValue ?? '';
  }

  void set(String text) {
    state = text;
  }
}

@riverpod
class KycLastName extends _$KycLastName {
  @override
  String build(String? initValue) {
    return initValue ?? '';
  }

  void set(String text) {
    state = text;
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
  String build(String? initValue) {
    return initValue ?? '';
  }

  void set(String text) {
    state = text;
  }
}

@riverpod
class KycImages extends _$KycImages {
  @override
  List<String?>? build(List<String?>? images) {
    return images;
  }

  void setImage(String? url, { required int at }) {
    if (at == 0) {
      state = [url, state?[1]];
    } else {
      state = [state?[0], url];
    }
  }
}