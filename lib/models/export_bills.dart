import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../utils/colors.dart';
import '../i18n/strings.g.dart';
import '../common/json_converters.dart';

part 'export_bills.freezed.dart';
part 'export_bills.g.dart';

/// 导出账单列表
@freezed
abstract class ExportBills with _$ExportBills {
  const ExportBills._();

  factory ExportBills({
    // 账单列表
    @Default([])
    List<ExportBillsInfo> items,
  }) = _ExportBills;

  factory ExportBills.fromJson(Map<String, dynamic> json) => _$ExportBillsFromJson(json);
}

/// 导出账单详情
@freezed
abstract class ExportBillsInfo with _$ExportBillsInfo {
  const ExportBillsInfo._();

  factory ExportBillsInfo({
    // 创建时间
    @EpochDateTimeConverter()
    required DateTime createTime,
    // 开始时间
    @EpochDateTimeConverter()
    required DateTime startTime,
    // 截止时间
    @EpochDateTimeConverter()
    required DateTime endTime,
    // 币种
    String? currencyCode,
    // 邮箱
    String? email,
    // 导出记录编码
    String? exportCode,
    // 导出类型
    String? exportType,
    // 手机号
    String? phone,
    // 状态(INIT:初始化;UPLOADED:导出文件已上传至云服务;SEND:已发送给用户;BUILD_FAIL:生成导出文件失败;UPLOAD_FAIL:上传文件失败;SEND_FAIL:发送给用户失败;)
    String? status,
    // 用户编码
    String? userCode,
  }) = _ExportBillsInfo;

  factory ExportBillsInfo.fromJson(Map<String, dynamic> json) => _$ExportBillsInfoFromJson(json);

  Color get statusColor => switch(status) {
    'UPLOADED' => AppColors.orange,
    'SEND' => AppColors.green,
    'BUILD_FAIL' || 'SEND_FAIL' || 'UPLOAD_FAIL'=> AppColors.red,
    _ => AppColors.grey77,
  };

  String get statusText => t.exportBills.status[status] ?? '--';
}