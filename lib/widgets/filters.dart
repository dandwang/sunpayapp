import 'package:collection/collection.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jiffy/jiffy.dart';

import '../extensions/date_time2.dart';
import '../extensions/generics.dart';
// import '../providers/values.dart';
import '../utils/colors.dart';
import '../common/widgets/custom_tab_controller.dart';
import '../i18n/strings.g.dart';
import '../models/date_range.dart';
// import '../models/user.dart';
import '../providers/date_range.dart' hide DateRange;
import '../utils/sheets.dart';
import '../widgets/sheets.dart';
import 'images.dart';

class FilterOptionItem<T> {
  final String? icon;
  final String label;
  final T value;

  const FilterOptionItem({
    this.icon,
    required this.label,
    required this.value,
  });
}

/// 通用筛选（单选）
class SingleFilter<T> extends StatefulWidget {
  final Widget title;
  final Widget? subtitle;
  final Widget Function(BuildContext context, {FilterOptionItem<T>? item}) placeholderBuilder;
  final T? value;
  final Iterable<FilterOptionItem<T>> options;
  final Widget Function (BuildContext context, FilterOptionItem<T>? item)? optionBuilder;
  final void Function (T? value)? onChange;

  const SingleFilter({
    super.key,
    required this.title,
    this.subtitle,
    required this.placeholderBuilder,
    this.value,
    this.options = const [],
    this.optionBuilder,
    this.onChange,
  });

  factory SingleFilter.simple({
    required String title,
    String? subtitle,
    String? placeholder,
    T? value,
    Iterable<FilterOptionItem<T>> options = const [],
    void Function (T? value)? onChange,
  }) => .new(
    title: SheetTitle(title: Text(title, textAlign: .center, style: const .new(color: AppColors.text, fontSize: 18, fontWeight: .w500))),
    subtitle: subtitle.let((it) => Text(it, style: const .new(fontSize: 14, color: AppColors.grey99))),
    placeholderBuilder: (_, { item }) => Row(
      spacing: 3,
      mainAxisSize: .min,
      children: [
        Flexible(child: Text(item?.label ?? placeholder ?? t.thunes.hint.select)),
        const Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.grey99),
      ],
    ),
    value: value,
    options: options,
    onChange: onChange,
  );

  SingleFilter.placeholder({
    super.key, 
    required String title,
    String? subtitle,
    required this.placeholderBuilder,
    this.value,
    this.options = const [],
    this.onChange,
  }):
  title = SheetTitle(title: Text(title, textAlign: .center, style: const .new(color: AppColors.text, fontSize: 18, fontWeight: .w500))),
  subtitle = subtitle.let((it) => Text(it, style: const .new(fontSize: 14, color: AppColors.grey99))),
  optionBuilder = null;

  @override
  State<SingleFilter<T>> createState() => _SingleFilter<T>();
}

class _SingleFilter<T> extends State<SingleFilter<T>> {
  T? value;

  bool get hasIcon => widget.options.any((option) => option.icon != null);
  FilterOptionItem<T>? get option => widget.options.firstWhereOrNull((option) => option.value == value);

  Widget getOption (void Function(void Function()) setState, { FilterOptionItem<T>? item }) => GestureDetector(
    onTap: () {
      setState(() {
        value = item?.value;
      });
    },
    child: Container(
      padding: const .symmetric(vertical: 15, horizontal: 18),
      decoration: BoxDecoration(
        borderRadius: .circular(12),
        color: Colors.white,
        border: .all(color: value == item?.value ? AppColors.primary : Colors.transparent, width: 1),
      ),
      child: Row(
        spacing: 5,
        children: [
          hasIcon && item?.icon == null ? const Icon(
            Icons.layers,
            size: 24,
            color: AppColors.grey99
          ) : UriImage(
            item?.icon,
            size: 24,
            fit: .cover,
          ),
          Expanded(child: Text(item?.label ?? t.widgets.all, style: .new(fontSize: 16, color: value == item?.value ? AppColors.primary : Colors.black, fontWeight: .w500))),
          value == item?.value ? const Icon(Icons.check_circle, color: AppColors.primary, size: 18) : const SizedBox.shrink(),
        ],
      ),
    ),
  );

