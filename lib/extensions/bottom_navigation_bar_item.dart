import 'package:flutter/widgets.dart';

extension BottomNavigationBarItemExtension on BottomNavigationBarItem {
  static final Map<BottomNavigationBarItem, String> _itemIds = {};

  BottomNavigationBarItem withId(String id) {
    _itemIds[this] = id;
    return this;
  }

  String? get id => _itemIds[this];
}
