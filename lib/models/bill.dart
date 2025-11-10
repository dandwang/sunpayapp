import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:jiffy/jiffy.dart';

import '../common/json_converters.dart';
import '../extensions/date_time.dart';
import '../extensions/string.dart';
import '../i18n/strings.g.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';
import '../widgets/text.dart';
import '../widgets/user.dart';
import 'order.dart';

part 'bill.freezed.dart';
part 'bill.g.dart';

enum TransferDirection { iin, out, inout }

enum ExtraTransferType {
  native,
  bakong,
  khqr;

  String localizedName(bool out) => switch (this) {
    native =>
      out ? t.extraTransferType.nativeOut : t.extraTransferType.nativeIn,
    bakong =>
      out ? t.extraTransferType.bakongOut : t.extraTransferType.bakongIn,
    khqr => out ? t.extraTransferType.khqrOut : t.extraTransferType.khqrIn,
  };
}

@freezed
abstract class DailyBills with _$DailyBills {
  const DailyBills._();

  factory DailyBills({required String day, required List<Bill> bills}) =
      _DailyBills;

  factory DailyBills.fromJson(Map<String, dynamic> json) =>
      _$DailyBillsFromJson(json);

  String get dateDescription => Jiffy.parse(day).dateTime.formatted();
}

@freezed
abstract class Bill with _$Bill implements IOrderDetailView {
  const Bill._();

  factory Bill({
    @JsonKey(name: 'bizNo') required String orderId,
    @JsonKey(name: 'transNo') required String txId,
    @JsonKey(name: 'billStatus') required String status,
    required String subType,
    required String amount,
    @JsonKey(name: 'currencyCode') required String symbol,
    String? outAmount,
    @JsonKey(name: 'outCurrencyCode') String? outSymbol,
    @JsonKey(name: 'outSideAccount') String? outAccount,
    @JsonKey(name: 'outSideBankOrCompany') String? outBankOrCompany,
    @JsonKey(name: 'originCurrency') String? originalSymbol,
    @JsonKey(name: 'originAmount') String? originalAmount,
    String? bakongAccount,
    String? bakongHash,
    required String groupTime,
    @JsonKey(name: 'transTime')
    @EpochDateTimeConverter()
    required DateTime txDate,
    @JsonKey(name: 'transCompleteTime')
    @EpochDateTimeConverter()
    DateTime? txCompletedDate,
    // bill type specific fields
    @JsonKey(name: 'remark') String? transferRemark,
    @JsonKey(name: 'rate') String? exchangeRate,
    // extra transfer type
    String? bankIcon,
    // lanton transfer
    String? userAvatar,
    String? nickname,
    String? fee,
    // signature
    String? clientSign,
    String? merchantId,
    String? merchantName,

    /// batch transfer
    int? successNumber,
    String? totalAmount,
    int? transferPeopleNumber,
    String? transferTotalAmount,
    int? direction,
  }) = _Bill;

  factory Bill.fromJson(Map<String, dynamic> json) => _$BillFromJson(json);

  BizType get bizType => BizType.fromId(subType);
  BillStatus get billStatus => BillStatus.fromId(status);
  ExtraTransferType get extraTransferType => switch (bankIcon) {
    'QRCODE' => ExtraTransferType.khqr,
    'BANK' => ExtraTransferType.bakong,
    'WALLET' => ExtraTransferType.bakong,
    _ => ExtraTransferType.native,
  };

  Color get amountColor {
    return bizType.amountColor;
  }

  String get amountPrefix {
    return bizType.amountPrefix;
  }

  bool get isDifferentSymbol =>
      originalSymbol != null && originalSymbol != symbol;
  String get localizedBizType => switch (bizType) {
    BizType.transferOut =>
      '${t.transfer.self} - ${t.extraTransferType.nativeOut}',
    BizType.transferIn =>
      '${t.transfer.self} - ${t.extraTransferType.nativeIn}',
    BizType.merchantUpPay ||
    BizType.merchantPayment => t.extraTransferType.nativePayment,
    BizType.merchantDownReceive ||
    BizType.merchantCollection ||
    BizType.merchantRefund => t.extraTransferType.nativeReceive,
    BizType.pay =>
      extraTransferType == ExtraTransferType.khqr
          ? extraTransferType.localizedName(true)
          : '${t.transfer.self} - ${extraTransferType.localizedName(true)}',
    BizType.receive =>
      extraTransferType == ExtraTransferType.khqr
          ? extraTransferType.localizedName(false)
          : '${t.transfer.self} - ${extraTransferType.localizedName(false)}',
    BizType.batchTransfer => t.batchTransfer.self,
    _ => bizType.localizedName,
  };

