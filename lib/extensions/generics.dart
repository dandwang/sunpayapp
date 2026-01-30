import 'package:flutter/material.dart';

extension NullCheckExtension<T> on T? {
  bool get isNull => this == null; // 判断是否为 null
  bool get isNotNull => this != null; // 判断是否不为 null
  bool get boolean => this == true; // 判断是否是布尔，并且值为 true

  T or(T other) => this ?? other; // 为 null 返回 other（同类型）
  R? and<R>(R other) => isNull ? null : other; // 不为 null 返回 other（不同类型）
  R? not<R>(R other) => isNull ? other : null; // 为 null 返回 other（不同类型）

  R? let<R>(R? Function(T it) op) => isNull ? null : op(this as T); // 如果是 null 就直接返回 null, 否则返回 op 的结果
  Widget letWidget(Widget Function(T it) op) => isNull ? const SizedBox.shrink() : op(this as T); // 如果是 null 就直接返回 SizedBox.shrink(), 否则返回 op 的结果
  bool letBoolean(bool Function(T it) op) => isNotNull && op(this as T); // 如果是 null 就返回 false, 否则返回 op 的结果
}