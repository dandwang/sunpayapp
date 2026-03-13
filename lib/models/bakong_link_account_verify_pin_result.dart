import 'package:freezed_annotation/freezed_annotation.dart';

part 'bakong_link_account_verify_pin_result.freezed.dart';
part 'bakong_link_account_verify_pin_result.g.dart';

/// bakong 关联账户信息
@freezed
abstract class BakongLinkAccountVerifyPinResult with _$BakongLinkAccountVerifyPinResult {
  const BakongLinkAccountVerifyPinResult._();

  factory BakongLinkAccountVerifyPinResult({
    // 手机区号
    String? mobileArea,
    // 	手机号
    String? mobileNo,
    String? sn,
    // 结果 true-成功
    @Default(false)
    bool result,
  }) = _BakongLinkAccountVerifyPinResult;

  factory BakongLinkAccountVerifyPinResult.fromJson(Map<String, dynamic> json) => _$BakongLinkAccountVerifyPinResultFromJson(json);
}