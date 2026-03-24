import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:jiffy/jiffy.dart';

import '../common/json_converters.dart';
import '../extensions/date_time.dart';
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
    // thunes related fields
    String? merchantId,
    String? merchantName,
    String? payUserName,
    String? receiveUserName,
    String? meUserName,

    /// batch transfer
    int? successNumber,
    String? totalAmount,
    int? transferPeopleNumber,
    String? transferTotalAmount,
    int? direction,
  }) = _Bill;

  factory Bill.fromJson(Map<String, dynamic> json) => _$BillFromJson(json);

  BizType get bizType => BizType(subType);
  BillStatus get billStatus => BillStatus(status);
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
  String get localizedBizType => switch (bizType.id) {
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
    BizType.bakongWalletPay => t.extraTransferType.bakongWalletPay,
    _ => bizType.localizedName,
  };

  String get localizedStatus => billStatus.localizedName;
  String translatedStatus(Translations t) => billStatus.translatedName(t);

  String get title => switch (bizType.id) {
    BizType.transferOut || BizType.transferIn => nickname ?? '--',
    BizType.bakongWalletPay => receiveUserName ?? '--',
    _ => localizedBizType,
  };

  Widget? titleImage() {
    const size = 40.0;
    final image = switch (bizType.id) {
      BizType.pay || BizType.receive || BizType.bakongWalletPay => switch (extraTransferType) {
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
    final title = bizType.id == BizType.bakongWalletPay ? receiveUserName ?? '--' : localizedBizType;

    return image != null
        ? Column(
            children: [
              image,
              const SizedBox(height: 4),
              Text(title),
            ],
          )
        : Text(title);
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

    if (bizType.id == BizType.exchangeSub) {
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
    }

    return amountWidget;
  }

  @override
  List<OrderDetailItem> detailItems() {
    // var reciprocalNameField = t.bill.reciprocalNickname;
    // if (extraTransferType == ExtraTransferType.khqr) {
    //   if (bizType.id == BizType.pay) {
    //     reciprocalNameField = t.bill.payee;
    //   } else if (bizType.id == BizType.receive) {
    //     reciprocalNameField = t.bill.payer;
    //   }
    // } else if (extraTransferType == ExtraTransferType.native) {
    //   if (bizType.id == BizType.transferOut) {
    //     reciprocalNameField = t.bill.payee;
    //   } else if (bizType.id == BizType.transferIn) {
    //     reciprocalNameField = t.bill.payer;
    //   }
    // }
    final type = OrderDetailItem(t.bill.bizType, localizedBizType);
    final status = OrderDetailItem(t.bill.status, localizedStatus);
    final bizNo = OrderDetailItem(t.bill.bizNo, orderId, copyText: orderId);
    final txNo = OrderDetailItem(t.bill.txNo, txId, copyText: txId);
    final txHash = OrderDetailItem(
      t.bill.txHash,
      bakongHash ?? '',
      copyText: bakongHash,
    );

    // final reciprocalNickname = nickname != null
    //     ? OrderDetailItem(reciprocalNameField, nickname!)
    //     : null;
    // final reciprocalAccount = OrderDetailItem(
    //   t.bill.reciprocalAccount,
    //   bakongAccount?.displayedAccount ?? '--',
    //   copyText: bakongAccount,
    // );
    final reciprocalCompany = OrderDetailItem(
      t.bill.reciprocalCompany,
      outBankOrCompany ?? appName,
    );
    final createdDate = OrderDetailItem(t.bill.orderedDate, txDate.ymdhm);
    final completedDate = OrderDetailItem(
      bizType.id == BizType.merchantRefund
          ? t.bill.refundedDate
          : t.bill.completedDate,
      txCompletedDate?.ymdhm ?? '--',
    );
    final remark = OrderDetailItem(t.bill.remark, transferRemark ?? '--');

    return switch (bizType.id) {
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
        OrderDetailItem(t.bill.receiveCompany, 'Lanton Pay'),
        OrderDetailItem(t.bill.receiveSymbol, symbol),
        OrderDetailItem(t.bill.receiveAmount, amount),
        if (bizType.id == BizType.transferIn && fee != null)
          OrderDetailItem(t.bill.fee, fee ?? '--'),
        if (meUserName != null) OrderDetailItem(t.bill.payee, meUserName!),
        OrderDetailItem(t.bill.paymentCompany, outBankOrCompany ?? ''),
        if (nickname != null)
          OrderDetailItem(t.bill.payer, nickname!)
        else if (payUserName != null)
          OrderDetailItem(t.bill.payer, payUserName!),
        if (bakongAccount != null)
          OrderDetailItem(t.bill.paymentAccount, bakongAccount!),
        if (bizType.id == BizType.receive) txHash,
        createdDate,
        completedDate,
        remark,
      ],
      BizType.transferOut || BizType.pay => [
        type,
        status,
        bizNo,
        txNo,
        OrderDetailItem(t.bill.paymentCompany, 'Lanton Pay'),
        OrderDetailItem(t.bill.paymentSymbol, symbol),
        OrderDetailItem(t.bill.paymentAmount, amount),
        if (bizType.id == BizType.transferOut && fee != null)
          OrderDetailItem(t.bill.fee, fee ?? '--'),
        if (bizType.id == BizType.pay && isDifferentSymbol) ...[
          OrderDetailItem(t.thunes.arrivalCurrency, originalSymbol ?? ''),
          OrderDetailItem(t.thunes.arrivalAmount, originalAmount ?? ''),
        ],
        if (meUserName != null) OrderDetailItem(t.bill.payer, meUserName!),
        OrderDetailItem(t.bill.receiveCompany, outBankOrCompany ?? ''),
        if (nickname != null)
          OrderDetailItem(t.bill.payee, nickname!)
        else if (receiveUserName != null)
          OrderDetailItem(t.bill.payee, receiveUserName!),
        if (bakongAccount != null)
          OrderDetailItem(t.bill.receiveAccount, bakongAccount!),
        if (bizType.id == BizType.pay) txHash,
        createdDate,
        completedDate,
        remark,
      ],
      BizType.bakongWalletPay => [
        // OrderDetailItem(t.bill.bizType, localizedBizType),
        type,
        status,
        bizNo,
        txNo,
        // OrderDetailItem(t.bill.paymentCompany, 'Lanton Pay'),
        OrderDetailItem(t.bill.paymentSymbol, symbol),
        OrderDetailItem(t.bill.paymentAmount, amount),
        if (bakongAccount != null) OrderDetailItem(t.bill.reciprocalAccount, bakongAccount!),
        if (receiveUserName != null) OrderDetailItem(t.bill.payee, receiveUserName!),
        reciprocalCompany,
        txHash,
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
        ...switch (bizType.id) {
          BizType.merchantUpPay ||
          BizType.merchantPayment ||
          BizType.merchantTransferOut => [
            OrderDetailItem(t.bill.paymentSymbol, symbol),
            OrderDetailItem(t.bill.paymentAmount, amount),
            if (bakongAccount != null)
              OrderDetailItem(t.bill.paymentAccount, bakongAccount!),
            if (meUserName != null) OrderDetailItem(t.bill.payer, meUserName!),
            if (receiveUserName != null)
              OrderDetailItem(t.bill.reciprocalAccount, receiveUserName!),
          ],
          _ => [
            OrderDetailItem(t.bill.receiveSymbol, symbol),
            OrderDetailItem(t.bill.receiveAmount, amount),
            if (bakongAccount != null)
              OrderDetailItem(t.bill.receiveAccount, bakongAccount!),
            if (meUserName != null) OrderDetailItem(t.bill.payee, meUserName!),
            if (payUserName != null)
              OrderDetailItem(t.bill.reciprocalAccount, payUserName!),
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

class BizType {
  static const batchTransfer = 'BATCH_TRANSFER';
  static const chainHuioneWithdraw = 'CHAIN_HUIONE_WITHDRAW';
  static const chainWithdraw = 'CHAIN_WITHDRAW';
  static const depositApRecharge = 'DEPOSIT_AP_RECHARGE';
  static const depositChain = 'DEPOSIT_CHAIN';
  static const depositHuioneChain = 'DEPOSIT_HUIONE_CHAIN';
  static const electric = 'ELECTRIC';
  static const exchangeSub = 'EXCHANGE_SUB';
  static const fiatRefund = 'FIAT_REFUND';
  static const fiatWithdraw = 'FIAT_WITHDRAW';
  static const finCurrent = 'FIN_CURRENT';
  static const finCurrentInterest = 'FIN_CURRENT_INTEREST';
  static const finCurrentRansom = 'FIN_CURRENT_RANSOM';
  static const finTerm = 'FIN_TERM';
  static const finTermInterest = 'FIN_TERM_INTEREST';
  static const finTermRansom = 'FIN_TERM_RANSOM';
  static const merchantCollection = 'MERCHANT_COLLECTION';
  static const merchantDownReceive = 'MERCHANT_DOWN_RECEIVE';
  static const merchantPayment = 'MERCHANT_PAYMENT';
  static const merchantTransfer = 'MERCHANT_TRANSFER';
  static const merchantTransferIn = 'MERCHANT_TRANSFER_IN';
  static const merchantTransferOut = 'MERCHANT_TRANSFER_OUT';
  static const merchantUpPay = 'MERCHANT_UP_PAY';
  static const merchantRefund = 'MERCHANT_REFUND';
  static const mobileRecharge = 'MOBILE_RECHARGE';
  static const passwordTransferIn = 'PASSWORD_TRANSFER_IN';
  static const passwordTransferOut = 'PASSWORD_TRANSFER_OUT';
  static const pay = 'PAY';
  static const receive = 'RECEIVE';
  static const redPacketReceive = 'RED_PACKET_RECEIVE';
  static const redPacketSend = 'RED_PACKET_SEND';
  static const transferIn = 'TRANSFER_IN';
  static const transferOut = 'TRANSFER_OUT';
  static const water = 'WATER';
  static const bakongWalletPay = 'BAKONG_E_WALLET_PAY';

  final String id;

  const BizType(this.id);

  String get localizedName => t.bill.types[id] ?? id;

  TransferDirection get transferDirection => switch (id) {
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
    bakongWalletPay ||
    redPacketSend ||
    transferOut ||
    water => TransferDirection.out,
    exchangeSub => TransferDirection.inout,
    _ => TransferDirection.iin,
  };

  Color get amountColor => switch (id) {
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
    bakongWalletPay ||
    redPacketSend ||
    transferOut ||
    water => const Color(0xFFFF4E53),
    _ => AppColors.text,
  };

  String get amountPrefix => switch (id) {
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
    bakongWalletPay ||
    redPacketSend ||
    transferOut ||
    water => '-',
    _ => '',
  };
}

class BillStatus {
  static const billApRechargeException = 'bill_ap_recharge_exception';
  static const billApRechargeFailed = 'bill_ap_recharge_failed';
  static const billApRechargeIncomeBalance = 'bill_ap_recharge_income_balance';
  static const billApRechargeOutTime = 'bill_ap_recharge_out_time';
  static const billApRechargePaySuccess = 'bill_ap_recharge_pay_success';
  static const billApRechargePending = 'bill_ap_recharge_pending';
  static const billApRechargeSuccess = 'bill_ap_recharge_success';
  static const billApRechargeWaitingPay = 'bill_ap_recharge_waiting_pay';
  static const billBatchTransferComplete = 'bill_batch_transfer_complete';
  static const billBatchTransferDiscard = 'bill_batch_transfer_discard';
  static const billBatchTransferInTransfer = 'bill_batch_transfer_in_transfer';
  static const billBatchTransferPayCancel = 'bill_batch_transfer_pay_cancel';
  static const billBatchTransferPayExpire = 'bill_batch_transfer_pay_expire';
  static const billBatchTransferPayFail = 'bill_batch_transfer_pay_fail';
  static const billBatchTransferPaySuccess = 'bill_batch_transfer_pay_success';
  static const billBatchTransferPaying = 'bill_batch_transfer_paying';
  static const billBatchTransferRefundFail = 'bill_batch_transfer_refund_fail';
  static const billBatchTransferRefunded = 'bill_batch_transfer_refunded';
  static const billBatchTransferRefunding = 'bill_batch_transfer_refunding';
  static const billBatchTransferWaitPay = 'bill_batch_transfer_wait_pay';
  static const billBatchTransferWaitRefund = 'bill_batch_transfer_wait_refund';
  static const billChainHuioneRechargeException =
      'bill_chain_huione_recharge_exception';
  static const billChainHuioneRechargeSuccess =
      'bill_chain_huione_recharge_success';
  static const billChainRechargeException = 'bill_chain_recharge_exception';
  static const billChainRechargeSuccess = 'bill_chain_recharge_success';
  static const billChainWithdrawFreezeFail = 'bill_chain_withdraw_freeze_fail';
  static const billChainWithdrawInit = 'bill_chain_withdraw_init';
  static const billChainWithdrawInitFail = 'bill_chain_withdraw_init_fail';
  static const billChainWithdrawPaid = 'bill_chain_withdraw_paid';
  static const billChainWithdrawPayCancel = 'bill_chain_withdraw_pay_cancel';
  static const billChainWithdrawPaying = 'bill_chain_withdraw_paying';
  static const billChainWithdrawRefuseToRefund =
      'bill_chain_withdraw_refuse_to_refund';
  static const billChainWithdrawRefuseToRefundFail =
      'bill_chain_withdraw_refuse_to_refund_fail';
  static const billChainWithdrawRefuseToRefunding =
      'bill_chain_withdraw_refuse_to_refunding';
  static const billChainWithdrawRefused = 'bill_chain_withdraw_refused';
  static const billChainWithdrawSettleFail = 'bill_chain_withdraw_settle_fail';
  static const billChainWithdrawSettleFailToRefund =
      'bill_chain_withdraw_settle_fail_to_refund';
  static const billChainWithdrawSettleFailToRefundFail =
      'bill_chain_withdraw_settle_fail_to_refund_fail';
  static const billChainWithdrawSettleFailToRefundIng =
      'bill_chain_withdraw_settle_fail_to_refund_ing';
  static const billChainWithdrawSettleFailToRefundSuccess =
      'bill_chain_withdraw_settle_fail_to_refund_success';
  static const billChainWithdrawSuccess = 'bill_chain_withdraw_success';
  static const billChainWithdrawTimeoutClosed =
      'bill_chain_withdraw_timeout_closed';
  static const billChainWithdrawWaitAudit = 'bill_chain_withdraw_wait_audit';
  static const billChainWithdrawWaitPay = 'bill_chain_withdraw_wait_pay';
  static const billChainWithdrawWaitWithdraw =
      'bill_chain_withdraw_wait_withdraw';
  static const billChainWithdrawWithdrawing = 'bill_chain_withdraw_withdrawing';
  static const billCollectionSuccess = 'bill_collection_success';
  static const billElectricOfflineComplete = 'bill_electric_offline_complete';
  static const billElectricOfflineProcessing =
      'bill_electric_offline_processing';
  static const billElectricPaid = 'bill_electric_paid';
  static const billElectricPayFail = 'bill_electric_pay_fail';
  static const billElectricPayTimeout = 'bill_electric_pay_timeout';
  static const billElectricPaying = 'bill_electric_paying';
  static const billElectricPendingPay = 'bill_electric_pending_pay';
  static const billElectricRefundFail = 'bill_electric_refund_fail';
  static const billElectricRefunded = 'bill_electric_refunded';
  static const billElectricRefunding = 'bill_electric_refunding';
  static const billExchangeExchanging = 'bill_exchange_exchanging';
  static const billExchangeFail = 'bill_exchange_fail';
  static const billExchangePayCancel = 'bill_exchange_pay_cancel';
  static const billExchangePayTimeout = 'bill_exchange_pay_timeout';
  static const billExchangeSuccess = 'bill_exchange_success';
  static const billExchangeWaitingPay = 'bill_exchange_waiting_pay';
  static const billFiatRefundRefundSuccess = 'bill_fiat_refund_refund_success';
  static const billFiatWithdrawFreezeFail = 'bill_fiat_withdraw_freeze_fail';
  static const billFiatWithdrawInit = 'bill_fiat_withdraw_init';
  static const billFiatWithdrawInitFail = 'bill_fiat_withdraw_init_fail';
  static const billFiatWithdrawPaid = 'bill_fiat_withdraw_paid';
  static const billFiatWithdrawPayCancel = 'bill_fiat_withdraw_pay_cancel';
  static const billFiatWithdrawPaying = 'bill_fiat_withdraw_paying';
  static const billFiatWithdrawRefuseToRefund =
      'bill_fiat_withdraw_refuse_to_refund';
  static const billFiatWithdrawRefuseToRefundFail =
      'bill_fiat_withdraw_refuse_to_refund_fail';
  static const billFiatWithdrawRefuseToRefunding =
      'bill_fiat_withdraw_refuse_to_refunding';
  static const billFiatWithdrawRefused = 'bill_fiat_withdraw_refused';
  static const billFiatWithdrawSettleFail = 'bill_fiat_withdraw_settle_fail';
  static const billFiatWithdrawSuccess = 'bill_fiat_withdraw_success';
  static const billFiatWithdrawTimeoutClosed =
      'bill_fiat_withdraw_timeout_closed';
  static const billFiatWithdrawWaitAudit = 'bill_fiat_withdraw_wait_audit';
  static const billFiatWithdrawWaitPay = 'bill_fiat_withdraw_wait_pay';
  static const billFiatWithdrawWaitWithdraw =
      'bill_fiat_withdraw_wait_withdraw';
  static const billFiatWithdrawWithdrawing = 'bill_fiat_withdraw_withdrawing';
  static const billFinCurrentInterestInit = 'bill_fin_current_interest_init';
  static const billFinCurrentInterestInitSuccess =
      'bill_fin_current_interest_init_success';
  static const billFinCurrentInterestTransferFail =
      'bill_fin_current_interest_transfer_fail';
  static const billFinCurrentInterestTransferPending =
      'bill_fin_current_interest_transfer_pending';
  static const billFinCurrentInterestTransferSuccess =
      'bill_fin_current_interest_transfer_success';
  static const billFinCurrentPayFail = 'bill_fin_current_pay_fail';
  static const billFinCurrentPayTimeout = 'bill_fin_current_pay_timeout';
  static const billFinCurrentPaying = 'bill_fin_current_paying';
  static const billFinCurrentPosition = 'bill_fin_current_position';
  static const billFinCurrentRansomCheckPass =
      'bill_fin_current_ransom_check_pass';
  static const billFinCurrentRansomCheckRefuse =
      'bill_fin_current_ransom_check_refuse';
  static const billFinCurrentRansomChecking =
      'bill_fin_current_ransom_checking';
  static const billFinCurrentRansomIng = 'bill_fin_current_ransom_ing';
  static const billFinCurrentRansomRansomFail =
      'bill_fin_current_ransom_ransom_fail';
  static const billFinCurrentRansomRansomPending =
      'bill_fin_current_ransom_ransom_pending';
  static const billFinCurrentRansomRansomSuccess =
      'bill_fin_current_ransom_ransom_success';
  static const billFinCurrentRansomSuccess = 'bill_fin_current_ransom_success';
  static const billFinCurrentRansomToCheck = 'bill_fin_current_ransom_to_check';
  static const billFinCurrentRansomTransferFail =
      'bill_fin_current_ransom_transfer_fail';
  static const billFinCurrentToPay = 'bill_fin_current_to_pay';
  static const billFinTermInterestComplete = 'bill_fin_term_interest_complete';
  static const billFinTermInterestInterestComplete =
      'bill_fin_term_interest_interest_complete';
  static const billFinTermInterestInterestSending =
      'bill_fin_term_interest_interest_sending';
  static const billFinTermInterestNeedNotInterest =
      'bill_fin_term_interest_need_not_interest';
  static const billFinTermInterestSending = 'bill_fin_term_interest_sending';
  static const billFinTermInterestWait = 'bill_fin_term_interest_wait';
  static const billFinTermPayFail = 'bill_fin_term_pay_fail';
  static const billFinTermPayTimeout = 'bill_fin_term_pay_timeout';
  static const billFinTermPaying = 'bill_fin_term_paying';
  static const billFinTermPosition = 'bill_fin_term_position';
  static const billFinTermRansomCheckPass = 'bill_fin_term_ransom_check_pass';
  static const billFinTermRansomCheckRefuse =
      'bill_fin_term_ransom_check_refuse';
  static const billFinTermRansomChecking = 'bill_fin_term_ransom_checking';
  static const billFinTermRansomIng = 'bill_fin_term_ransom_ing';
  static const billFinTermRansomInterestSuccess =
      'bill_fin_term_ransom_interest_success';
  static const billFinTermRansomRansomFail = 'bill_fin_term_ransom_ransom_fail';
  static const billFinTermRansomRansomPending =
      'bill_fin_term_ransom_ransom_pending';
  static const billFinTermRansomRansomSuccess =
      'bill_fin_term_ransom_ransom_success';
  static const billFinTermRansomSuccess = 'bill_fin_term_ransom_success';
  static const billFinTermRansomToCheck = 'bill_fin_term_ransom_to_check';
  static const billFinTermRansomTransferFail =
      'bill_fin_term_ransom_transfer_fail';
  static const billFinTermToPay = 'bill_fin_term_to_pay';
  static const billMerchantCollectionSuccess =
      'bill_merchant_collection_success';
  static const billMerchantPayMerchantClose =
      'bill_merchant_pay_merchant_close';
  static const billMerchantPayPayFail = 'bill_merchant_pay_pay_fail';
  static const billMerchantPayPayPending = 'bill_merchant_pay_pay_pending';
  static const billMerchantPayPaySuccess = 'bill_merchant_pay_pay_success';
  static const billMerchantPayRefundSuccess =
      'bill_merchant_pay_refund_success';
  static const billMerchantPaySuccess = 'bill_merchant_pay_success';
  static const billMerchantPayTimeOutClose = 'bill_merchant_pay_time_out_close';
  static const billMerchantPayUserClose = 'bill_merchant_pay_user_close';
  static const billMerchantPayWaittingPay = 'bill_merchant_pay_waitting_pay';
  static const billMerchantTransferInFailure =
      'bill_merchant_transfer_in_failure';
  static const billMerchantTransferInProcessing =
      'bill_merchant_transfer_in_processing';
  static const billMerchantTransferInSuccess =
      'bill_merchant_transfer_in_success';
  static const billMerchantTransferOutFailure =
      'bill_merchant_transfer_out_failure';
  static const billMerchantTransferOutProcessing =
      'bill_merchant_transfer_out_processing';
  static const billMerchantTransferOutSuccess =
      'bill_merchant_transfer_out_success';
  static const billMobileRechargePaid = 'bill_mobile_recharge_paid';
  static const billMobileRechargePayFail = 'bill_mobile_recharge_pay_fail';
  static const billMobileRechargePayTimeout =
      'bill_mobile_recharge_pay_timeout';
  static const billMobileRechargePaying = 'bill_mobile_recharge_paying';
  static const billMobileRechargePendingPay =
      'bill_mobile_recharge_pending_pay';
  static const billMobileRechargeRechargeFail =
      'bill_mobile_recharge_recharge_fail';
  static const billMobileRechargeRechargeSuccess =
      'bill_mobile_recharge_recharge_success';
  static const billMobileRechargeRecharging = 'bill_mobile_recharge_recharging';
  static const billMobileRechargeRefundFail =
      'bill_mobile_recharge_refund_fail';
  static const billMobileRechargeRefunded = 'bill_mobile_recharge_refunded';
  static const billMobileRechargeRefunding = 'bill_mobile_recharge_refunding';
  static const billPasswordTransferInSuccess =
      'bill_password_transfer_in_success';
  static const billPasswordTransferOutComplete =
      'bill_password_transfer_out_complete';
  static const billPasswordTransferOutPasswordErrorTimesLimit =
      'bill_password_transfer_out_password_error_times_limit';
  static const billPasswordTransferOutPasswordErrorTimesLimitRefundFail =
      'bill_password_transfer_out_password_error_times_limit_refund_fail';
  static const billPasswordTransferOutPasswordErrorTimesLimitRefunded =
      'bill_password_transfer_out_password_error_times_limit_refunded';
  static const billPasswordTransferOutPasswordErrorTimesLimitRefunding =
      'bill_password_transfer_out_password_error_times_limit_refunding';
  static const billPasswordTransferOutPasswordErrorTimesLimitWaitRefund =
      'bill_password_transfer_out_password_error_times_limit_wait_refund';
  static const billPasswordTransferOutPayCancel =
      'bill_password_transfer_out_pay_cancel';
  static const billPasswordTransferOutPayExpire =
      'bill_password_transfer_out_pay_expire';
  static const billPasswordTransferOutPayFail =
      'bill_password_transfer_out_pay_fail';
  static const billPasswordTransferOutPaySuccess =
      'bill_password_transfer_out_pay_success';
  static const billPasswordTransferOutPaying =
      'bill_password_transfer_out_paying';
  static const billPasswordTransferOutReceiveExpire =
      'bill_password_transfer_out_receive_expire';
  static const billPasswordTransferOutReceiveExpireRefundFail =
      'bill_password_transfer_out_receive_expire_refund_fail';
  static const billPasswordTransferOutReceiveExpireRefunded =
      'bill_password_transfer_out_receive_expire_refunded';
  static const billPasswordTransferOutReceiveExpireRefunding =
      'bill_password_transfer_out_receive_expire_refunding';
  static const billPasswordTransferOutReceiveExpireWaitRefund =
      'bill_password_transfer_out_receive_expire_wait_refund';
  static const billPasswordTransferOutReceiveFail =
      'bill_password_transfer_out_receive_fail';
  static const billPasswordTransferOutReceiveFailRefundFail =
      'bill_password_transfer_out_receive_fail_refund_fail';
  static const billPasswordTransferOutReceiveFailRefunded =
      'bill_password_transfer_out_receive_fail_refunded';
  static const billPasswordTransferOutReceiveFailRefunding =
      'bill_password_transfer_out_receive_fail_refunding';
  static const billPasswordTransferOutReceiveFailWaitRefund =
      'bill_password_transfer_out_receive_fail_wait_refund';
  static const billPasswordTransferOutReceiving =
      'bill_password_transfer_out_receiving';
  static const billPasswordTransferOutRefundFail =
      'bill_password_transfer_out_refund_fail';
  static const billPasswordTransferOutRefunded =
      'bill_password_transfer_out_refunded';
  static const billPasswordTransferOutRefunding =
      'bill_password_transfer_out_refunding';
  static const billPasswordTransferOutWaitPay =
      'bill_password_transfer_out_wait_pay';
  static const billPaymentFail = 'bill_payment_fail';
  static const billPaymentPayCancel = 'bill_payment_pay_cancel';
  static const billPaymentPayExpire = 'bill_payment_pay_expire';
  static const billPaymentPaying = 'bill_payment_paying';
  static const billPaymentSuccess = 'bill_payment_success';
  static const billPaymentWaitPay = 'bill_payment_wait_pay';
  static const billRedPacketReceiveSuccess = 'bill_red_packet_receive_success';
  static const billRedPacketSendCreateFail = 'bill_red_packet_send_create_fail';
  static const billRedPacketSendFinish = 'bill_red_packet_send_finish';
  static const billRedPacketSendInit = 'bill_red_packet_send_init';
  static const billRedPacketSendPaid = 'bill_red_packet_send_paid';
  static const billRedPacketSendPayCancel = 'bill_red_packet_send_pay_cancel';
  static const billRedPacketSendPayExpire = 'bill_red_packet_send_pay_expire';
  static const billRedPacketSendPayFail = 'bill_red_packet_send_pay_fail';
  static const billRedPacketSendPaying = 'bill_red_packet_send_paying';
  static const billRedPacketSendPendingPay = 'bill_red_packet_send_pending_pay';
  static const billRedPacketSendPendingRefund =
      'bill_red_packet_send_pending_refund';
  static const billRedPacketSendReceiving = 'bill_red_packet_send_receiving';
  static const billRedPacketSendRefund = 'bill_red_packet_send_refund';
  static const billRedPacketSendRefundFail = 'bill_red_packet_send_refund_fail';
  static const billRedPacketSendRefunding = 'bill_red_packet_send_refunding';
  static const billTransferInSuccess = 'bill_transfer_in_success';
  static const billTransferInTransferSuccess =
      'bill_transfer_in_transfer_success';
  static const billTransferOutFail = 'bill_transfer_out_fail';
  static const billTransferOutIncomeIng = 'bill_transfer_out_income_ing';
  static const billTransferOutPayCancel = 'bill_transfer_out_pay_cancel';
  static const billTransferOutPayTimeout = 'bill_transfer_out_pay_timeout';
  static const billTransferOutPaying = 'bill_transfer_out_paying';
  static const billTransferOutSuccess = 'bill_transfer_out_success';
  static const billTransferOutTransferFail = 'bill_transfer_out_transfer_fail';
  static const billTransferOutTransferSuccess =
      'bill_transfer_out_transfer_success';
  static const billTransferOutWaitPay = 'bill_transfer_out_wait_pay';
  static const billWaterOfflineComplete = 'bill_water_offline_complete';
  static const billWaterOfflineProcessing = 'bill_water_offline_processing';
  static const billWaterPaid = 'bill_water_paid';
  static const billWaterPayFail = 'bill_water_pay_fail';
  static const billWaterPayTimeout = 'bill_water_pay_timeout';
  static const billWaterPaying = 'bill_water_paying';
  static const billWaterPendingPay = 'bill_water_pending_pay';
  static const billWaterRefundFail = 'bill_water_refund_fail';
  static const billWaterRefunded = 'bill_water_refunded';
  static const billWaterRefunding = 'bill_water_refunding';

  final String id;

  const BillStatus(this.id);

  String get localizedName => t.bill.statuses[id] ?? id;
  String translatedName(Translations t) => t.bill.statuses[id] ?? id;
}
