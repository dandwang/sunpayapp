import 'package:flutter/cupertino.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import './dio.dart';
import '../models/paginations.dart';
import '../utils/misc.dart';
import '../models/batch_transfer.dart';

part 'batch_transfer.g.dart';

/// 批量转账详情
@riverpod
Future<BatchTransferResult> getBatchTransferDetail(Ref ref, String orderId) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.post(
    '/mini/transfer/orderInfo',
    data: {'transferCode': orderId},
  );
  try {
    return BatchTransferResult.succeed(orderId, response.data['data']);
  } catch (e) {
    debugPrint('---------> $e');
    rethrow;
  }
}

/// 获取批量转账人员信息
@riverpod
Future<Pagination<BatchTransferUser>> getBatchTransferUsers(Ref ref, {
  required String orderId,
  required int pageIndex,
  required int pageSize,
}) async {
  final body = {
    'transferCode': orderId,
    'pageIndex': pageIndex,
    'pageSize': 20
  };
  final dio = ref.read(dioProvider);
  final response = await dio.post(
    '/mini/transfer/pageTransferInRecord',
    data: body,
  );
  return Pagination<BatchTransferUser>.fromJson(
    response.data['data'],
    (json) => BatchTransferUser.fromJson(json as Map<String, dynamic>),
  );
}

@riverpod
class BatchTransferUserPagination extends _$BatchTransferUserPagination {

  @override
  Future<Pagination<BatchTransferUser>> build(String orderId) async {
    final pagination = await ref.read(
      getBatchTransferUsersProvider(
        orderId: orderId,
        pageIndex: 1,
        pageSize: 20,
      ).future,
    );
    return pagination;
  }

  Future<void> loadMore(String orderId) async {
    await delayThrowingException(() async {
      final lastPagination = state.requireValue;
      final pagination = await ref.read(
        getBatchTransferUsersProvider(
          pageIndex: lastPagination.pageNumber + 1,
          pageSize: 20,
          orderId: orderId
        ).future,
      );
      state = AsyncData(pagination.mergeLastItems(lastPagination.items));
    });
  }
}