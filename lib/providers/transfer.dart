
import 'package:decimal/decimal.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../models/transfer.dart';
import '../providers/dio.dart';
import '../i18n/strings.g.dart';

part 'transfer.g.dart';

/// 获取转账开关配置
@riverpod
Future<List> getTransferSwitchConfig(Ref ref) async {
  final dio = ref.read(dioProvider);
  final response = await dio.get('/mini/transfer/getConfigList',);
  return response.data['data'];
}

/// 查询Lanton账号是否存在
@riverpod
Future<TransferUser> checkTransferExist(Ref ref, String accountId) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/user/detail', data: { 'bizNo': accountId, });
  return TransferUser.from(response.data['data']);
}

/// 查询bakong银行账户是否存在
@riverpod
Future<TransferUser> checkBakongBankTransferExist(Ref ref, String bankId, String accountId) async {
  final dio = ref.read(dioProvider);
  final data = { 'accountNumber': accountId, 'participantCode': bankId };
  final response = await dio.post('/mini/bakong/checkBankUserAccountInfo', data: data);
  return TransferUser.fromBank(response.data['data']['accountData']);
}

/// 查询bakong钱包账户是否存在
@riverpod
Future<TransferUser> checkBakongWalletTransferExist(Ref ref, {
  required String mobileArea,
  required String mobile,
}) async {
  final dio = ref.read(dioProvider);
  final data = { 'mobileArea': mobileArea, 'mobile': mobile };
  /// Case 1: 如果是lanton内部用户, 走内转
  var response = await dio.post('/mini/bakong/checkInnerDetail', data: data);
  if (response.data != null) {
    var user = response.data['data'];
    return TransferUser.from(user);
  }
  /// Case 2: 如果不是lanton内部用户, 走钱包
  response = await dio.post('/mini/bakong/queryAccountByMobile', data: data);
  final user = response.data['data'];
  if (user == null) {
    throw t.transfer.notExist;
  }
  if (user['frozen'] == true) {
    throw t.transfer.userFrozen;
  }
  if (user['accountStatus'].toLowerCase() == 'deactivated') {
    throw t.transfer.userDeactived;
  }
  return TransferUser.fromWallet({...user, ...data});
}

/// 创建账单
@riverpod
Future<Map> createTransferOrder(Ref ref, Map options) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/mini/transfer/orderCreate', data: options);
  return response.data['data'];
}

/// 支付
@riverpod
Future<Map> payTransferOrder(Ref ref, Map options) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/mini/transfer/orderCreatePay', data: options);
  return response.data['data'];
}

/// 查询账单信息
@riverpod
Future<TransferPaymentResult> getTransferOrder(Ref ref, String orderId) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post(
    '/mini/transfer/orderInfo', 
    data: { 'transferCode': orderId, },
  );
  return TransferPaymentResult.from(response.data['data']);
}

@riverpod
Future<ScanToPayResult> getScanToPayOrder(Ref ref, String orderId) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post(
    '/mini/transfer/orderInfo', 
    data: { 'transferCode': orderId, },
  );
  return ScanToPayResult.from(response.data['data']);
}

/// 获取转账配置详情
@riverpod
Future<List<TransferCoin>> getTransferConfig(Ref ref, {
  String? bizType,
  int? dr,
}) async {
  final dio = ref.watch(dioProvider);
  final queryParams = {
    if (bizType != null) 'bizType': bizType,
    if (dr != null) 'dr': dr,
  };
  final response = await dio.get('/mini/transfer/getConfigDetail', queryParameters: queryParams);
  final data = response.data['data']['configDetails'];
  return data.map<TransferCoin>((e) => TransferCoin.fromJson(e)).toList();
}

