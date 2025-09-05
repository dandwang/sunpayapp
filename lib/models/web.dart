import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'web.freezed.dart';

@freezed
abstract class WebInfo with _$WebInfo {
  const WebInfo._();

  const factory WebInfo({
    String? title,
    String? url,
    String? html,
    Color? backgroundColor,
  }) = _WebInfo;

  // WORKROUND: GoRouter requires the extra data is serializable when it is stored in browser
  Map<String, Object?> toJson() => {};
}
