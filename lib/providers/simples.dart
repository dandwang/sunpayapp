import '../common/providers/values.dart';

enum SimpleValueType {
  shouldReloadWebView;

  String get id => '$runtimeType.$name';
}

final shouldReloadWebViewProvider = valueProvider<bool>(
  SimpleValueType.shouldReloadWebView.id,
  initialValue: false,
);