  @override
  void initState() {
    super.initState();
    value = widget.value;
  }

  @override
  void didUpdateWidget(oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.value != oldWidget.value) {
      value = widget.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextButton(
      style: TextButton.styleFrom(
        padding: .zero,
      ),
      onPressed: () => showAppSheet(
        context,
        hasPadding: true,
        useSafeArea: true,
        isScrollControlled: false,
        maxHeightRatio: 9 / 16,
        builder: (context) {
          return StatefulBuilder(
            builder: (context, setState) {
              return Column(
                spacing: 16,
                mainAxisSize: .min,
                children: [
                  widget.title,
                  if (widget.subtitle != null) widget.subtitle!,
                  Expanded(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        getOption(setState),
                        for (final item in widget.options) Padding(
                          padding: const .only(top: 10),
                          child: getOption(setState, item: item),
                        ),
                      ],
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: 1,
                    child: TextButton(
                      onPressed: value == widget.value ? null : () {
                        widget.onChange?.call(value);
                        Navigator.of(context).pop();
                      },
                      style: TextButton.styleFrom(
                        padding: const .symmetric(vertical: 13),
                        backgroundColor: AppColors.primary,
                        disabledBackgroundColor: AppColors.grey77,
                        shape: RoundedRectangleBorder(
                          borderRadius: .circular(12),
                        ),
                      ),
                      child: Text(t.common.ok, style: const .new(color: Colors.white, fontSize: 16))
                    ),
                  ),
                  const SheetBottom(),
                ],
              );
            },
          );
        },
      ).then((_) => value = widget.value),
      child: widget.placeholderBuilder(context, item: option),
    );
  }
}

/// 通用筛选（多选）
class MultipleFilter<T> extends StatefulWidget {
  final Widget title;
  final Widget? subtitle;
  final Widget Function(BuildContext context, {Iterable<FilterOptionItem<T>>? items}) placeholderBuilder;
  final Iterable<FilterOptionItem<T>> options;
  final Widget Function (BuildContext context, FilterOptionItem<T>? item)? optionBuilder;
  final Iterable<T>? value;
  final void Function (Iterable<T>? value)? onChange;

  const MultipleFilter({
    super.key,
    required this.title,
    this.subtitle,
    required this.placeholderBuilder,
    this.options = const [],
    this.optionBuilder,
    this.value,
    this.onChange,
  });

  factory MultipleFilter.simple({
    required String title,
    String? subtitle,
    String? placeholder,
    Iterable<T>? value,
    Iterable<FilterOptionItem<T>> options = const [],
    void Function (Iterable<T>? value)? onChange,
  }) => .new(
    title: SheetTitle(title: Text(title, textAlign: .center, style: const .new(color: AppColors.text, fontSize: 18, fontWeight: .w500))),
    subtitle: subtitle.let((it) => Text(it, style: const .new(fontSize: 14, color: AppColors.grey99))),
    placeholderBuilder: (_, { items }) => Row(
      spacing: 3,
      children: [
        Text(items?.map((item) => item.label).join(', ') ?? placeholder ?? t.thunes.hint.select),
        const Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.grey99),
      ],
    ),
    value: value,
    options: options,
    onChange: onChange,
  );

  MultipleFilter.placeholder({
    super.key, 
    required String title,
    String? subtitle,
    required this.placeholderBuilder,
    this.value,
    this.options = const [],
    this.onChange,
  }):
  title = SheetTitle(title: Text(title, textAlign: .center, style: const .new(color: AppColors.text, fontSize: 18, fontWeight: .w500))),
  subtitle = subtitle.let((it) => Text(it, style: const .new(fontSize: 14, color: AppColors.grey99))),
  optionBuilder = null;

  @override
  State<MultipleFilter<T>> createState() => _MultipleFilter<T>();
}

class _MultipleFilter<T> extends State<MultipleFilter<T>> {
  Iterable<T>? value;

