import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loadmore_listview/loadmore_listview.dart';
import 'package:sunpay/utils/colors.dart';

import '../models/bill.dart';
import '../models/paginations.dart';
import '../providers/paginations.dart';
import 'tiles.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

class BlankView extends StatelessWidget {
  const BlankView({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: const Alignment(0, -0.2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [Image.asset('assets/blank_view.png'), Text('内容为空')],
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  final Object? error;
  final VoidCallback? onPressed;

  const ErrorView({super.key, this.error, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          Text(error?.toString() ?? '网络错误'),
          FilledButton(onPressed: onPressed, child: const Text('重试')),
        ],
      ),
    );
  }
}

class TitleTile extends StatelessWidget {
  const TitleTile(this.value, {super.key});
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 5,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AutoSizeText(
          value,
          style: const TextStyle(fontSize: 28, color: AppColors.text),
          maxLines: 1,
        ),
        Container(
          width: 22,
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ],
    );
  }
}

/// 该控件支持标题, 不支持定制样式
///
/// ```
/// +-------------------------------+----
/// |[title]                        | 25
/// +-------------------------------+----
/// |[TextField]                    | 44
/// +-------------------------------+----
/// |                    [errorText]| 20
/// +-------------------------------+----
/// ```
class TextInputView extends StatelessWidget {
  const TextInputView({
    super.key,
    this.margin = const EdgeInsets.symmetric(horizontal: 15),
    this.title,
    required this.placeholder,
    this.initialValue,
    this.errorText,
    this.leading,
    this.trailing,
    this.readOnly = false,
    this.obscureText = false,
    this.ignoreError = false,
    this.keyboardType,
    this.textInputAction,
    this.maxLength,
    required this.onChanged,
  });

  /// Geometry
  final EdgeInsetsGeometry? margin;

  /// Strings
  final String? title;
  final String placeholder;
  final String? initialValue;
  final String? errorText;

  /// Widgets
  final Widget? leading;
  final Widget? trailing;

  /// Others
  final bool readOnly;
  final bool obscureText;
  final bool ignoreError;
  final TextInputAction? textInputAction;
  final TextInputType? keyboardType;
  final int? maxLength;

  /// Callbacks
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.bodyMedium;
    final greyTextStyle = textStyle?.copyWith(color: AppColors.grey8F);

    Widget child = Container(
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.greyF5,
        borderRadius: BorderRadius.circular(6),
        border: errorText != null ? Border.all(color: Colors.red) : null,
      ),
      padding: EdgeInsets.only(
        left: leading != null ? 0 : 12,
        right: trailing != null ? 0 : 12,
      ),
      child: Row(
        children: [
          if (leading != null) leading!,
          Expanded(
            child: CupertinoTextField(
              readOnly: readOnly,
              obscureText: obscureText,
              decoration: null,
              onChanged: onChanged,
              placeholder: placeholder,
              placeholderStyle: greyTextStyle,
              style: textStyle,
              clearButtonMode: OverlayVisibilityMode.editing,
              textInputAction: textInputAction,
              keyboardType: keyboardType,
              maxLength: maxLength,
              padding: EdgeInsets.zero,
            ),
          ),
          if (trailing != null) trailing! else const SizedBox(width: 5),
        ],
      ),
    );

    child = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          SizedBox(height: 25, child: Text(title!, style: textStyle)),
        child,
        if (!ignoreError)
          SizedBox(
            height: 20,
            width: double.infinity,
            child:
                errorText != null
                    ? Text(
                      errorText!,
                      style: textStyle?.copyWith(
                        fontSize: 12,
                        color: Colors.red,
                      ),
                      textAlign: TextAlign.right,
                    )
                    : null,
          ),
      ],
    );
    if (margin != null) {
      child = Padding(padding: margin!, child: child);
    }
    return child;
  }
}

