import 'package:freezed_annotation/freezed_annotation.dart';

part 'receive_qrcode.freezed.dart';
part 'receive_qrcode.g.dart';

enum ReceiveQrcode {
  personal(type: 'RCP'),
  bakong(type: 'BKT');

  final String type;
  const ReceiveQrcode({required this.type});
  factory ReceiveQrcode.fromString(String type) =>
      ReceiveQrcode.values.firstWhere((x) => x.type == type);
}

@freezed
abstract class ParsedQrcode with _$ParsedQrcode {
  const ParsedQrcode._();

  factory ParsedQrcode({
    required String code,
    required String type,
    @JsonKey(name: 'dataObj') required ParsedQrcodeTransfer transfer,
  }) = _ParsedQrcode;

  factory ParsedQrcode.fromJson(Map<String, dynamic> json) => _$ParsedQrcodeFromJson(json);

  // ReceiveType get receiveType {
  //   return ReceiveType.fromString(type);
  // }

  // Coin? get transferCoin {
  //   switch (transfer.coinCode) {
  //     case 'USD':
  //       return Coin.usd;
  //     case 'USDT':
  //       return Coin.usdt;
  //     default:
  //       return null;
  //   }
  // }
}

@freezed
abstract class ParsedQrcodeTransfer with _$ParsedQrcodeTransfer {
  const ParsedQrcodeTransfer._();

  factory ParsedQrcodeTransfer({
    required String userId,
    String? amount,
    @JsonKey(name: 'symbol') String? coinCode,
  }) = _ParsedQrcodeTransfer;

  factory ParsedQrcodeTransfer.fromJson(Map<String, dynamic> json) =>
      _$ParsedQrcodeTransferFromJson(json);
}