  bool get hasIcon => widget.options.any((option) => option.icon != null);
  Iterable<FilterOptionItem<T>>? get options => widget.options.where((option) => value?.contains(option.value) == true);

  Widget getOption (void Function(void Function()) setState, { FilterOptionItem<T>? item }) => GestureDetector(
    onTap: () {
      if (item?.value == null) {
        setState(() {
          value = null;
        });
        return;
      }

      final newValue = value?.contains(item?.value) == true ? value?.where((v) => v != item?.value) : [...?value, item!.value];
      setState(() {
        value = newValue?.isNotEmpty == true ? newValue : null;
      });
    },
    child: widget.optionBuilder?.call(context, item) ?? Container(
      padding: const .symmetric(vertical: 15, horizontal: 18),
      decoration: BoxDecoration(
        borderRadius: .circular(12),
        color: Colors.white,
        border: .all(color: value == item?.value ? AppColors.primary : Colors.transparent, width: 1),
      ),
      child: Row(
        spacing: 5,
        children: [
          hasIcon && item?.icon == null ? const Icon(
            Icons.layers,
            size: 18,
            color: AppColors.grey99
          ) : UriImage(
            item?.icon,
            size: 24,
            fit: .cover,
          ),
          Expanded(child: Text(item?.label ?? t.widgets.all, style: .new(fontSize: 16, color: value == item?.value ? AppColors.primary : Colors.black, fontWeight: .w500))),
          value == item?.value ? const Icon(Icons.check_circle, color: AppColors.green, size: 18) : const SizedBox.shrink(),
        ],
      ),
    ),
  );

  @override
  void initState() {
    super.initState();
    value = widget.value;
  }

  @override
  void didUpdateWidget(oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.value != oldWidget.value) {
      value = widget.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextButton(
      style: TextButton.styleFrom(
        padding: .zero,
      ),
      onPressed: () => showAppSheet(
        context,
        hasPadding: true,
        useSafeArea: true,
        isScrollControlled: false,
        maxHeightRatio: 9 / 16,
        builder: (context) {
          return StatefulBuilder(
            builder: (context, setState) {
              return Column(
                spacing: 16,
                mainAxisSize: .min,
                children: [
                  widget.title,
                  if (widget.subtitle != null) widget.subtitle!,
                  Expanded(
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        getOption(setState),
                        for (final item in widget.options) Padding(
                          padding: const .only(top: 10),
                          child: getOption(setState, item: item),
                        ),
                      ],
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: 1,
                    child: TextButton(
                      onPressed: value == widget.value ? null : () {
                        widget.onChange?.call(value);
                        Navigator.of(context).pop();
                      },
                      style: TextButton.styleFrom(
                        padding: const .symmetric(vertical: 13),
                        backgroundColor: AppColors.primary,
                        disabledBackgroundColor: AppColors.grey77,
                        shape: RoundedRectangleBorder(
                          borderRadius: .circular(12),
                        ),
                      ),
                      child: Text(t.common.ok, style: const .new(color: Colors.white, fontSize: 16))
                    ),
                  ),
                  const SheetBottom(),
                ],
              );
            },
          );
        },
      ).then((_) => value = widget.value),
      child: widget.placeholderBuilder(context, items: options),
    );
  }
}

/// 时间选择器
class DateRangeFilter extends ConsumerStatefulWidget {
  final DateRangeClan dateRangeClan;
  final CupertinoDatePickerMode mode;
  final Color primaryColor;
  final int tabLength;
  final Widget Function(BuildContext context, {
    required DateRange date
  }) placeholderBuilder;
  final Widget Function(BuildContext context, {
    required TabController controller,
    required int index
  }) tabBuilder;
  final Widget Function(BuildContext context, {
    required TabController controller,
    required int index,
    required int step,
    required DateRangeCustom value,
    void Function(DateRangeCustom value, {int? newStep})? onChange,
  }) viewBuilder;

  const DateRangeFilter(this.dateRangeClan, {
    super.key,
    this.mode = .date,
    this.primaryColor = AppColors.primary,
    this.tabLength = 2,
    required this.placeholderBuilder,
    required this.tabBuilder,
    required this.viewBuilder,
  });

