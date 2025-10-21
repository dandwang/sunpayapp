
import 'package:freezed_annotation/freezed_annotation.dart';

part 'currency.freezed.dart';
part 'currency.g.dart';

@freezed
abstract class Currency with _$Currency {
  const Currency._();
  factory Currency({
    required int bizNo,
    required int calculateDecimals,
    required String currency,
    required String liveRate,
    String? pic,
    required int displayDecimals,
  }) = _Currency;

  factory Currency.fromJson(Map<String, dynamic> json) => _$CurrencyFromJson(json);
}