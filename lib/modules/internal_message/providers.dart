import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../common/providers/values.dart';
import '../../models/paginations.dart';
import '../../utils/misc.dart';
import 'apis.dart';
import 'models.dart';

part 'providers.g.dart';

final noteTransactionFirstIdProvider = nullableValueProvider<int>(
  'noteTransactionFirstId',
);

final noteSystemFirstIdProvider = nullableValueProvider<int>(
  'noteSystemFirstId',
);

// const _pageSize = 15;
const _limit = 10;

@riverpod
class UnreadNoteList extends _$UnreadNoteList {
  @override
  Future<List<Note>> build() async {
    final notes = await ref.read(apiNoteGetUnreadListProvider.future);
    return notes;
  }

  Future<void> remove(Note note) async {
    await future;
    final notes = List<Note>.from(state.requireValue);
    notes.remove(note);
    state = AsyncData(notes);
    await ref.read(apiNoteMarkOneAsReadProvider(noteId: note.id).future);
    ref.invalidateSelf();
  }
}

@riverpod
class NoteTransactionPagination extends _$NoteTransactionPagination {
  final _type = NoteType.TRANSACTION_NOTIFICATION;

  @override
  Future<LimitedPagination<Note>> build() async {
    final pagination = await ref.read(
      apiNoteGetPaginationProvider(type: _type, limit: _limit).future,
    );
    ref
        .read(noteTransactionFirstIdProvider.notifier)
        .set(pagination.items.firstOrNull?.id);
    return pagination;
  }

  Future<void> loadMore() async {
    await delayThrowingException(() async {
      final lastPagination = state.requireValue;
      final pagination = await ref.read(
        apiNoteGetPaginationProvider(
          type: _type,
          lastId: lastPagination.items.lastOrNull?.id,
          limit: _limit,
        ).future,
      );
      state = AsyncData(pagination.mergeLastItems(lastPagination.items));
    });
  }
}

@riverpod
class NoteSystemPagination extends _$NoteSystemPagination {
  final _type = NoteType.SYSTEM_NOTIFICATION;

  @override
  Future<LimitedPagination<Note>> build() async {
    final pagination = await ref.read(
      apiNoteGetPaginationProvider(type: _type, limit: _limit).future,
    );
    ref
        .read(noteSystemFirstIdProvider.notifier)
        .set(pagination.items.firstOrNull?.id);
    return pagination;
  }

  Future<void> loadMore() async {
    await delayThrowingException(() async {
      final lastPagination = state.requireValue;
      final pagination = await ref.read(
        apiNoteGetPaginationProvider(
          type: _type,
          lastId: lastPagination.items.lastOrNull?.id,
          limit: _limit,
        ).future,
      );
      state = AsyncData(pagination.mergeLastItems(lastPagination.items));
    });
  }
}
