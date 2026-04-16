import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:path_provider/path_provider.dart';

part 'models.g.dart';
part 'models.freezed.dart';

/// 自定义主题数据
class AppThemeData {

  /// 主题简介
  final AppThemeItem summary;
  String? get code => summary.code;
  String get version => summary.version;
  
  /// 主题模式light/dark
  final ThemeMode themeMode;

  /// 主题数据
  final ThemeData themeData;

  /// Color Scheme
  final ColorSchemeExtensions _colorSchemeExtensions;
  ColorSchemeExtensions get colorSchemeExtensions => _colorSchemeExtensions;
  ColorScheme get colorScheme => themeData.colorScheme;

  /// 初始化
  AppThemeData({
    required this.summary,
    required this.themeMode,
    required this.themeData,
    ColorSchemeExtensions? colorSchemeExtensions,
  }) : _colorSchemeExtensions =
           colorSchemeExtensions ??
           ColorSchemeExtensions(
             colorScheme: themeData.colorScheme,
             inverseSurfaceContainer: const Color(0xFFF5F5F5),
           );

  /// 系统主题
  factory AppThemeData.system({ThemeMode themeMode = .light}) {
    final colorScheme = themeMode == .dark ? _systemDark : _systemLight;
    return AppThemeData(
      summary: AppThemeItem.system,
      themeData: _fromColorScheme(colorScheme),
      themeMode: themeMode,
    );
  }

  /// 本地配置
  factory AppThemeData.fromJson(
    Map json, {
    required AppThemeItem summary,
    required ThemeMode themeMode,
  }) {
    final Brightness brightness = themeMode == .dark ? .dark : .light;
    final colorScheme = ColorScheme.fromSeed(
      // 基础属性
      brightness: brightness,
      seedColor: _color(json, 'seedColor'),

      // 主色系
      primary: _tryColor(json, 'primary'),
      onPrimary: _tryColor(json, 'onPrimary'),
      primaryContainer: _tryColor(json, 'primaryContainer'),
      onPrimaryContainer: _tryColor(json, 'onPrimaryContainer'),

      // 次要色系
      secondary: _tryColor(json, 'secondary'),
      onSecondary: _tryColor(json, 'onSecondary'),
      secondaryContainer: _tryColor(json, 'secondaryContainer'),
      onSecondaryContainer: _tryColor(json, 'onSecondaryContainer'),

      // 第三色系（可选，用于强调）
      tertiary: _tryColor(json, 'tertiary'),
      onTertiary: _tryColor(json, 'onTertiary'),
      tertiaryContainer: _tryColor(json, 'tertiaryContainer'),
      onTertiaryContainer: _tryColor(json, 'onTertiaryContainer'),

      // 错误色系
      error: _tryColor(json, 'error'),
      onError: _tryColor(json, 'onError'),
      errorContainer: _tryColor(json, 'errorContainer'),
      onErrorContainer: _tryColor(json, 'onErrorContainer'),

      // 表面色系
      surface: _tryColor(json, 'surface'),
      onSurface: _tryColor(json, 'onSurface'),
      onSurfaceVariant: _tryColor(json, 'onSurfaceVariant'),
      surfaceContainerLowest: _tryColor(json, 'surfaceContainerLowest'),
      surfaceContainerLow: _tryColor(json, 'surfaceContainerLow'),
      surfaceContainer: _tryColor(json, 'surfaceContainer'),
      surfaceContainerHigh: _tryColor(json, 'surfaceContainerHigh'),
      surfaceContainerHighest: _tryColor(json, 'surfaceContainerHighest'),

      // 轮廓和阴影
      outline: _tryColor(json, 'outline'),
      outlineVariant: _tryColor(json, 'outlineVariant'),
      shadow: _tryColor(json, 'shadow'),
      scrim: _tryColor(json, 'scrim'),

      // 反色（通常不推荐自定义，但保留）
      inverseSurface: _tryColor(json, 'inverseSurface'),
      onInverseSurface: _tryColor(json, 'onInverseSurface'),
      inversePrimary: _tryColor(json, 'inversePrimary'),

      // 固定色（用于 Surface 上的特定元素）
      surfaceTint: _tryColor(json, 'surfaceTint'),
    );
    final colorSchemeExtensions = ColorSchemeExtensions(
      colorScheme: colorScheme,
      scaffoldGradientBeginColor: _tryColor(json, 'scaffoldGradientBeginColor'),
      scaffoldGradientEndColor: _tryColor(json, 'scaffoldGradientEndColor'),
      inverseSurfaceContainer: _tryColor(json, 'inverseSurfaceContainer')
    );
    return AppThemeData(
      summary: summary,
      themeMode: themeMode,
      themeData: _fromColorScheme(colorScheme),
      colorSchemeExtensions: colorSchemeExtensions
    );
  }

