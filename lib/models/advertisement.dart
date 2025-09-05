import 'package:freezed_annotation/freezed_annotation.dart';

part 'advertisement.freezed.dart';
part 'advertisement.g.dart';

@freezed
abstract class Advertisement with _$Advertisement {
  const Advertisement._();

  factory Advertisement({
    required int id,
    required int type,
    required List<String> images,
    String? jumpUrl,
    String? title,
    String? content,
  }) = _Advertisement;

  factory Advertisement.fromJson(Map<String, dynamic> json) =>
      _$AdvertisementFromJson(json);

  String get imageUrl => images[0];
}
