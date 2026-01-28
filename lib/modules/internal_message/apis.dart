
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../extensions/response.dart';
import '../../models/paginations.dart';
import '../../providers/dio.dart';
import 'models.dart';

part 'apis.g.dart';

@riverpod
Future<int> apiNoteGetCount(Ref ref, {NoteType? type}) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.post(
    '/message/internal/unread/count',
    data: {'type': type?.name},
  );
  final list = response.apiData as List;
  final notes = list.map((e) => NoteCount.fromJson(e)).toList();
  var count = 0;
  for (var note in notes) {
    if (type == null || note.type == type.name) {
      count += note.count;
    }
  }
  return count;
}

@riverpod
Future<LimitedPagination<Note>> apiNoteGetPagination(
  Ref ref, {
  NoteType? type,
  int? lastId,
  required int limit,
}) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.post(
    '/message/internal/list',
    data: {'type': type?.name, 'lastId': lastId, 'limit': limit},
  );
  final list = response.apiData as List;
  final items = list.map((e) => Note.fromJson(e)).toList();
  final hasMoreItems = items.length == limit;
  return LimitedPagination(
    lastId: items.lastOrNull?.id,
    hasMoreItems: hasMoreItems,
    items: items,
  );
}

@riverpod
Future<List<Note>> apiNoteGetUnreadList(Ref ref) async {
  final dio = ref.watch(dioProvider);
  final response = await dio.post('/message/internal/unread/list', data: {});
  final list = response.apiData as List;
  return list.map((e) => Note.fromJson(e)).toList();
}

@riverpod
Future<void> apiNoteMarkOneAsRead(Ref ref, {required int noteId}) async {
  final dio = ref.watch(dioProvider);
  await dio.post('/message/internal/read/one', data: {'messageId': noteId});
}

@riverpod
Future<void> apiNoteMarkBatchAsRead(
  Ref ref, {
  NoteType? type,
  required int noteId,
}) async {
  final dio = ref.watch(dioProvider);
  await dio.post(
    '/message/internal/read',
    data: {'lastId': noteId, 'messageType': type?.name},
  );
}

