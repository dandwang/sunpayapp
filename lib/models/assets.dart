import 'package:decimal/decimal.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'assets.freezed.dart';
part 'assets.g.dart';

@freezed
abstract class BillAsset with _$BillAsset {
  const BillAsset._();

  factory BillAsset({
    @JsonKey(name: 'currency') required String symbol,
    String? icon,
    @JsonKey(name: 'amount') String? balance,
    @JsonKey(name: 'freezeBalance') String? frozenAmount,
  }) = _BillAsset;

  factory BillAsset.fromJson(Map<String, dynamic> json) =>
      _$BillAssetFromJson(json);

  bool get hasFrozenAmount {
    if (frozenAmount == null || frozenAmount!.isEmpty) return false;
    final decimal = Decimal.tryParse(frozenAmount!);
    if (decimal == null || decimal == Decimal.zero) return false;
    return true;
  }
}

@freezed
abstract class AssetsInfo with _$AssetsInfo {
  const AssetsInfo._();

  factory AssetsInfo({
    required String totalBalance,
    required int displayDecimals,
  }) = _AssetsInfo;

  factory AssetsInfo.fromJson(Map<String, dynamic> json) =>
      _$AssetsInfoFromJson(json);

  // String get displayedBalance {
  //   return Decimal.parse(totalBalance).toStringAsFixed(displayDecimals);
  // }
}
