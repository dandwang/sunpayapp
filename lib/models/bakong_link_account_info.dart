import 'package:freezed_annotation/freezed_annotation.dart';

part 'bakong_link_account_info.freezed.dart';
part 'bakong_link_account_info.g.dart';

/// bakong 关联账户信息
@freezed
abstract class BakongLinkAccountInfo with _$BakongLinkAccountInfo {
  const BakongLinkAccountInfo._();

  factory BakongLinkAccountInfo({
    // pin设置状态 true-已设置
    @Default(false)
    bool pinStatus,
    // 关联状态 true-已关联
    @Default(false)
    bool linkStatus,
    // kyc状态 true-已完成kyc认证
    @Default(false)
    bool kycStatus,
  }) = _BakongLinkAccountInfo;

  factory BakongLinkAccountInfo.fromJson(Map<String, dynamic> json) => _$BakongLinkAccountInfoFromJson(json);
}