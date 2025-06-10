import 'package:flutter/services.dart';

final decimalTextInputFormatter = FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d*$'));