import 'package:easy_debounce/easy_debounce.dart';
import 'package:flutter/material.dart';

VoidCallback debouncedHandler(
  VoidCallback callback, {
  String? id,
  Duration duration = const Duration(milliseconds: 500),
}) => () {
  final tag = id ?? callback.toString();
  EasyDebounce.debounce(tag, duration, callback);
};
