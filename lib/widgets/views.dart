import 'dart:math';

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loadmore_listview/loadmore_listview.dart';

import '../extensions/object.dart';
import '../i18n/strings.g.dart';
import '../models/assets.dart';
import '../models/bill.dart';
import '../models/paginations.dart';
import '../models/web.dart';
import '../providers/paginations.dart';
import '../utils/colors.dart';
import 'tiles.dart';
import '/modules/theme/providers.dart';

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
        children: [
          Image.asset('assets/blank_view.png'),
          Text(t.common.blankContent),
        ],
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  final Object error;
  final VoidCallback? onPressed;

  const ErrorView({super.key, required this.error, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          Text(error.errorMessage ?? t.error.common.network),
          FilledButton(onPressed: onPressed, child: Text(t.common.retry)),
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
/// |[title]              [subtitle]| 25
/// +-------------------------------+----
/// |[TextField]                    | 44
/// +-------------------------------+----
/// |                    [errorText]| 20
/// +-------------------------------+----
/// ```
class TextInputView extends ConsumerWidget {
  const TextInputView({
    super.key,
    this.margin = const EdgeInsets.symmetric(horizontal: 15),
    this.title,
    required this.placeholder,
    this.errorText,
    this.subtitle,
    this.leading,
    this.trailing,
    this.focusNode,
    this.controller,
    this.readOnly = false,
    this.obscureText = false,
    this.ignoreError = false,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.maxLength,
    this.inputFormatters,
    this.onChanged,
    this.useInverse = false,
  });

  /// Geometry
  final EdgeInsetsGeometry? margin;

  /// Strings
  final String? title;
  final String placeholder;
  final String? errorText;

  /// Widgets
  final Widget? subtitle;
  final Widget? leading;
  final Widget? trailing;

  /// Others
  final FocusNode? focusNode;
  final TextEditingController? controller;
  final bool readOnly;
  final bool obscureText;
  final bool ignoreError;
  final bool autofocus;
  final TextInputAction? textInputAction;
  final TextInputType? keyboardType;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;

  /// Callbacks
  final ValueChanged<String>? onChanged;

  /// 是否使用反色调(仅针对默认主题)
  final bool useInverse;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeData = ref.watch(appThemeProvider);
    final isDefaultTheme = themeData.code == null;
    Color containerColor;
    if (isDefaultTheme) {
      containerColor = switch (useInverse) {
        true => themeData.colorSchemeExtensions.inverseSurfaceContainer,
        _ => themeData.colorScheme.surfaceContainer,
      };
    } else {
      containerColor = themeData.colorScheme.surfaceContainer;
    }

    final textStyle = const TextStyle(fontSize: 14, height: 1.2);
    final greyTextStyle = textStyle.copyWith(color: AppColors.grey8F);

    const fontSize = 14.0;
    const defaultHeight = 44.0;
    final textScaler = MediaQuery.of(context).textScaler;
    final textScale = textScaler.scale(greyTextStyle.fontSize ?? fontSize) / fontSize;
    final minHeight = sqrt(textScale) * defaultHeight;

    Widget child = Container(
      constraints: BoxConstraints(minHeight: minHeight),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        border: errorText != null ? Border.all(color: Colors.red) : null,
      ),
      padding: EdgeInsets.only(
        left: leading != null ? 0 : 12,
        right: trailing != null ? 0 : 12,
      ),
      child: Row(
        children: [
          ?leading,
          Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: CupertinoTextField(
                focusNode: focusNode,
                controller: controller,
                readOnly: readOnly,
                obscureText: obscureText,
                autofocus: autofocus,
                decoration: null,
                onChanged: onChanged,
                placeholder: placeholder,
                placeholderStyle: greyTextStyle,
                style: textStyle,
                clearButtonMode: readOnly
                    ? OverlayVisibilityMode.never
                    : OverlayVisibilityMode.editing,
                textInputAction: textInputAction,
                keyboardType: keyboardType,
                maxLength: maxLength,
                inputFormatters: inputFormatters,
                padding: EdgeInsets.zero,
              ),
            )
          ),
          if (trailing != null) trailing! else const SizedBox(width: 5),
        ],
      ),
    );

    child = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 25),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title!, style: textStyle),
                if (subtitle != null)
                  Flexible(child: subtitle!),
              ],
            ),
          ),
        Card(elevation: 0, color: containerColor, child: child),
        if (!ignoreError)
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 20),
            child: errorText != null
                ? Text(
                    errorText!,
                    style: textStyle.copyWith(fontSize: 12, color: Colors.red),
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
/// | [title]               [subtitle] |
/// |+--------------------------------+|
/// ||[initialValue]                  ||
/// |+--------------------------------+|
/// +----------------------------------+
class SelectorView extends ConsumerWidget {
  const SelectorView({
    super.key,
    this.margin = const EdgeInsets.symmetric(horizontal: 15),
    this.title,
    this.titleWidget,
    required this.placeholder,
    this.value,
    this.leading,
    this.subtitle,
    this.onTap,
    this.useInverse = false,
  }): assert(!(title != null && titleWidget != null));

  /// Geometry
  final EdgeInsetsGeometry? margin;

  /// Strings
  final String? title;
  final Widget? titleWidget;
  final String placeholder;
  final String? value;

  /// Widgets
  final Widget? leading;
  final Widget? subtitle;

  /// Callbacks
  final VoidCallback? onTap;

  /// 是否使用反色调(仅针对默认主题)
  final bool useInverse;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeData = ref.watch(appThemeProvider);
    final isDefaultTheme = themeData.code == null;
    Color containerColor;
    if (isDefaultTheme) {
      containerColor = switch (useInverse) {
        true => themeData.colorSchemeExtensions.inverseSurfaceContainer,
        _ => themeData.colorScheme.surfaceContainer,
      };
    } else {
      containerColor = themeData.colorScheme.surfaceContainer;
    }

    var textStyle = Theme.of(context).textTheme.bodyMedium;
    var greyTextStyle = textStyle;
    if (value == null || value!.isEmpty) {
      greyTextStyle = greyTextStyle?.copyWith(color: AppColors.grey8F);
    }

    var text = value;
    if (value == null || value!.isEmpty) {
      text = placeholder;
    }

    const fontSize = 16.0;
    const defaultHeight = 44.0;
    final textScaler = MediaQuery.of(context).textScaler;
    final textScale = textScaler.scale(greyTextStyle?.fontSize ?? fontSize) / fontSize;
    final minHeight = sqrt(textScale) * defaultHeight;

    Widget child = Container(
      constraints: BoxConstraints(minHeight: minHeight),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ?leading,
          if (leading != null) const SizedBox(width: 5),
          Expanded(child: Text(text!, style: greyTextStyle)),
          if (onTap != null)
            const Icon(Icons.arrow_drop_down, color: Color(0xFFA3A3A3)),
        ],
      ),
    );
    if (onTap != null) {
      child = Card(
        elevation: 0,
        color: containerColor,
        child: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: onTap,
          child: child,
        ),
      );
    }

    child = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 25),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title!, style: textStyle),
                if (subtitle != null)
                  Flexible(child: subtitle!),
              ],
            ),
          ),
        ?titleWidget,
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
  final BillAsset? asset;
  const BillListView({super.key, this.asset});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = billPaginationProvider(asset?.symbol);
    final asyncPagination = ref.watch(provider);
    return PaginationView<Bill, DailyBills>(
      asyncPagination: asyncPagination,
      modelsToItems: makeDailyBillsList,
      itemBuilder: (context, item) => DailyBillsTile(item),
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      onRefresh: () => ref.refresh(provider.future),
      onLoadMore: () => ref.read(provider.notifier).loadMore(),
      onReload: () => ref.invalidate(provider, asReload: true),
    );
  }
}