  factory DateRangeFilter.simple(DateRangeClan dateRangeClan, {
    Duration? duration,
    DateTime? minimumDate,
    DateTime? maximumDate,
    CupertinoDatePickerMode mode = .date,
    Color primaryColor = AppColors.primary,
    int tabLength = 2,
    Widget Function(BuildContext context, { required DateRange date })? placeholderBuilder,
  }) {
    final previousMonth = Jiffy.now().subtract(months: 1).dateTime; // 上月
    final previousThreeMonth = Jiffy.now().subtract(months: 3).dateTime; // 上三个月
    final previousYear = Jiffy.now().subtract(years: 1).dateTime; // 上一年

    final currentDay = DateRangeCustom(startDate: .now().startOfDay, endDate: .now()); // 今日
    final currentWeek = DateRangeCustom(startDate: .now().startOfWeek, endDate: .now()); // 本周
    final currentMonth = DateRangeCustom(startDate: .now().startOfMonth, endDate: .now()); // 本月
    late final lastMonth = DateRangeCustom(startDate: previousMonth.startOfMonth, endDate: previousMonth.endOfMonth); // 上月
    late final lastThreeMonth = DateRangeCustom(startDate: previousThreeMonth.startOfDay, endDate: .now()); // 近三个月
    late final lastYear = DateRangeCustom(startDate: previousYear.startOfDay, endDate: .now()); // 近一年
    final currentYear = DateRangeCustom(startDate: .now().startOfYear, endDate: .now()); // 今年

    return .new(
      dateRangeClan,
      mode: mode,
      primaryColor: primaryColor,
      tabLength: tabLength,
      placeholderBuilder: placeholderBuilder ?? (_, { required date }) => Row(
        spacing: 3,
        mainAxisSize: .min,
        children: [
          Flexible(child: Text(date.isNull ? t.dateTime.noFilter : '${date.start?.yyyyMMdd} - ${date.end?.yyyyMMdd}')),
          const Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.grey99),
        ],
      ),
      tabBuilder: (context, { required controller, required index }) => Tab(
        child: Container(
          alignment: .center,
          decoration: BoxDecoration(
            borderRadius: .circular(12),
            color: controller.index == index ? primaryColor : Colors.transparent,
            // color: .lerp(Colors.white, AppColors.primary, (1 - (controller.animation!.value - 0).abs()).clamp(0.0, 1.0)),
          ),
          child: Text(switch(index) {
            0 => t.common.quickSelect,
            1 => t.dateTime.custom,
            _ => '',
          }, style: .new(color: controller.index == index ? Colors.white : const Color(0xFFBBBBBB)))
        )
      ),
      viewBuilder: (context, { required controller, required index, required step, required value, onChange }) => switch(index) {
        0 => Padding(
          padding: const .only(top: 20),
          child: SingleChildScrollView(
            child: Wrap(
              alignment: .spaceBetween,
              runSpacing: 10,
              children: [
                if (mode != .monthYear) FractionallySizedBox(
                  widthFactor: .45,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: .circular(12),
                        side: .new(color: value.isSame(currentDay) ? primaryColor : Colors.transparent)
                      ),
                    ),
                    child: Text(t.dateTime.currentDay, style: .new(fontSize: 14, color: value.isSame(currentDay)? primaryColor : Colors.black)),
                    onPressed: () => onChange?.call(currentDay),
                  ),
                ),
                if (mode != .monthYear) FractionallySizedBox(
                  widthFactor: .45,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: .circular(12),
                        side: .new(color: value.isSame(currentWeek) ? primaryColor : Colors.transparent)
                      ),
                    ),
                    child: Text(t.dateTime.currentWeek, style: .new(fontSize: 14, color: value.isSame(currentWeek) ? primaryColor : Colors.black)),
                    onPressed: () => onChange?.call(currentWeek),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: .45,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: .circular(12),
                        side: .new(color: value.isSame(currentMonth) ? primaryColor : Colors.transparent)
                      ),
                    ),
                    child: Text(t.dateTime.month, style: .new(fontSize: 14, color: value.isSame(currentMonth) ? primaryColor : Colors.black)),
                    onPressed: () => onChange?.call(currentMonth),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: .45,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: .circular(12),
                        side: .new(color: value.isSame(lastMonth) ? primaryColor : Colors.transparent)
                      ),
                    ),
                    onPressed: () => onChange?.call(lastMonth),
                    child: Text(t.dateTime.lastMonth, style: .new(fontSize: 14, color: value.isSame(lastMonth) ? primaryColor : Colors.black)),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: .45,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: .circular(12),
                        side: .new(color: value.isSame(lastThreeMonth) ? primaryColor : Colors.transparent)
                      ),
                    ),
                    onPressed: () => onChange?.call(lastThreeMonth),
                    child: Text(t.dateTime.threeMonth, style: .new(fontSize: 14, color: value.isSame(lastThreeMonth) ? primaryColor : Colors.black)),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: .45,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: .circular(12),
                        side: .new(color: value.isSame(lastYear) ? primaryColor : Colors.transparent)
                      ),
                    ),
                    onPressed: () => onChange?.call(lastYear),
                    child: Text(t.dateTime.year, style: .new(fontSize: 14, color: value.isSame(lastYear)? primaryColor : Colors.black)),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: .45,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: .circular(12),
                        side: .new(color: value.isSame(currentYear) ? primaryColor : Colors.transparent)
                      ),
                    ),
                    onPressed: () => onChange?.call(currentYear),
                    child: Text(t.dateTime.currentYear, style: .new(fontSize: 14, color: value.isSame(currentYear) ? primaryColor : Colors.black)),
                  ),
                )
              ],
            ),
          ),
        ),
        1 => Column(
          crossAxisAlignment: .center,
          children: [
            Row(
              spacing: 5,
              mainAxisAlignment: .center,
              children: [
                TextButton(
                  onPressed: () => onChange?.call(
                    .new(
                        startDate: value.startDate ?? .now().startOfDay,
                        endDate: value.endDate,
                      ),
                      newStep: 0
                    ),
                  style: TextButton.styleFrom(padding: .zero),
                  child: Text(t.dateTime.date.start, style: .new(fontSize: 14, color: step == 0 ? primaryColor : AppColors.greyBB)),
                ),
                TextButton(
                  onPressed: () => onChange?.call(
                    .new(
                        startDate: value.startDate,
                        endDate: value.endDate ?? value.startDate?.endOfDay,
                      ),
                      newStep: 1
                    ),
                  style: TextButton.styleFrom(padding: .zero),
                  child: Text(t.dateTime.date.end, style: .new(fontSize: 14, color: step == 1 ? primaryColor : AppColors.greyBB)),
                ),
              ],
            ),
            Expanded(
              child: CupertinoDatePicker(
                key: ValueKey(step),
                mode: mode,
                use24hFormat: true,
                minimumDate: step == 0 ? minimumDate : value.startDate,
                maximumDate: step == 0 || duration == null ? maximumDate : value.startDate?.endOfDay.add(duration).min(maximumDate),
                initialDateTime: step == 0 ? value.start : value.end,
                // dateOrder: .ymd,
                onDateTimeChanged: (time) {
                  final startDate = step == 0 ? time.startOfDay : value.startDate;
                  final endDate = step == 1 ? time.endOfDay : value.endDate?.min(value.startDate?.add(duration ?? .zero));

                  onChange?.call(.new(
                    startDate: startDate,
                    endDate: startDate == value.startDate ? endDate : null,
                  ));
                },
              )
            ),
            Row(
              spacing: 3,
              mainAxisAlignment: .center,
              children: [
                if (value.startDate != null) Text(value.startDate?.yyyyMMdd ?? '--', style: .new(fontSize: 12, color: primaryColor)),
                if (value.endDate != null) Text('~', style: .new(fontSize: 12, color: primaryColor)),
                if (value.endDate != null) Text(value.endDate?.yyyyMMdd ?? '--', style: .new(fontSize: 12, color: primaryColor)),
              ],
            ),
          ],
        ),
        _ => const SizedBox.shrink(),
      },
    );
  }

  factory DateRangeFilter.placeholder(DateRangeClan dateRangeClan, {
    Duration? duration,
    DateTime? minimumDate,
    DateTime? maximumDate,
    CupertinoDatePickerMode mode = .date,
    Color primaryColor = AppColors.primary,
    int tabLength = 2,
    required Widget Function(BuildContext context, { required DateRange date }) placeholderBuilder,
  }) => .simple(
    dateRangeClan,
    duration: duration,
    minimumDate: minimumDate,
    maximumDate: maximumDate,
    mode: mode,
    primaryColor: primaryColor,
    tabLength: tabLength,
    placeholderBuilder: placeholderBuilder
  );

  @override
  ConsumerState<DateRangeFilter> createState() => _DateRangeFilterState();
}