/// 获取bakong转账配置详情
/// 
/// [bizType] TRANSFER_BANK|TRANSFER_WALLET|TRANSFER_BAKONG_WALLET
@riverpod
Future<List<TransferCoin>> getBakongTransferConfig(Ref ref, String bizType) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.get('/mini/transfer/getConfigDetail?bizType=$bizType');
  final data = response.data['data']['configDetails'];
  return data.map<TransferCoin>((e) => TransferCoin.fromJson(e)).toList();
}

/// 获取Bakong银行信息
@riverpod
Future<List<TransferBank>> getBakongBanks(Ref ref) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/mini/bakong/institution');
  return response.data['data'].map<TransferBank>((e) => TransferBank.bakong(e)).toList();
}

/// 创建转账到Bakong银行的订单
@riverpod
Future<Map> createTransfer2BakongBankOrder(Ref ref, Map options) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/mini/bakong/create/casa2casa', data: options);
  return response.data['data'];
}

/// 创建bakong wallet订单
@riverpod
Future<Map> createTransfer2BakongWalletOrder(Ref ref, Map options) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/mini/bakong/create/casa2wallet', data: options);
  return response.data['data'];
}

/// 支付Bakong订单
@riverpod
Future<Map> payTransfer2BakongOrder(Ref ref, Map options) async {
  final dio = ref.read(dioProvider);
  final response = await dio.post('/mini/bakong/pay', data: options);
  return response.data['data'];
}


@riverpod
class TransferSelectedBank extends _$TransferSelectedBank {
  @override
  TransferBank? build() {
    return null;
  }

  void set(TransferBank bank) {
    state = bank;
  }
}

@riverpod
class TransferAccount extends _$TransferAccount {
  @override
  TransferUser? build(String? initialId) {
    if (initialId != null) {
      return TransferUser(id: initialId, isKyced: false);
    }
    return null;
  }

  void setUser(TransferUser user) {
    state = user;
  }
}

@riverpod
class TransferAmount extends _$TransferAmount {
  @override
  String? build(String? value) {
    return value;
  }

  void set(String text) {
    state = text;
  }
}

@riverpod
class TransferSelectedCoin extends _$TransferSelectedCoin {

  /// [bizType] TRANSFER | TRANSFER_BANK | TRANSFER_WALLET
  @override
  Future<TransferCoin?> build({ required String bizType, String? coin }) async {
    final coins = switch (bizType) {
      'TRANSFER' => await ref.watch(getTransferConfigProvider().future),
      _ => await ref.watch(getBakongTransferConfigProvider(bizType).future)
    };
    final index = coins.indexWhere((e) => e.currencyCode == coin);
    if (index >= 0) {
      return coins[index];
    }
    if (coins.isNotEmpty) {
      return coins[0];
    }
    return null;
  }

  void set(TransferCoin value) {
    state = AsyncData(value);
  }

  void reload() {
    switch (bizType) {
      case 'TRANSFER': 
        ref.invalidate(getTransferConfigProvider);
        break;
      default:
        ref.invalidate(getBakongTransferConfigProvider);
    }
  }
}

@riverpod
class TransferEnabledSubmit extends _$TransferEnabledSubmit {
  
  @override
  bool build(String? initUser, String? initAmount, String? initCoin, TransferMode mode) {
    final user = ref.watch(transferAccountProvider(initUser));
    final amount = ref.watch(transferAmountProvider(initAmount));
    final coin = ref.watch(transferSelectedCoinProvider(bizType: mode.bizType));
    if (user == null) {
      return false;
    }
    if (amount == null || amount.isEmpty) {
      return false;
    }
    final decimalAmount = Decimal.tryParse(amount);
    if (decimalAmount == null) {
      return false;
    }
    final coin_ = switch (coin) {
      AsyncData(:final value) => value,
      _ => null,
    };
    if (coin_ == null) {
      return false;
    }
    if (coin_.transferMin != null && decimalAmount < Decimal.parse(coin_.transferMin!)) {
      return false;
    }
    if (coin_.transferMax != null && decimalAmount > Decimal.parse(coin_.transferMax!)) {
      return false;
    }
    return true;
  }
}