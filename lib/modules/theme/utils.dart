import 'dart:io';
import 'dart:convert';
import 'package:archive/archive_io.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import './models.dart';

/// Theme Manager
class ThemeHelper {
  const ThemeHelper._();
  static const ThemeHelper shared = ThemeHelper._();

  /// 下载主题
  ///
  /// [url]: 主题下载地址
  ///
  /// [code]: 主题保存文件夹名称
  Future<void> download({required String url, required String code}) async {
    final appDocumentsDir = await getApplicationDocumentsDirectory();
    final themesDir = Directory('${appDocumentsDir.path}/themes');
    await themesDir.create(recursive: true);
    final zipFilePath = '${themesDir.path}/$code.zip';
    await Dio().download(url, zipFilePath);
    await extractFileToDisk(zipFilePath, themesDir.path);
    File(zipFilePath).delete();
  }

  /// 主题是否存在
  ///
  /// [name]: 主题文件夹名称, 与下载名称一致
  Future<bool> exists(String name) async {
    final appDocumentsDir = await getApplicationDocumentsDirectory();
    final themeDir = Directory('${appDocumentsDir.path}/themes/$name');
    return await themeDir.exists();
  }

  /// 异步加载主题
  /// 
  /// 当[name]为`null`时, 加载默认配置. 当[name]不为`null`时, 从沙盒中加载配置.
  /// 
  /// 设置[mode]可以加载深色/浅色配置, 默认浅色配置
  Future<AppThemeData> load(
    AppThemeItem? theme, {
    required ThemeMode mode,
    bool forceUpdate = false,
  }) async {
    if (theme == null || theme.code == null) {
      return AppThemeData.system(themeMode: mode);
    }

    /// download theme if doesn't exists.
    final shouldDonwload = await exists(theme.code!);
    if (!shouldDonwload || forceUpdate) {
      await download(
        url: theme.linkUrl,
        code: theme.code!,
      );
    }

    final appDocumentsDir = await getApplicationDocumentsDirectory();
    File file = File('${appDocumentsDir.path}/themes/${theme.code}/config.json');
    final fileExists = await file.exists();
    if (!fileExists) {
      return AppThemeData.system(themeMode: mode);
    }
    final bytes = await file.readAsBytes();
    String jsonString = utf8.decode(bytes);
    Map<String, dynamic> json = jsonDecode(jsonString);
    return AppThemeData.fromJson(json, summary: theme, themeMode: mode);
  }
}

