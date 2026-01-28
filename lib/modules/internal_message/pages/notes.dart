import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loadmore_listview/loadmore_listview.dart';

import '../../../extensions/object.dart';
import '../../../i18n/strings.g.dart';
import '../../../models/paginations.dart';
import '../../../providers/me.dart';
import '../../../utils/colors.dart';
import '../../../widgets/tiles.dart';
import '../../../widgets/views.dart';
import '../apis.dart';
import '../models.dart';
import '../providers.dart';
import '../widgets.dart';

// import '../extensions/object.dart';
// import '../i18n/strings.g.dart';
// import '../models/notes.dart';
// import '../models/pagination.dart';
// import '../providers/apis.dart';
// import '../providers/notes.dart';
// import '../providers/paginations.dart';
// import '../utils/colors.dart';
// import '../widgets/tiles.dart';
// import '../widgets/views.dart';

const _textColor = Color(0xFF111111);

class NotesPage extends ConsumerStatefulWidget {
  const NotesPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _NotesPageState();
}

class _NotesPageState extends ConsumerState<NotesPage> {
  @override
  Widget build(BuildContext context) {
    ref.watch(noteTransactionFirstIdProvider);
    ref.watch(noteSystemFirstIdProvider);
    final transactionNoteCount =
        ref
            .watch(
              apiNoteGetCountProvider(type: NoteType.TRANSACTION_NOTIFICATION),
            )
            .value ??
        0;
    final transactionTab = _buildTab(
      badgeCount: transactionNoteCount,
      child: Tab(text: t.notes.transaction),
    );
    final systemNoteCount =
        ref
            .watch(apiNoteGetCountProvider(type: NoteType.SYSTEM_NOTIFICATION))
            .value ??
        0;
    final systemTab = _buildTab(
      badgeCount: systemNoteCount,
      child: Tab(text: t.notes.system),
    );

    final tabs = [
      (transactionTab, const _TransactionNoteListView()),
      (systemTab, const _SystemNoteListView()),
    ];
    return DefaultTabController(
      initialIndex: 0,
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          scrolledUnderElevation: 0,
          title: TabBar(
            tabs: tabs.map((e) => e.$1).toList(),
            indicatorColor: AppColors.background,
            dividerColor: Colors.transparent,
            labelStyle: const TextStyle(
              color: _textColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            unselectedLabelStyle: const TextStyle(
              color: _textColor,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          actions: [const SizedBox(width: 40)],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: TabBarView(children: tabs.map((e) => e.$2).toList()),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void deactivate() {
    super.deactivate();

    final transactionFirstId = ref.read(noteTransactionFirstIdProvider);
    final transactionUnreadCount =
        ref
            .read(
              apiNoteGetCountProvider(type: NoteType.TRANSACTION_NOTIFICATION),
            )
            .value ??
        0;
    final systemFirstId = ref.read(noteSystemFirstIdProvider);
    final systemUnreadCount =
        ref
            .read(apiNoteGetCountProvider(type: NoteType.SYSTEM_NOTIFICATION))
            .value ??
        0;
    ref.markNotesAsRead(
      transactionFirstId: transactionFirstId,
      transactionUnreadCount: transactionUnreadCount,
      systemFirstId: systemFirstId,
      systemUnreadCount: systemUnreadCount,
    );
  }

  Widget _buildTab({required Widget child, required int badgeCount}) {
    return badgeCount > 0
        ? Badge(
            backgroundColor: Colors.red,
            offset: const Offset(12, 0),
            label: Text('$badgeCount'),
            child: child,
          )
        : child;
  }
}

class _TransactionNoteListView extends ConsumerWidget {
  final _paginationProvider = noteTransactionPaginationProvider;

  const _TransactionNoteListView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncPagination = ref.watch(_paginationProvider).unwrapPrevious();
    return switch (asyncPagination) {
      AsyncLoading() => const LoadingView(),
      AsyncData(value: final pagination) =>
        pagination.items.isEmpty
            ? RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () => ref.refresh(_paginationProvider.future),
                child: Stack(children: [ListView(), const BlankView()]),
              )
            : _listView(ref, pagination),
      AsyncError(:final error) => ErrorView(
        error: error.errorMessage ?? t.error.common.network,
        onPressed: () => ref.invalidate(_paginationProvider),
      ),
    };
  }

  Widget _listView(WidgetRef ref, LimitedPagination<Note> pagination) {
    final items = pagination.items;
    return LoadMoreListView.separated(
      itemBuilder: (BuildContext context, int index) =>
          TransactionNoteTile(items[index]),
      separatorBuilder: (BuildContext context, int index) =>
          const SizedBox(height: 16),
      itemCount: items.length,
      hasMoreItem: pagination.hasMoreItems,
      loadMoreWidget: const LoadMoreTile(),
      onLoadMore: () => ref.read(_paginationProvider.notifier).loadMore(),
      onRefresh: () => ref.refresh(_paginationProvider.future),
    );
  }
}

class _SystemNoteListView extends ConsumerWidget {
  final _paginationProvider = noteSystemPaginationProvider;

  const _SystemNoteListView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncPagination = ref.watch(_paginationProvider).unwrapPrevious();
    return switch (asyncPagination) {
      AsyncLoading() => const LoadingView(),
      AsyncData(value: final pagination) =>
        pagination.items.isEmpty
            ? RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () => ref.refresh(_paginationProvider.future),
                child: Stack(children: [ListView(), const BlankView()]),
              )
            : _listView(ref, pagination),
      AsyncError(:final error) => ErrorView(
        error: error.errorMessage ?? t.error.common.network,
        onPressed: () => ref.invalidate(_paginationProvider),
      ),
    };
  }

  Widget _listView(WidgetRef ref, LimitedPagination<Note> pagination) {
    final items = pagination.items;
    return LoadMoreListView.separated(
      itemBuilder: (BuildContext context, int index) =>
          SystemNoteTile(items[index]),
      separatorBuilder: (BuildContext context, int index) =>
          const SizedBox(height: 16),
      itemCount: items.length,
      hasMoreItem: pagination.hasMoreItems,
      loadMoreWidget: const LoadMoreTile(),
      onLoadMore: () => ref.read(_paginationProvider.notifier).loadMore(),
      onRefresh: () => ref.refresh(_paginationProvider.future),
    );
  }
}

extension on WidgetRef {
  Future<void> markNotesAsRead({
    int? transactionFirstId,
    required int transactionUnreadCount,
    int? systemFirstId,
    required int systemUnreadCount,
  }) async {
    if (transactionFirstId != null && transactionUnreadCount > 0) {
      await read(
        apiNoteMarkBatchAsReadProvider(
          type: NoteType.TRANSACTION_NOTIFICATION,
          noteId: transactionFirstId,
        ).future,
      );
    }
    if (systemFirstId != null && systemUnreadCount > 0) {
      await read(
        apiNoteMarkBatchAsReadProvider(
          type: NoteType.SYSTEM_NOTIFICATION,
          noteId: systemFirstId,
        ).future,
      );
    }
    ref.invalidate(unreadNoteListProvider);
  }
}
