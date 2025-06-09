enum ReceiveQrcode {
  personal(type: 'RCP'),
  bakong(type: 'BKT');

  final String type;
  const ReceiveQrcode({required this.type});
  factory ReceiveQrcode.fromString(String type) =>
      ReceiveQrcode.values.firstWhere((x) => x.type == type);
}
