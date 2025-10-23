import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../common/json_converters.dart';
import '../../extensions/date_time.dart';
import '../../i18n/strings.g.dart';
import '../../utils/colors.dart';
import '../../utils/constants.dart';
import '../order.dart';
import 'fields.dart';
import 'keys.dart';
import 'triple.dart';

part 'client.freezed.dart';
part 'client.g.dart';

const thunesFiatCurrencyCode = 'USD';

@freezed
abstract class ThunesCountry with _$ThunesCountry {
  const ThunesCountry._();

  const factory ThunesCountry({
    required String countryCode,
    required String countryName,
    String? countryNameCn,
    String? countryNameKm,
    String? countryNameVi,
  }) = _ThunesCountry;

  factory ThunesCountry.fromJson(Map<String, dynamic> json) =>
      _$ThunesCountryFromJson(json);

  static final china = const ThunesCountry(
    countryCode: 'CHN',
    countryName: 'China',
    countryNameCn: '中国',
    countryNameKm: 'ចិន',
    countryNameVi: 'Trung Quốc',
  );

  String get name => switch (LocaleSettings.currentLocale.languageCode) {
    'zh' => countryNameCn ?? countryName,
    'km' => countryNameKm ?? countryName,
    'vi' => countryNameVi ?? countryName,
    _ => countryName,
  };

  bool canBeSearchedBy(String text) {
    final query = text.toLowerCase();
    return countryCode.toLowerCase().contains(query) ||
        name.toLowerCase().contains(query);
  }
}

@freezed
abstract class ThunesContact with _$ThunesContact {
  const ThunesContact._();

  const factory ThunesContact({
    @JsonKey(name: 'templateCode') String? id,
    required String creditInfo,
    required String receiverInfo,
    String? payerInfo,
    required String withdrawCurrencyCode,
    required String withdrawCountryCode,
    required String withdrawCountryName,
    required String withdrawWayId,
    required String withdrawWayName,
  }) = _ThunesContact;

  factory ThunesContact.fromJson(Map<String, dynamic> json) =>
      _$ThunesContactFromJson(json);

  ThunesCredit get credit => ThunesCredit.fromString(creditInfo);
  ThunesBeneficiary get beneficiary =>
      ThunesBeneficiary.fromString(receiverInfo);

  String get beneficiaryFullName => beneficiary.desensitizedFullName;
  String get creditAccount =>
      '$withdrawWayName ${credit.desensitizedRecipient}';
}

@freezed
abstract class ThunesSavedSender with _$ThunesSavedSender {
  const ThunesSavedSender._();

  const factory ThunesSavedSender({
    required String payerInfo,
    required String withdrawWayId,
    required String withdrawWayName,
  }) = _ThunesSavedSender;

  factory ThunesSavedSender.fromJson(Map<String, dynamic> json) =>
      _$ThunesSavedSenderFromJson(json);
}

@freezed
abstract class ThunesRate with _$ThunesRate {
  const ThunesRate._();

  const factory ThunesRate({
    required String calculateRate,
    required String sourceRate,
    required String volatilityRate,
    required String withdrawMaxAmount,
  }) = _ThunesRate;

  factory ThunesRate.fromJson(Map<String, dynamic> json) =>
      _$ThunesRateFromJson(json);
}

@freezed
abstract class ThunesFee with _$ThunesFee {
  const ThunesFee._();

  const factory ThunesFee({
    required String withdrawAmount,
    required String payAmount,
    required String feeAmount,
    required int feeType,
    required String feeValue,
  }) = _ThunesFee;

  factory ThunesFee.fromJson(Map<String, dynamic> json) =>
      _$ThunesFeeFromJson(json);
}

@freezed
abstract class ThunesCurrencyConfig with _$ThunesCurrencyConfig {
  const ThunesCurrencyConfig._();

  const factory ThunesCurrencyConfig({
    required String currencyCode,
    required String document,
    @JsonKey(name: 'enableCountryList')
    required List<ThunesCountryConfig> countries,
  }) = _ThunesCurrencyConfig;

