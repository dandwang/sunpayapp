import 'package:flutter/material.dart' show Color;
import 'package:freezed_annotation/freezed_annotation.dart';

part 'web.freezed.dart';

@freezed
abstract class Web with _$Web {
  const Web._();

  const factory Web({
    required String title,
    required String url,
    Color? backgroundColor,
  }) = _Web;

  // WORKROUND: GoRouter requires the extra data is serializable when it is stored in browser
  Map<String, Object?> toJson() => {};
}
