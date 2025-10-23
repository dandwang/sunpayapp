import 'package:freezed_annotation/freezed_annotation.dart';

class EpochDateTimeConverter implements JsonConverter<DateTime, int> {
  const EpochDateTimeConverter();

  @override
  DateTime fromJson(int json) => DateTime.fromMillisecondsSinceEpoch(json);

  @override
  int toJson(DateTime object) => object.millisecondsSinceEpoch;
}

class ISO8601DateTimeConverter implements JsonConverter<DateTime, String> {
  const ISO8601DateTimeConverter();

  @override
  DateTime fromJson(String json) =>
      DateTime.tryParse(json) ?? DateTime.fromMillisecondsSinceEpoch(0);

  @override
  String toJson(DateTime object) => object.toIso8601String();
}

class BoolConverter implements JsonConverter<bool, int> {
  const BoolConverter();

  @override
  bool fromJson(int json) => json != 0;

  @override
  int toJson(bool object) => object ? 1 : 0;
}
