import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'models.dart';
import 'utils.dart';

part 'providers.g.dart';

typedef AppThemeDataWillChange = void Function(AppThemeData before, AppThemeData after);
typedef AppThemeDataChanged = void Function(AppThemeData);

@riverpod
AppThemeData initAppThemeData(Ref ref) => throw UnimplementedError();

/// 主题数据
@Riverpod(keepAlive: true)
class AppTheme extends _$AppTheme {
  @override
  AppThemeData build() {
    return ref.read(initAppThemeDataProvider);
  }

  /// 是否可以切换到改主题
  bool canSwitchTo(AppThemeItem item) {
    if (state.code == item.code) {
      return state.version != item.version;
    }
    return true;
  }

  /// 切换主题
  Future<void> switchTo(
    AppThemeItem? item, {
    AppThemeDataWillChange? willChange,
    AppThemeDataChanged? changed,
  }) async {
    bool forceUpdate = item?.version != state.version;
    final themeData = await ThemeHelper.shared.load(
      item,
      mode: state.themeMode,
      forceUpdate: forceUpdate,
    );
    willChange?.call(state, themeData);
    state = themeData;
    changed?.call(state);
  }
}