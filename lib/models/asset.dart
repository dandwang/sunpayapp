import 'package:freezed_annotation/freezed_annotation.dart';

import 'coin.dart';

part 'asset.freezed.dart';
part 'asset.g.dart';

@freezed
abstract class Asset with _$Asset {
  const Asset._();

  factory Asset({String? code, String? icon, String? balance}) = _Asset;

  factory Asset.fromJson(Map<String, dynamic> json) => _$AssetFromJson(json);

  Coin? toCoin() => switch (code) {
    'USD' => Coin.usd,
    'KHR' => Coin.khr,
    _ => null,
  };
}