  String get localizedStatus => billStatus.localizedName;
  String translatedStatus(Translations t) => billStatus.translatedName(t);

  String get title => switch (bizType) {
    BizType.transferOut || BizType.transferIn => nickname ?? '--',
    _ => localizedBizType,
  };

  Widget? titleImage() {
    const size = 40.0;
    final image = switch (bizType) {
      BizType.pay || BizType.receive => switch (extraTransferType) {
        ExtraTransferType.bakong => Image.asset(
          'assets/transfer_extra_bakong.png',
          width: size,
          height: size,
        ),
        ExtraTransferType.khqr => Image.asset(
          'assets/transfer_extra_khqr.png',
          width: size,
          height: size,
        ),
        _ => OvalAvatar(avatar: userAvatar, width: size, height: size),
      },
      BizType.transferIn || BizType.transferOut => OvalAvatar(
        avatar: userAvatar,
        width: size,
        height: size,
      ),
      BizType.merchantUpPay ||
      BizType.merchantDownReceive ||
      BizType.merchantCollection ||
      BizType.merchantPayment ||
      BizType.merchantRefund => Image.asset(
        'assets/tx_merchant.png',
        width: size,
        height: size,
      ),
      BizType.exchangeSub => Image.asset(
        'assets/exchange_confirm.png',
        width: size,
        height: size,
      ),
      BizType.mobileRecharge => Image.asset(
        'assets/mobile.png',
        width: size,
        height: size,
      ),
      BizType.batchTransfer => Image.asset(
        'assets/batch_transfer.png',
        width: size,
        height: size,
      ),
      _ => Image.asset(
        'assets/avatar_placeholder.png',
        width: size,
        height: size,
      ),
    };
    final direction = bizType.transferDirection;
    if (direction == TransferDirection.inout) return image;
    return Stack(
      children: [
        image,
        Positioned(
          bottom: 0,
          right: 0,
          child: Image.asset(
            direction == TransferDirection.iin
                ? 'assets/transfer_direction_in.png'
                : 'assets/transfer_direction_out.png',
          ),
        ),
      ],
    );
  }

  @override
  Widget? buildTitle() {
    final image = titleImage();
    return image != null
        ? Column(
            children: [
              image,
              const SizedBox(height: 4),
              Text(localizedBizType),
            ],
          )
        : Text(localizedBizType);
  }

