import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';

VoidCallback debouncedHandler(
  String tag,
  VoidCallback callback, {
  Duration duration = const Duration(milliseconds: 500),
}) => () {
  EasyDebounce.debounce(tag, duration, callback);
};