  factory ThunesCurrencyConfig.fromJson(Map<String, dynamic> json) =>
      _$ThunesCurrencyConfigFromJson(json);

  List<DropdownMenuEntry<String>> get countryEntries => countries
      .map(
        (e) => DropdownMenuEntry(
          value: e.countryCode,
          label: e.countryName ?? e.countryCode,
        ),
      )
      .toList();
}

@freezed
abstract class ThunesCountryConfig with _$ThunesCountryConfig {
  const ThunesCountryConfig._();

  const factory ThunesCountryConfig({
    required String countryCode,
    String? countryName,
    @JsonKey(name: 'enableTypeList')
    required List<ThunesWithdrawWayConfig> withdrawWays,
  }) = _ThunesCountryConfig;

  factory ThunesCountryConfig.fromJson(Map<String, dynamic> json) =>
      _$ThunesCountryConfigFromJson(json);

  List<DropdownMenuEntry<String>> get widthwarWayEntries => withdrawWays
      .map(
        (e) =>
            DropdownMenuEntry(value: e.withdrawWayId, label: e.withdrawWayName),
      )
      .toList();
}

@freezed
abstract class ThunesWithdrawWayConfig with _$ThunesWithdrawWayConfig {
  const ThunesWithdrawWayConfig._();

  const factory ThunesWithdrawWayConfig({
    required String withdrawWayId,
    required String withdrawWayName,
    required ThunesWithdrawConfig detail,
  }) = _ThunesWithdrawWayConfig;

  factory ThunesWithdrawWayConfig.fromJson(Map<String, dynamic> json) =>
      _$ThunesWithdrawWayConfigFromJson(json);
}

@freezed
abstract class ThunesWithdrawConfig with _$ThunesWithdrawConfig {
  const ThunesWithdrawConfig._();

  const factory ThunesWithdrawConfig({
    required String creditInfo,
    required String payerInfo,
    required String receiverInfo,
    required String currencyCode,
    required String countryCode,
    required String countryName,
    required String detailConfigCode,
    required int importScale,
    required String withdrawMin,
    required String withdrawMax,
    required String withdrawWayId,
    required String withdrawWayName,
  }) = _ThunesWithdrawConfig;

  factory ThunesWithdrawConfig.fromJson(Map<String, dynamic> json) =>
      _$ThunesWithdrawConfigFromJson(json);

  List<List<ThunesField>> fieldsList({required ThunesFieldType type}) {
    final twoDArrayString = switch (type) {
      ThunesFieldType.credit => creditInfo,
      ThunesFieldType.beneficiary => receiverInfo,
      ThunesFieldType.sender => payerInfo,
    };
    final list = ThunesField.fieldsListFrom2DArrayString(
      type: type,
      twoDArrayString: twoDArrayString,
    );
    if (type == ThunesFieldType.credit) {
      final alipayWithdrawId = isEnvProd ? '3541' : '3460';
      final isAlipay = withdrawWayId == alipayWithdrawId;
      if (isAlipay) {
        // remove email
        list.removeWhere(
          (fields) => fields.contains(const ThunesCreditField(ThunesKey.email)),
        );
      }
    }
    return list;
  }
}

@freezed
abstract class ThunesResponsedOrder with _$ThunesResponsedOrder {
  const ThunesResponsedOrder._();

  const factory ThunesResponsedOrder({
    @JsonKey(name: 'withdrawCode') required String id,
    required String clientSign,
    required String calculateRate,
    required String currency,
    required String feeAmount,
    required String payAmount,
    required String withdrawAmount,
    required String withdrawCurrencyCode,
    @JsonKey(name: 'createTime')
    @EpochDateTimeConverter()
    required DateTime createdDate,
  }) = _ThunesResponsedOrder;

  factory ThunesResponsedOrder.fromJson(Map<String, dynamic> json) =>
      _$ThunesResponsedOrderFromJson(json);
}

@freezed
abstract class ThunesOrder extends IOrderDetailView with _$ThunesOrder {
  const ThunesOrder._();