  static TextButtonThemeData _textButtonThemeData(ColorScheme colorScheme) {
    return TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: colorScheme.onSurface,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),
    );
  }

  static FilledButtonThemeData _filledButtonThemeData(ColorScheme colorScheme) {
    return FilledButtonThemeData(
      style: FilledButton.styleFrom(
        foregroundColor: colorScheme.onPrimary,
        backgroundColor: colorScheme.primary,
        disabledForegroundColor: Colors.white,
        disabledBackgroundColor: const Color(0xFFC5C5C5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),
    );
  }

  static OutlinedButtonThemeData _outlinedButtonThemeData(ColorScheme colorScheme) {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: colorScheme.primary,
        side: BorderSide(color: colorScheme.primary),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
      ),
    );
  }

  static InputDecorationTheme _inputDecorationTheme(ColorScheme colorScheme) {
    return const InputDecorationTheme(
      hintStyle: TextStyle(color: Color(0xFFC5C5C5)),
      border: OutlineInputBorder(
        borderSide: BorderSide(width: 0, style: BorderStyle.none),
      ),
    );
  }
  
  static ListTileThemeData _listTileThemeData(ColorScheme colorScheme) {
    return const ListTileThemeData(
      titleTextStyle: TextStyle(
        color: Colors.black,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
      subtitleTextStyle: TextStyle(
        color: Color(0xFF797979),
        fontSize: 12,
        fontWeight: FontWeight.w400,
      ),
      leadingAndTrailingTextStyle: TextStyle(
        color: Colors.black,
        fontSize: 13,
        fontWeight: FontWeight.w400,
      ),
    );
  }

  static DropdownMenuThemeData _dropdownMenuThemeData(ColorScheme colorScheme) {
    return const DropdownMenuThemeData(
      menuStyle: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(Color(0xFFF8F8F8)),
        maximumSize: WidgetStatePropertyAll(Size.infinite),
      ),
    );
  }

  static TextTheme _textThemeData(ColorScheme colorScheme) {
    return TextTheme(
      titleLarge: TextStyle(
        fontSize: 24,
        color: colorScheme.onSurface,
        fontWeight: FontWeight.bold,
      ),
      titleMedium: TextStyle(
        fontSize: 20,
        color: colorScheme.onSurface,
        fontWeight: FontWeight.bold,
      ),
      titleSmall: TextStyle(
        fontSize: 16,
        color: colorScheme.onSurface,
        fontWeight: FontWeight.bold,
      ),
      bodyLarge: TextStyle(fontSize: 18, color: colorScheme.onSurface),
      bodyMedium: TextStyle(fontSize: 16, color: colorScheme.onSurface),
      bodySmall: TextStyle(fontSize: 14, color: colorScheme.onSurface),
      labelLarge: TextStyle(fontSize: 18, color: colorScheme.onSurface),
      labelMedium: TextStyle(fontSize: 16, color: colorScheme.onSurface),
      labelSmall: TextStyle(fontSize: 14, color: colorScheme.onSurface),
    );
  }

  /// 根据[ColorScheme]配置[ThemeData]
  static ThemeData _fromColorScheme(ColorScheme colorScheme) {
    final ThemeMode themeMode = colorScheme.brightness == .dark
        ? .dark
        : .light;
    final themeData = themeMode == .dark ? ThemeData.light() : ThemeData.dark();
    return themeData.copyWith(
      scaffoldBackgroundColor: colorScheme.surface, 
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      colorScheme: colorScheme,
      textButtonTheme: _textButtonThemeData(colorScheme),
      filledButtonTheme: _filledButtonThemeData(colorScheme),
      outlinedButtonTheme: _outlinedButtonThemeData(colorScheme),
      inputDecorationTheme: _inputDecorationTheme(colorScheme),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colorScheme.primary,
        refreshBackgroundColor: colorScheme.surface
      ),
      listTileTheme: _listTileThemeData(colorScheme),
      dropdownMenuTheme: _dropdownMenuThemeData(colorScheme),
      textTheme: _textThemeData(colorScheme),
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainer
      ),
      appBarTheme: const AppBarTheme(centerTitle: true,)
    );
  }

  /// 系统浅色配置
  static final ColorScheme _systemLight = ColorScheme.fromSeed(
    seedColor: const Color(0xFF8DC666),
    primary: const Color(0xFF8DC666),
    surface: const Color(0xFFFBFBFB),
    surfaceContainer: Colors.white,
    surfaceContainerLow: const Color(0xFFF5F5F5),
    surfaceContainerHigh: Colors.white,
    onPrimary: Colors.white,
    onSurface: Colors.black,
    onSurfaceVariant: const Color(0xFF333333),
    inverseSurface: Colors.white,
  );

  /// 系统深色配置
  static final ColorScheme _systemDark = ColorScheme.fromSeed(
    seedColor: const Color(0xFF8DC666),
    primary: const Color(0xFF8DC666),
    surface: Colors.white,
    surfaceContainer: const Color(0xFFF5F5F5),
    surfaceContainerLow: const Color(0xFFF5F5F5),
    surfaceContainerHigh: Colors.white,
    onPrimary: Colors.white,
    onSurface: Colors.black,
    onSurfaceVariant: const Color(0xFF333333),
    inverseSurface: const Color(0xFFF5F5F5),
  );
}