class _DateRangeFilterState extends ConsumerState<DateRangeFilter> {
  TabController? tabController;
  DateRangeCustom value = .new();
  int step = 0; // 0 - 开始时间，1 - 结束时间

  DateRangeProvider get provider => dateRangeProvider(widget.dateRangeClan);

  // @override
  // void initState() {
  //   super.initState();

  //   value = ref.read(provider).toDateRangeCustom();
  // }

  @override
  Widget build(BuildContext context) {
    final date = ref.watch(provider);
    value = date.toDateRangeCustom();

    return TextButton(
      style: TextButton.styleFrom(
        padding: .zero,
      ),
      onPressed: () => showAppSheet(
        context,
        hasPadding: true,
        useSafeArea: true,
        isScrollControlled: false,
        maxHeightRatio: 9 / 16,
        backgroundColor: AppColors.background3,
        builder: (context) {
          return StatefulBuilder(
            builder: (context, setState) {
              return Column(
                spacing: 16,
                mainAxisSize: .max,
                children: [
                  SheetTitle(title: Text(t.widgets.datePicker, textAlign: .center, style: const .new(color: AppColors.text, fontSize: 18, fontWeight: .w500))),
                  Expanded(
                    child: CustomTabController.expand(
                      length: widget.tabLength,
                      tabBarBuilder: (context, controller) {
                        tabController = controller;
                        if (step == 0 && controller.index == 1) {
                          value = .new(
                            startDate: value.startDate ?? .now(),
                            endDate: value.endDate,
                          );
                        }

                        return CustomTabController.tabBar(
                          labelColor: Colors.white,
                          borderRadius: .circular(12),
                          padding: const .all(5),
                          tabs: [
                            for (int index=0; index < widget.tabLength; index++) widget.tabBuilder(context, controller: controller, index: index),
                          ],
                        );
                      },
                      tabBarViewBuild: (context, controller) => TabBarView(
                        children: [
                          for (int index=0; index < widget.tabLength; index++) widget.viewBuilder(context, controller: controller, index: index, step: step, value: value, onChange: (newValue, { newStep }) {
                            setState(() {
                              value = newValue;
                              if (newStep != null) step = newStep;
                            });
                          }),
                        ],
                      ),
                    ),
                  ),
                  FractionallySizedBox(
                    widthFactor: 1,
                    child: TextButton(
                      onPressed: (value.isNull && !value.isSame(date)) || (value.hasValue && value.endDate?.isBefore(value.startDate!) == false) ? () {
                        ref.read(provider.notifier).set(value);
                        Navigator.of(context).pop();
                      } : null,
                      style: TextButton.styleFrom(
                        padding: const .symmetric(vertical: 13),
                        backgroundColor: AppColors.primary,
                        disabledBackgroundColor: AppColors.grey77,
                        shape: RoundedRectangleBorder(
                          borderRadius: .circular(12),
                        ),
                      ),
                      child: Text(t.common.ok, style: const .new(color: Colors.white, fontSize: 16))
                    ),
                  ),
                  const SheetBottom(),
                ],
              );
            }
          );
        },
      ).then((_) { // 重置
        value = date.toDateRangeCustom();
        step = 0;
      }),
      child: widget.placeholderBuilder(context, date: date),
    );
  }
}