class PaginationView<Model, Item> extends StatelessWidget {
  final AsyncValue<Pagination<Model>> asyncPagination;
  final List<Item> Function(List<Model>) modelsToItems;
  final Widget Function(BuildContext, Item) itemBuilder;
  final Widget Function(BuildContext, int) separatorBuilder;
  final Future<void> Function() onRefresh;
  final Future<void> Function() onLoadMore;
  final void Function() onReload;
  const PaginationView({
    super.key,
    required this.asyncPagination,
    required this.modelsToItems,
    required this.itemBuilder,
    required this.separatorBuilder,
    required this.onRefresh,
    required this.onLoadMore,
    required this.onReload,
  });

  @override
  Widget build(BuildContext context) => switch (asyncPagination) {
    AsyncLoading() => const LoadingView(),
    AsyncData(value: final pagination) =>
      pagination.items.isEmpty
          ? RefreshIndicator(
              color: AppColors.primary,
              onRefresh: onRefresh,
              child: Stack(children: [ListView(), const BlankView()]),
            )
          : _listView(pagination),
    AsyncError(:final error) => ErrorView(
      error: error.errorMessage ?? t.error.common.network,
      onPressed: onReload,
    ),
  };

  Widget _listView(Pagination<Model> pagination) {
    final items = modelsToItems(pagination.items);
    return LoadMoreListView.separated(
      itemBuilder: (context, index) => itemBuilder(context, items[index]),
      separatorBuilder: separatorBuilder,
      itemCount: items.length,
      hasMoreItem: pagination.hasMoreItems,
      loadMoreWidget: const LoadMoreTile(),
      onLoadMore: onLoadMore,
      onRefresh: onRefresh,
      refreshBackgroundColor: AppColors.primary,
    );
  }
}

class WebView extends StatefulWidget {
  final WebInfo webInfo;

  const WebView(this.webInfo, {super.key});

  @override
  State<WebView> createState() => _WebViewState();
}

class _WebViewState extends State<WebView> {
  // var _contentHeight = 200.0;

  @override
  Widget build(BuildContext context) {
    final url = widget.webInfo.url;
    final html = widget.webInfo.html;
    return InAppWebView(
      gestureRecognizers: {
        Factory<OneSequenceGestureRecognizer>(
          () => EagerGestureRecognizer(),
        ),
      }.toSet(),
      initialSettings: InAppWebViewSettings(
        javaScriptEnabled: true,
        transparentBackground: true,
      ),
      initialUrlRequest: url != null ? URLRequest(url: WebUri(url)) : null,
      initialData: html != null ? InAppWebViewInitialData(data: html) : null,
    );
  }
}