/// 自定义Color Scheme拓展
class ColorSchemeExtensions {
  ColorSchemeExtensions({
    required ColorScheme colorScheme,
    Color? scaffoldGradientBeginColor,
    Color? scaffoldGradientEndColor,
    Color? darkTextColor,
    Color? darkGreyTextColor,
    Color? greyTextColor,
    Color? lightGreyTextColor,
    Color? lightTextColor,
    Color? inverseSurfaceContainer
  }): 
    scaffoldGradientEndColor = scaffoldGradientEndColor ?? colorScheme.surface,
    scaffoldGradientBeginColor = scaffoldGradientBeginColor ?? colorScheme.surface,
    inverseSurfaceContainer = inverseSurfaceContainer ?? colorScheme.surfaceContainer,
    darkTextColor = darkTextColor ?? colorScheme.onSurface,
    darkGreyTextColor = darkTextColor ?? colorScheme.onSurface,
    greyTextColor = darkTextColor ?? colorScheme.onSurface,
    lightGreyTextColor = darkTextColor ?? colorScheme.onSurface,
    lightTextColor = lightTextColor ?? colorScheme.onSurface;

  //######################### 自定义颜色BEGIN #########################

  /// 用于设置[Scaffold]背景渐变色, 默认使用[ColorScheme.surface]
  final Color scaffoldGradientBeginColor;
  final Color scaffoldGradientEndColor;

  /// [ColorScheme.surfaceContainer]反色调
  final Color inverseSurfaceContainer;

  /// 自定义[ColorScheme.surfaceContainer]上的文字颜色, 
  /// 如果未配置, 使用[ColorScheme.onSurface]
  final Color darkTextColor;
  final Color darkGreyTextColor;
  final Color greyTextColor;
  final Color lightGreyTextColor;
  final Color lightTextColor;

  //#########################  自定义颜色END  #########################
}

/// 主题资源Bundle
class ThemeAssetBundle extends CachingAssetBundle {
  final String? themeName;

  ThemeAssetBundle(this.themeName);

  @override
  Future<ByteData> load(String key) async {
    if (themeName == null || themeName!.isEmpty) {
      return rootBundle.load(key);
    }
    final appDocumentsDir = await getApplicationDocumentsDirectory();
    File assetFile = File('${appDocumentsDir.path}/themes/$themeName/$key');
    final assetFileExists = await assetFile.exists();
    if (!assetFileExists) {
      return rootBundle.load(key);
    }
    final bytes = await assetFile.readAsBytes();
    return ByteData.sublistView(bytes);
  }
}

@freezed
sealed class AppThemeItem with _$AppThemeItem {
  const AppThemeItem._();

  const factory AppThemeItem({
    int? id,
    String? code,
    String? description,
    required bool enabled,
    String? icon,
    required String name,
    required String scopes,
    required String linkUrl,
    @JsonKey(name: 'defaultTheme', defaultValue: false) required bool isDefault,
    @JsonKey(name: 'publishVer') required String version
  }) = _AppThemeItem;

  factory AppThemeItem.fromJson(Map<String, dynamic> json) => _$AppThemeItemFromJson(json);

  static const AppThemeItem system = AppThemeItem(
    enabled: true,
    name: '系统皮肤',
    scopes: '0',
    linkUrl: '',
    version: '1.0.0',
    isDefault: false
  );
  bool get isSystem => id == null && name == '系统皮肤';
}

Color _color(dynamic json, String key, {Color defaultColor = Colors.white}) {
  final value = json['colors'][key];
  if (value == null) {
    return defaultColor;
  }
  final colorValue = int.tryParse(value);
  if (colorValue == null) {
    return defaultColor;
  }
  return Color(colorValue);
}

Color? _tryColor(dynamic json, String key) {
  if (json == null) {
    return null;
  }
  final value = json['colors'][key];
  if (value == null) {
    return null;
  }
  final colorValue = int.tryParse(value);
  if (colorValue == null) {
    return null;
  }
  return Color(colorValue);
}