  @override
  Widget? buildHeader() {
    final amountWidget = Text.rich(
      TextSpan(
        text: '$amountPrefix$amount',
        style: makeTextStyle(
          color: amountColor,
          fontSize: 32,
          weight: AppFontWeight.semiBold,
        ),
        children: [
          const WidgetSpan(child: SizedBox(width: 4)),
          TextSpan(
            text: symbol,
            style: makeTextStyle(
              color: AppColors.text2,
              size: AppFontSize.large,
              weight: AppFontWeight.normal,
            ),
          ),
        ],
      ),
    );
    if (bizType == BizType.exchangeSub) {
      return Column(
        children: [
          amountWidget,
          Text.rich(
            TextSpan(
              text: '-$outAmount',
              style: makeTextStyle(
                color: AppColors.primary,
                fontSize: 16,
                weight: AppFontWeight.semiBold,
              ),
              children: [
                const WidgetSpan(child: SizedBox(width: 4)),
                TextSpan(
                  text: outSymbol,
                  style: makeTextStyle(
                    color: AppColors.text2,
                    fontSize: 10,
                    weight: AppFontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    } else {
      return amountWidget;
    }
  }

  @override
  List<OrderDetailItem> detailItems() {
    var reciprocalNameField = t.bill.reciprocalNickname;
    if (extraTransferType == ExtraTransferType.khqr) {
      if (bizType == BizType.pay) {
        reciprocalNameField = t.bill.payee;
      } else if (bizType == BizType.receive) {
        reciprocalNameField = t.bill.payer;
      }
    } else if (extraTransferType == ExtraTransferType.native) {
      if (bizType == BizType.transferOut) {
        reciprocalNameField = t.bill.payee;
      } else if (bizType == BizType.transferIn) {
        reciprocalNameField = t.bill.payer;
      }
    }
    final type = OrderDetailItem(t.bill.bizType, localizedBizType);
    final status = OrderDetailItem(t.bill.status, localizedStatus);
    final bizNo = OrderDetailItem(t.bill.bizNo, orderId, copyText: orderId);
    final txNo = OrderDetailItem(t.bill.txNo, txId, copyText: txId);
    final txHash = OrderDetailItem(
      t.bill.txHash,
      bakongHash?.desensitizedTxHash ?? '',
      copyText: bakongHash,
    );

    final reciprocalNickname = nickname != null
        ? OrderDetailItem(reciprocalNameField, nickname!)
        : null;
    final reciprocalAccount = OrderDetailItem(
      t.bill.reciprocalAccount,
      bakongAccount?.displayedAccount ?? '--',
      copyText: bakongAccount,
    );
    final reciprocalCompany = OrderDetailItem(
      t.bill.reciprocalCompany,
      outBankOrCompany ?? appName,
    );
    final createdDate = OrderDetailItem(t.bill.orderedDate, txDate.ymdhm);
    final completedDate = OrderDetailItem(
      bizType == BizType.merchantRefund
          ? t.bill.refundedDate
          : t.bill.completedDate,
      txCompletedDate?.ymdhm ?? '--',
    );
    final remark = OrderDetailItem(t.bill.remark, transferRemark ?? '--');

    return switch (bizType) {
      BizType.mobileRecharge => [
        type,
        status,
        bizNo,
        txNo,
        OrderDetailItem(t.bill.rechargeNumber, outAccount!),
        OrderDetailItem(t.bill.operator, outBankOrCompany!),
        OrderDetailItem(t.bill.paymentSymbol, symbol),
        OrderDetailItem(t.bill.paymentAmount, amount),
        OrderDetailItem(t.bill.needToPay, '$outAmount $outSymbol'),
        createdDate,
        completedDate,
      ],
      BizType.exchangeSub => [
        type,
        status,
        bizNo,
        txNo,
        OrderDetailItem(t.bill.exchangeOutSymbol, outSymbol!),
        OrderDetailItem(t.bill.exchangeInSymbol, symbol),
        OrderDetailItem(t.bill.exchangeOutAmount, outAmount!),
        OrderDetailItem(t.bill.exchangeRate, exchangeRate!),
        createdDate,
        completedDate,
      ],
      BizType.transferIn || BizType.receive => [
        type,
        status,
        bizNo,
        txNo,
        OrderDetailItem(t.bill.receiveSymbol, symbol),
        OrderDetailItem(t.bill.receiveAmount, amount),
        if (bizType == BizType.transferIn && fee != null)
          OrderDetailItem(t.bill.fee, fee ?? '--'),
        reciprocalAccount,
        if (reciprocalNickname != null) reciprocalNickname,
        reciprocalCompany,
        if (bizType == BizType.receive) txHash,
        createdDate,
        completedDate,
        remark,
      ],
      BizType.transferOut || BizType.pay => [
        type,
        status,
        bizNo,
        txNo,
        OrderDetailItem(t.bill.paymentSymbol, symbol),
        OrderDetailItem(t.bill.paymentAmount, amount),
        if (bizType == BizType.transferOut && fee != null)
          OrderDetailItem(t.bill.fee, fee ?? '--'),
        if (bizType == BizType.pay && isDifferentSymbol) ...[
          OrderDetailItem(t.thunes.arrivalCurrency, originalSymbol ?? ''),
          OrderDetailItem(t.thunes.arrivalAmount, originalAmount ?? ''),
        ],
        reciprocalAccount,
        if (reciprocalNickname != null) reciprocalNickname,
        reciprocalCompany,
        if (bizType == BizType.pay) txHash,
        createdDate,
        completedDate,
        remark,
      ],
      BizType.merchantUpPay ||
      BizType.merchantDownReceive ||
      BizType.merchantCollection ||
      BizType.merchantPayment ||
      BizType.merchantTransferIn ||
      BizType.merchantTransferOut ||
      BizType.merchantRefund => [
        type,
        status,
        bizNo,
        txNo,
        ...switch (bizType) {
          BizType.merchantUpPay ||
          BizType.merchantPayment ||
          BizType.merchantTransferOut => [
            OrderDetailItem(t.bill.paymentSymbol, symbol),
            OrderDetailItem(t.bill.paymentAmount, amount),
          ],
          _ => [
            OrderDetailItem(t.bill.receiveSymbol, symbol),
            OrderDetailItem(t.bill.receiveAmount, amount),
          ],
        },
        reciprocalCompany,
        createdDate,
        completedDate,
        if (merchantId != null) OrderDetailItem(t.bill.merchantId, merchantId!),
        if (merchantName != null)
          OrderDetailItem(t.bill.txDetail, merchantName!),
      ],
      BizType.water || BizType.electric => [
        type,
        status,
        bizNo,
        txNo,
        OrderDetailItem(t.bill.paymentAmount, '$amount $symbol'),
        OrderDetailItem(t.bill.needToPay, '$outAmount $outSymbol'),
        createdDate,
        OrderDetailItem(
          t.bill.completedDate,
          txCompletedDate?.ymdhm ?? t.bill.notCompleted,
        ),
      ],
      BizType.batchTransfer => [
        type,
        status,
        OrderDetailItem(
          t.batchTransfer.receiverCount,
          '$successNumber/$transferPeopleNumber',
          rightTextExtra: t.batchTransfer.receiversDetail,
        ),
        OrderDetailItem(t.batchTransfer.outSymbol, symbol),
        OrderDetailItem(t.batchTransfer.totalAmount, '$totalAmount $symbol'),
        OrderDetailItem(t.batchTransfer.fees, '${fee ?? '--'} $symbol'),
        bizNo,
        txNo,
        remark,
        createdDate,
        completedDate,
      ],
      _ => [
        type,
        status,
        bizNo,
        txNo,
        OrderDetailItem(t.bill.symbol, symbol),
        OrderDetailItem(t.bill.amount, amount),
        createdDate,
        completedDate,
      ],
    };
  }

  @override
  List<Widget>? buildDetailItemTiles() => null;
}

List<DailyBills> makeDailyBillsList(List<Bill> bills) {
  return groupBy(
    bills,
    (bill) => bill.groupTime,
  ).entries.map((e) => DailyBills(day: e.key, bills: e.value)).toList();
}

enum BizType {
  batchTransfer('BATCH_TRANSFER'),
  chainHuioneWithdraw('CHAIN_HUIONE_WITHDRAW'),
  chainWithdraw('CHAIN_WITHDRAW'),
  depositApRecharge('DEPOSIT_AP_RECHARGE'),
  depositChain('DEPOSIT_CHAIN'),
  depositHuioneChain('DEPOSIT_HUIONE_CHAIN'),
  electric('ELECTRIC'),
  exchangeSub('EXCHANGE_SUB'),
  fiatRefund('FIAT_REFUND'),
  fiatWithdraw('FIAT_WITHDRAW'),
  finCurrent('FIN_CURRENT'),
  finCurrentInterest('FIN_CURRENT_INTEREST'),
  finCurrentRansom('FIN_CURRENT_RANSOM'),
  finTerm('FIN_TERM'),
  finTermInterest('FIN_TERM_INTEREST'),
  finTermRansom('FIN_TERM_RANSOM'),
  merchantCollection('MERCHANT_COLLECTION'),
  merchantDownReceive('MERCHANT_DOWN_RECEIVE'),
  merchantPayment('MERCHANT_PAYMENT'),
  merchantTransfer('MERCHANT_TRANSFER'),
  merchantTransferIn('MERCHANT_TRANSFER_IN'),
  merchantTransferOut('MERCHANT_TRANSFER_OUT'),
  merchantUpPay('MERCHANT_UP_PAY'),
  merchantRefund('MERCHANT_REFUND'),
  mobileRecharge('MOBILE_RECHARGE'),
  passwordTransferIn('PASSWORD_TRANSFER_IN'),
  passwordTransferOut('PASSWORD_TRANSFER_OUT'),
  pay('PAY'),
  receive('RECEIVE'),
  redPacketReceive('RED_PACKET_RECEIVE'),
  redPacketSend('RED_PACKET_SEND'),
  transferIn('TRANSFER_IN'),
  transferOut('TRANSFER_OUT'),
  water('WATER');

  final String id;

  const BizType(this.id);
  factory BizType.fromId(String id) {
    return values.firstWhere((e) => e.id == id);
  }

  String get localizedName => t.bill.types[id] ?? id;

  TransferDirection get transferDirection => switch (this) {
    batchTransfer ||
    chainHuioneWithdraw ||
    chainWithdraw ||
    electric ||
    fiatWithdraw ||
    finCurrent ||
    finTerm ||
    merchantPayment ||
    merchantTransfer ||
    merchantTransferOut ||
    merchantUpPay ||
    mobileRecharge ||
    passwordTransferOut ||
    pay ||
    redPacketSend ||
    transferOut ||
    water => TransferDirection.out,
    exchangeSub => TransferDirection.inout,
    _ => TransferDirection.iin,
  };

  Color get amountColor => switch (this) {
    batchTransfer ||
    chainHuioneWithdraw ||
    chainWithdraw ||
    electric ||
    fiatWithdraw ||
    finCurrent ||
    finTerm ||
    merchantPayment ||
    merchantTransfer ||
    merchantTransferOut ||
    merchantUpPay ||
    mobileRecharge ||
    passwordTransferOut ||
    pay ||
    redPacketSend ||
    transferOut ||
    water => const Color(0xFFFF4E53),
    _ => AppColors.text,
  };

  String get amountPrefix => switch (this) {
    batchTransfer ||
    chainHuioneWithdraw ||
    chainWithdraw ||
    electric ||
    fiatWithdraw ||
    finCurrent ||
    finTerm ||
    merchantPayment ||
    merchantTransfer ||
    merchantTransferOut ||
    merchantUpPay ||
    mobileRecharge ||
    passwordTransferOut ||
    pay ||
    redPacketSend ||
    transferOut ||
    water => '-',
    _ => '',
  };
}

enum BillStatus {
  billApRechargeException('bill_ap_recharge_exception'),
  billApRechargeFailed('bill_ap_recharge_failed'),
  billApRechargeIncomeBalance('bill_ap_recharge_income_balance'),
  billApRechargeOutTime('bill_ap_recharge_out_time'),
  billApRechargePaySuccess('bill_ap_recharge_pay_success'),
  billApRechargePending('bill_ap_recharge_pending'),
  billApRechargeSuccess('bill_ap_recharge_success'),
  billApRechargeWaitingPay('bill_ap_recharge_waiting_pay'),
  billBatchTransferComplete('bill_batch_transfer_complete'),
  billBatchTransferDiscard('bill_batch_transfer_discard'),
  billBatchTransferInTransfer('bill_batch_transfer_in_transfer'),
  billBatchTransferPayCancel('bill_batch_transfer_pay_cancel'),
  billBatchTransferPayExpire('bill_batch_transfer_pay_expire'),
  billBatchTransferPayFail('bill_batch_transfer_pay_fail'),
  billBatchTransferPaySuccess('bill_batch_transfer_pay_success'),
  billBatchTransferPaying('bill_batch_transfer_paying'),
  billBatchTransferRefundFail('bill_batch_transfer_refund_fail'),
  billBatchTransferRefunded('bill_batch_transfer_refunded'),
  billBatchTransferRefunding('bill_batch_transfer_refunding'),
  billBatchTransferWaitPay('bill_batch_transfer_wait_pay'),
  billBatchTransferWaitRefund('bill_batch_transfer_wait_refund'),
  billChainHuioneRechargeException('bill_chain_huione_recharge_exception'),
  billChainHuioneRechargeSuccess('bill_chain_huione_recharge_success'),
  billChainRechargeException('bill_chain_recharge_exception'),
  billChainRechargeSuccess('bill_chain_recharge_success'),
  billChainWithdrawFreezeFail('bill_chain_withdraw_freeze_fail'),
  billChainWithdrawInit('bill_chain_withdraw_init'),
  billChainWithdrawInitFail('bill_chain_withdraw_init_fail'),
  billChainWithdrawPaid('bill_chain_withdraw_paid'),
  billChainWithdrawPayCancel('bill_chain_withdraw_pay_cancel'),
  billChainWithdrawPaying('bill_chain_withdraw_paying'),
  billChainWithdrawRefuseToRefund('bill_chain_withdraw_refuse_to_refund'),
  billChainWithdrawRefuseToRefundFail(
    'bill_chain_withdraw_refuse_to_refund_fail',
  ),
  billChainWithdrawRefuseToRefunding('bill_chain_withdraw_refuse_to_refunding'),
  billChainWithdrawRefused('bill_chain_withdraw_refused'),
  billChainWithdrawSettleFail('bill_chain_withdraw_settle_fail'),
  billChainWithdrawSettleFailToRefund(
    'bill_chain_withdraw_settle_fail_to_refund',
  ),
  billChainWithdrawSettleFailToRefundFail(
    'bill_chain_withdraw_settle_fail_to_refund_fail',
  ),
  billChainWithdrawSettleFailToRefundIng(
    'bill_chain_withdraw_settle_fail_to_refund_ing',
  ),
  billChainWithdrawSettleFailToRefundSuccess(
    'bill_chain_withdraw_settle_fail_to_refund_success',
  ),
  billChainWithdrawSuccess('bill_chain_withdraw_success'),
  billChainWithdrawTimeoutClosed('bill_chain_withdraw_timeout_closed'),
  billChainWithdrawWaitAudit('bill_chain_withdraw_wait_audit'),
  billChainWithdrawWaitPay('bill_chain_withdraw_wait_pay'),
  billChainWithdrawWaitWithdraw('bill_chain_withdraw_wait_withdraw'),
  billChainWithdrawWithdrawing('bill_chain_withdraw_withdrawing'),
  billCollectionSuccess('bill_collection_success'),
  billElectricOfflineComplete('bill_electric_offline_complete'),
  billElectricOfflineProcessing('bill_electric_offline_processing'),
  billElectricPaid('bill_electric_paid'),
  billElectricPayFail('bill_electric_pay_fail'),
  billElectricPayTimeout('bill_electric_pay_timeout'),
  billElectricPaying('bill_electric_paying'),
  billElectricPendingPay('bill_electric_pending_pay'),
  billElectricRefundFail('bill_electric_refund_fail'),
  billElectricRefunded('bill_electric_refunded'),
  billElectricRefunding('bill_electric_refunding'),
  billExchangeExchanging('bill_exchange_exchanging'),
  billExchangeFail('bill_exchange_fail'),
  billExchangePayCancel('bill_exchange_pay_cancel'),
  billExchangePayTimeout('bill_exchange_pay_timeout'),
  billExchangeSuccess('bill_exchange_success'),
  billExchangeWaitingPay('bill_exchange_waiting_pay'),
  billFiatRefundRefundSuccess('bill_fiat_refund_refund_success'),
  billFiatWithdrawFreezeFail('bill_fiat_withdraw_freeze_fail'),
  billFiatWithdrawInit('bill_fiat_withdraw_init'),
  billFiatWithdrawInitFail('bill_fiat_withdraw_init_fail'),
  billFiatWithdrawPaid('bill_fiat_withdraw_paid'),
  billFiatWithdrawPayCancel('bill_fiat_withdraw_pay_cancel'),
  billFiatWithdrawPaying('bill_fiat_withdraw_paying'),
  billFiatWithdrawRefuseToRefund('bill_fiat_withdraw_refuse_to_refund'),
  billFiatWithdrawRefuseToRefundFail(
    'bill_fiat_withdraw_refuse_to_refund_fail',
  ),
  billFiatWithdrawRefuseToRefunding('bill_fiat_withdraw_refuse_to_refunding'),
  billFiatWithdrawRefused('bill_fiat_withdraw_refused'),
  billFiatWithdrawSettleFail('bill_fiat_withdraw_settle_fail'),
  billFiatWithdrawSuccess('bill_fiat_withdraw_success'),
  billFiatWithdrawTimeoutClosed('bill_fiat_withdraw_timeout_closed'),
  billFiatWithdrawWaitAudit('bill_fiat_withdraw_wait_audit'),
  billFiatWithdrawWaitPay('bill_fiat_withdraw_wait_pay'),
  billFiatWithdrawWaitWithdraw('bill_fiat_withdraw_wait_withdraw'),
  billFiatWithdrawWithdrawing('bill_fiat_withdraw_withdrawing'),
  billFinCurrentInterestInit('bill_fin_current_interest_init'),
  billFinCurrentInterestInitSuccess('bill_fin_current_interest_init_success'),
  billFinCurrentInterestTransferFail('bill_fin_current_interest_transfer_fail'),
  billFinCurrentInterestTransferPending(
    'bill_fin_current_interest_transfer_pending',
  ),
  billFinCurrentInterestTransferSuccess(
    'bill_fin_current_interest_transfer_success',
  ),
  billFinCurrentPayFail('bill_fin_current_pay_fail'),
  billFinCurrentPayTimeout('bill_fin_current_pay_timeout'),
  billFinCurrentPaying('bill_fin_current_paying'),
  billFinCurrentPosition('bill_fin_current_position'),
  billFinCurrentRansomCheckPass('bill_fin_current_ransom_check_pass'),
  billFinCurrentRansomCheckRefuse('bill_fin_current_ransom_check_refuse'),
  billFinCurrentRansomChecking('bill_fin_current_ransom_checking'),
  billFinCurrentRansomIng('bill_fin_current_ransom_ing'),
  billFinCurrentRansomRansomFail('bill_fin_current_ransom_ransom_fail'),
  billFinCurrentRansomRansomPending('bill_fin_current_ransom_ransom_pending'),
  billFinCurrentRansomRansomSuccess('bill_fin_current_ransom_ransom_success'),
  billFinCurrentRansomSuccess('bill_fin_current_ransom_success'),
  billFinCurrentRansomToCheck('bill_fin_current_ransom_to_check'),
  billFinCurrentRansomTransferFail('bill_fin_current_ransom_transfer_fail'),
  billFinCurrentToPay('bill_fin_current_to_pay'),
  billFinTermInterestComplete('bill_fin_term_interest_complete'),
  billFinTermInterestInterestComplete(
    'bill_fin_term_interest_interest_complete',
  ),
  billFinTermInterestInterestSending('bill_fin_term_interest_interest_sending'),
  billFinTermInterestNeedNotInterest(
    'bill_fin_term_interest_need_not_interest',
  ),
  billFinTermInterestSending('bill_fin_term_interest_sending'),
  billFinTermInterestWait('bill_fin_term_interest_wait'),
  billFinTermPayFail('bill_fin_term_pay_fail'),
  billFinTermPayTimeout('bill_fin_term_pay_timeout'),
  billFinTermPaying('bill_fin_term_paying'),
  billFinTermPosition('bill_fin_term_position'),
  billFinTermRansomCheckPass('bill_fin_term_ransom_check_pass'),
  billFinTermRansomCheckRefuse('bill_fin_term_ransom_check_refuse'),
  billFinTermRansomChecking('bill_fin_term_ransom_checking'),
  billFinTermRansomIng('bill_fin_term_ransom_ing'),
  billFinTermRansomInterestSuccess('bill_fin_term_ransom_interest_success'),
  billFinTermRansomRansomFail('bill_fin_term_ransom_ransom_fail'),
  billFinTermRansomRansomPending('bill_fin_term_ransom_ransom_pending'),
  billFinTermRansomRansomSuccess('bill_fin_term_ransom_ransom_success'),
  billFinTermRansomSuccess('bill_fin_term_ransom_success'),
  billFinTermRansomToCheck('bill_fin_term_ransom_to_check'),
  billFinTermRansomTransferFail('bill_fin_term_ransom_transfer_fail'),
  billFinTermToPay('bill_fin_term_to_pay'),
  billMerchantCollectionSuccess('bill_merchant_collection_success'),
  billMerchantPayMerchantClose('bill_merchant_pay_merchant_close'),
  billMerchantPayPayFail('bill_merchant_pay_pay_fail'),
  billMerchantPayPayPending('bill_merchant_pay_pay_pending'),
  billMerchantPayPaySuccess('bill_merchant_pay_pay_success'),
  billMerchantPayRefundSuccess('bill_merchant_pay_refund_success'),
  billMerchantPaySuccess('bill_merchant_pay_success'),
  billMerchantPayTimeOutClose('bill_merchant_pay_time_out_close'),
  billMerchantPayUserClose('bill_merchant_pay_user_close'),
  billMerchantPayWaittingPay('bill_merchant_pay_waitting_pay'),
  billMerchantTransferInFailure('bill_merchant_transfer_in_failure'),
  billMerchantTransferInProcessing('bill_merchant_transfer_in_processing'),
  billMerchantTransferInSuccess('bill_merchant_transfer_in_success'),
  billMerchantTransferOutFailure('bill_merchant_transfer_out_failure'),
  billMerchantTransferOutProcessing('bill_merchant_transfer_out_processing'),
  billMerchantTransferOutSuccess('bill_merchant_transfer_out_success'),
  billMobileRechargePaid('bill_mobile_recharge_paid'),
  billMobileRechargePayFail('bill_mobile_recharge_pay_fail'),
  billMobileRechargePayTimeout('bill_mobile_recharge_pay_timeout'),
  billMobileRechargePaying('bill_mobile_recharge_paying'),
  billMobileRechargePendingPay('bill_mobile_recharge_pending_pay'),
  billMobileRechargeRechargeFail('bill_mobile_recharge_recharge_fail'),
  billMobileRechargeRechargeSuccess('bill_mobile_recharge_recharge_success'),
  billMobileRechargeRecharging('bill_mobile_recharge_recharging'),
  billMobileRechargeRefundFail('bill_mobile_recharge_refund_fail'),
  billMobileRechargeRefunded('bill_mobile_recharge_refunded'),
  billMobileRechargeRefunding('bill_mobile_recharge_refunding'),
  billPasswordTransferInSuccess('bill_password_transfer_in_success'),
  billPasswordTransferOutComplete('bill_password_transfer_out_complete'),
  billPasswordTransferOutPasswordErrorTimesLimit(
    'bill_password_transfer_out_password_error_times_limit',
  ),
  billPasswordTransferOutPasswordErrorTimesLimitRefundFail(
    'bill_password_transfer_out_password_error_times_limit_refund_fail',
  ),
  billPasswordTransferOutPasswordErrorTimesLimitRefunded(
    'bill_password_transfer_out_password_error_times_limit_refunded',
  ),
  billPasswordTransferOutPasswordErrorTimesLimitRefunding(
    'bill_password_transfer_out_password_error_times_limit_refunding',
  ),
  billPasswordTransferOutPasswordErrorTimesLimitWaitRefund(
    'bill_password_transfer_out_password_error_times_limit_wait_refund',
  ),
  billPasswordTransferOutPayCancel('bill_password_transfer_out_pay_cancel'),
  billPasswordTransferOutPayExpire('bill_password_transfer_out_pay_expire'),
  billPasswordTransferOutPayFail('bill_password_transfer_out_pay_fail'),
  billPasswordTransferOutPaySuccess('bill_password_transfer_out_pay_success'),
  billPasswordTransferOutPaying('bill_password_transfer_out_paying'),
  billPasswordTransferOutReceiveExpire(
    'bill_password_transfer_out_receive_expire',
  ),
  billPasswordTransferOutReceiveExpireRefundFail(
    'bill_password_transfer_out_receive_expire_refund_fail',
  ),
  billPasswordTransferOutReceiveExpireRefunded(
    'bill_password_transfer_out_receive_expire_refunded',
  ),
  billPasswordTransferOutReceiveExpireRefunding(
    'bill_password_transfer_out_receive_expire_refunding',
  ),
  billPasswordTransferOutReceiveExpireWaitRefund(
    'bill_password_transfer_out_receive_expire_wait_refund',
  ),
  billPasswordTransferOutReceiveFail('bill_password_transfer_out_receive_fail'),
  billPasswordTransferOutReceiveFailRefundFail(
    'bill_password_transfer_out_receive_fail_refund_fail',
  ),
  billPasswordTransferOutReceiveFailRefunded(
    'bill_password_transfer_out_receive_fail_refunded',
  ),
  billPasswordTransferOutReceiveFailRefunding(
    'bill_password_transfer_out_receive_fail_refunding',
  ),
  billPasswordTransferOutReceiveFailWaitRefund(
    'bill_password_transfer_out_receive_fail_wait_refund',
  ),
  billPasswordTransferOutReceiving('bill_password_transfer_out_receiving'),
  billPasswordTransferOutRefundFail('bill_password_transfer_out_refund_fail'),
  billPasswordTransferOutRefunded('bill_password_transfer_out_refunded'),
  billPasswordTransferOutRefunding('bill_password_transfer_out_refunding'),
  billPasswordTransferOutWaitPay('bill_password_transfer_out_wait_pay'),
  billPaymentFail('bill_payment_fail'),
  billPaymentPayCancel('bill_payment_pay_cancel'),
  billPaymentPayExpire('bill_payment_pay_expire'),
  billPaymentPaying('bill_payment_paying'),
  billPaymentSuccess('bill_payment_success'),
  billPaymentWaitPay('bill_payment_wait_pay'),
  billRedPacketReceiveSuccess('bill_red_packet_receive_success'),
  billRedPacketSendCreateFail('bill_red_packet_send_create_fail'),
  billRedPacketSendFinish('bill_red_packet_send_finish'),
  billRedPacketSendInit('bill_red_packet_send_init'),
  billRedPacketSendPaid('bill_red_packet_send_paid'),
  billRedPacketSendPayCancel('bill_red_packet_send_pay_cancel'),
  billRedPacketSendPayExpire('bill_red_packet_send_pay_expire'),
  billRedPacketSendPayFail('bill_red_packet_send_pay_fail'),
  billRedPacketSendPaying('bill_red_packet_send_paying'),
  billRedPacketSendPendingPay('bill_red_packet_send_pending_pay'),
  billRedPacketSendPendingRefund('bill_red_packet_send_pending_refund'),
  billRedPacketSendReceiving('bill_red_packet_send_receiving'),
  billRedPacketSendRefund('bill_red_packet_send_refund'),
  billRedPacketSendRefundFail('bill_red_packet_send_refund_fail'),
  billRedPacketSendRefunding('bill_red_packet_send_refunding'),
  billTransferInSuccess('bill_transfer_in_success'),
  billTransferInTransferSuccess('bill_transfer_in_transfer_success'),
  billTransferOutFail('bill_transfer_out_fail'),
  billTransferOutIncomeIng('bill_transfer_out_income_ing'),
  billTransferOutPayCancel('bill_transfer_out_pay_cancel'),
  billTransferOutPayTimeout('bill_transfer_out_pay_timeout'),
  billTransferOutPaying('bill_transfer_out_paying'),
  billTransferOutSuccess('bill_transfer_out_success'),
  billTransferOutTransferFail('bill_transfer_out_transfer_fail'),
  billTransferOutTransferSuccess('bill_transfer_out_transfer_success'),
  billTransferOutWaitPay('bill_transfer_out_wait_pay'),
  billWaterOfflineComplete('bill_water_offline_complete'),
  billWaterOfflineProcessing('bill_water_offline_processing'),
  billWaterPaid('bill_water_paid'),
  billWaterPayFail('bill_water_pay_fail'),
  billWaterPayTimeout('bill_water_pay_timeout'),
  billWaterPaying('bill_water_paying'),
  billWaterPendingPay('bill_water_pending_pay'),
  billWaterRefundFail('bill_water_refund_fail'),
  billWaterRefunded('bill_water_refunded'),
  billWaterRefunding('bill_water_refunding');

  final String id;

  const BillStatus(this.id);
  factory BillStatus.fromId(String id) {
    return values.firstWhere((e) => e.id == id);
  }

  String get localizedName => t.bill.statuses[id] ?? id;
  String translatedName(Translations t) => t.bill.statuses[id] ?? id;
}