/// 选择视图
/// +----------------------------------+
/// | [title]                          |
/// |+--------------------------------+|
/// ||[initialValue]                  ||
/// |+--------------------------------+|
/// +----------------------------------+
class SelectorView extends StatelessWidget {
  const SelectorView({
    super.key,
    this.margin = const EdgeInsets.symmetric(horizontal: 15),
    this.title,
    required this.placeholder,
    this.value,
    this.leading,
    this.onTap,
  });

  /// Geometry
  final EdgeInsetsGeometry? margin;

  /// Strings
  final String? title;
  final String placeholder;
  final String? value;

  /// Widgets
  final Widget? leading;

  /// Callbacks
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    var textStyle = Theme.of(context).textTheme.bodyMedium;
    var greyTextStyle = textStyle;
    if (value == null || value!.isEmpty) {
      greyTextStyle = greyTextStyle?.copyWith(color: AppColors.grey8F);
    }

    var text = value;
    if (value == null || value!.isEmpty) {
      text = placeholder;
    }

    Widget child = Container(
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.greyF5,
        borderRadius: BorderRadius.circular(6),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (leading != null) leading!,
          if (leading != null) const SizedBox(width: 5),
          Expanded(child: Text(text!, style: greyTextStyle)),
          if (onTap != null)
            const Icon(Icons.arrow_drop_down, color: Color(0xFFA3A3A3)),
        ],
      ),
    );
    if (onTap != null) {
      child = CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: onTap,
        child: child,
      );
    }

    child = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          SizedBox(height: 25, child: Text(title!, style: textStyle)),
        child,
      ],
    );
    if (margin != null) {
      child = Padding(padding: margin!, child: child);
    }
    return child;
  }
}

class BillListView extends ConsumerWidget {
  final String? symbol;
  const BillListView({super.key, this.symbol});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncPagination = ref.watch(_provider);
    return switch (asyncPagination) {
      AsyncData(value: final pagination) =>
        pagination.items.isEmpty
            ? const BlankView()
            : _listView(ref, pagination),
      AsyncValue(isLoading: true) => const LoadingView(),
      AsyncValue(:final error) => ErrorView(
        error: error,
        onPressed: () {
          ref.invalidate(_provider);
        },
      ),
    };
  }

  BillPaginationProvider get _provider => billPaginationProvider(symbol);

  Widget _listView(WidgetRef ref, Pagination<BillItem> pagination) {
    final dailyBills = makeDailyBillList(pagination.items);
    return LoadMoreListView.separated(
      itemBuilder:
          (BuildContext context, int index) => DailyBillTile(dailyBills[index]),
      separatorBuilder:
          (BuildContext context, int index) => const SizedBox(height: 16),
      itemCount: dailyBills.length,
      hasMoreItem: pagination.hasMoreItems,
      loadMoreWidget: const LoadMoreTile(),
      onLoadMore: () => ref.read(_provider.notifier).loadMore(),
      onRefresh: () => ref.refresh(_provider.future),
    );
  }
}

// class _OrderList extends ConsumerWidget {
//   const _OrderList();

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final asyncPagination = ref.watch(orderPaginationProvider);
//     return switch (asyncPagination) {
//       AsyncData(value: final pagination) =>
//         pagination.items.isEmpty
//             ? const BlankView()
//             : _listView(ref, pagination),
//       AsyncValue(isLoading: true) => const LoadingView(),
//       AsyncValue(:final error) => ErrorView(
//         error: error,
//         onPressed: () {
//           ref.invalidate(orderPaginationProvider);
//         },
//       ),
//     };
//   }

//   Widget _listView(WidgetRef ref, Pagination<Order> pagination) =>
//       LoadMoreListView.separated(
//         itemBuilder:
//             (BuildContext context, int index) =>
//                 OrderTile(pagination.items[index]),
//         separatorBuilder:
//             (BuildContext context, int index) => const SizedBox(height: 16),
//         itemCount: pagination.items.length,
//         hasMoreItem: pagination.hasMoreItems,
//         loadMoreWidget: const LoadMoreTile(),
//         onLoadMore: () => ref.read(orderPaginationProvider.notifier).loadMore(),
//         onRefresh: () => ref.refresh(orderPaginationProvider.future),
//       );
// }