  const factory ThunesOrder({
    @JsonKey(name: 'withdrawCode') required String id,
    required String billCode,
    required String status,
    required String statusStr,
    required String creditInfo,
    required String payerInfo,
    required String receiverInfo,
    required String payAmount,
    required String feeAmount,
    required int feeType,
    String? feeValue,
    required String withdrawAmount,
    required String withdrawCountryCode,
    String? withdrawCountryName,
    required String withdrawCurrencyCode,
    required String withdrawWayName,
    @JsonKey(name: 'createTime')
    @EpochDateTimeConverter()
    required DateTime createdDate,
    @JsonKey(name: 'completeTime')
    @EpochDateTimeConverter()
    DateTime? completedDate,
  }) = _ThunesOrder;

  factory ThunesOrder.fromJson(Map<String, dynamic> json) =>
      _$ThunesOrderFromJson(json);

  ThunesCredit get credit => ThunesCredit.fromString(creditInfo);
  ThunesBeneficiary get beneficiary =>
      ThunesBeneficiary.fromString(receiverInfo);
  ThunesSender get sender => ThunesSender.fromString(payerInfo);

  String get countryCurrency =>
      '${withdrawCountryName ?? ""} | $withdrawCurrencyCode';
  String get wayAndName => '$withdrawWayName | ${beneficiary.fullName}';

  String get localizedStatusText =>
      t.bill.statuses['bill_fiat_withdraw_$status'] ?? '';
  Color get statusColor => switch (status) {
    'refunded' => AppColors.green,
    'init' ||
    'wait_pay' ||
    'paying' ||
    'wait_withdraw' ||
    'withdrawing' => AppColors.orange,
    _ => AppColors.grey77,
  };
  Color get amountColor => switch (status) {
    'refunded' => AppColors.green,
    'init' ||
    'wait_pay' ||
    'paying' ||
    'wait_withdraw' ||
    'withdrawing' => AppColors.orange,
    _ => AppColors.red,
  };
  String get amountPrefix => switch (status) {
    'refunded' => '+',
    _ => '-',
  };

  // implement IOrderDetailView
  @override
  Widget? buildTitle() {
    return Column(
      children: [
        Image.asset('assets/thunes_order.png'),
        const SizedBox(height: 2),
        Text(t.thunes.self),
        Text.rich(
          TextSpan(
            text: '$amountPrefix$payAmount',
            style: TextStyle(
              color: amountColor,
              fontSize: 32,
              fontWeight: FontWeight.w600,
            ),
            children: [
              const WidgetSpan(child: SizedBox(width: 4)),
              const TextSpan(
                text: thunesFiatCurrencyCode,
                style: TextStyle(color: AppColors.text2, fontSize: 16),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  List<OrderDetailItem>? detailItems() {
    return [
      OrderDetailItem(t.costOfLiving.taskType, t.thunes.self),
      OrderDetailItem(t.bill.status, localizedStatusText),
      OrderDetailItem(t.bill.bizNo, id, copyText: id),
      OrderDetailItem(t.thunes.billId, billCode, copyText: id),
      OrderDetailItem(t.thunes.account, credit.recipient ?? '--'),
      OrderDetailItem(
        t.thunes.countryOrRegion,
        withdrawCountryName ?? withdrawCountryCode,
      ),
      OrderDetailItem(t.thunes.bankOrWallet, withdrawWayName),
      OrderDetailItem(t.thunes.payCurrency, thunesFiatCurrencyCode),
      OrderDetailItem(t.thunes.payAmount, payAmount),
      OrderDetailItem(t.thunes.fee, '$feeAmount $thunesFiatCurrencyCode'),
      OrderDetailItem(t.thunes.arrivalCurrency, withdrawCurrencyCode),
      OrderDetailItem(t.thunes.arrivalAmount, withdrawAmount),
      OrderDetailItem(t.thunes.receiver, beneficiary.fullName),
      OrderDetailItem(t.thunes.payer, sender.fullName),
      OrderDetailItem(t.thunes.orderedDate, createdDate.ymdhm),
      OrderDetailItem(t.thunes.completedDate, completedDate?.ymdhm ?? '--'),
    ];
  }
}
