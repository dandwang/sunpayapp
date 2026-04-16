import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../common/widgets/custom_safe_area.dart';
import '../extensions/date_time2.dart';
import '../extensions/object.dart';
import '../i18n/strings.g.dart';
import '../models/export_bills.dart';
import '../models/paginations.dart';
import '../providers/apis.dart';
import '../utils/colors.dart';
import '../widgets/views.dart';
import '/widgets/scaffolds.dart';

class ExportBillsHistoryPage extends ConsumerStatefulWidget {
  const ExportBillsHistoryPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ExportBillsHistoryState();
}

class _ExportBillsHistoryState extends ConsumerState<ExportBillsHistoryPage> {
  late final scrollController = ScrollController();
  ApiExportBillsListProvider get provider => apiExportBillsListProvider();

  void onListener() {
    if (scrollController.position.pixels >= scrollController.position.maxScrollExtent - 10) { // 上拉加载更多
      ref.read(provider.notifier).loadMore();
    }
  }

  @override
  void initState() {
    super.initState();
    scrollController.addListener(onListener);
  }

  @override
  void dispose() {
    scrollController.removeListener(onListener);
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final exportBillsProvider = ref.watch(provider);
    final labelStyle = const TextStyle(color: AppColors.grey21, fontWeight: .w400, fontSize: 15);
    final valueStyle = const TextStyle(color: AppColors.text, fontWeight: .w500, fontSize: 15);
    final divider = const Padding(
      padding: .symmetric(vertical: 15),
      child: Divider(color: AppColors.greyEE, height: .5),
    );

    return AppScaffold(
      appBar: ScaffoldAppBar(
        title: Text(t.exportBills.exportRecord),
        actions: [],
      ),
      body: CustomSafeArea(
        top: false,
        child: Column(
          children: [
            // SingleChildScrollView(
            //   scrollDirection: Axis.horizontal,
            //   child: ConstrainedBox(
            //     constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width - 32),
            //     child: Row(
            //       spacing: 5,
            //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
            //       children: [
            //         DateRangeFilter.simple(DateRangeClan.productOrderHistory, maximumDate: .now().endOfDay),
            //         ProductFilter(),
            //       ],
            //     ),
            //   ),
            // ),
            Expanded(
              child: switch(exportBillsProvider) {
                AsyncLoading() => const LoadingView(),
                AsyncError(:final error) => ErrorView(
                  error: error.errorMessage ?? t.error.common.network,
                  onPressed: () {
                    ref.invalidate(provider);
                  },
                ),
                AsyncData<Pagination<ExportBillsInfo>>(:final value) => value.items.isEmpty ? const BlankView() : ListView(
                  shrinkWrap: true,
                  controller: scrollController,
                  children: [
                    for (final (index, item) in value.items.indexed) Container(
                      padding: const .symmetric(horizontal: 16, vertical: 18),
                      margin: .only(top: index == 0 ? 0 : 18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: .circular(12),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: .spaceBetween,
                            children: [
                              Flexible(child: Text(item.email ?? '--', style: labelStyle)),
                              Text(item.statusText, style: valueStyle.copyWith(color: item.statusColor)),
                            ],
                          ),
                          divider,
                          Row(
                            mainAxisAlignment: .spaceBetween,
                            children: [
                              Text(t.exportBills.phone, style: labelStyle),
                              Flexible(child: Text(item.phone ?? '--', style: valueStyle)),
                            ],
                          ),
                          divider,
                          Row(
                            mainAxisAlignment: .spaceBetween,
                            children: [
                              Text(t.exportBills.userId, style: labelStyle),
                              Flexible(child: Text(item.userCode ?? '--', style: valueStyle)),
                            ],
                          ),
                          divider,
                          Row(
                            mainAxisAlignment: .spaceBetween,
                            children: [
                              Text(t.exportBills.coin, style: labelStyle),
                              Flexible(child: Text(item.currencyCode ?? t.widgets.all, style: valueStyle)),
                            ],
                          ),
                          divider,
                          Row(
                            mainAxisAlignment: .spaceBetween,
                            children: [
                              Text(t.exportBills.rangeDate, style: labelStyle),
                              Flexible(child: Text('${item.startTime.yyyyMMdd2} - ${item.endTime.yyyyMMdd2}', style: valueStyle)),
                            ],
                          ),
                          divider,
                          Row(
                            mainAxisAlignment: .spaceBetween,
                            children: [
                              Text(t.exportBills.createDate, style: labelStyle),
                              Flexible(child: Text(item.createTime.yyyyMMddHHmmss2, style: valueStyle)),
                            ],
                          ),
                          divider,
                          Row(
                            mainAxisAlignment: .spaceBetween,
                            children: [
                              Text(t.exportBills.exportCode, style: labelStyle),
                              Flexible(child: Text(item.exportCode ?? '--', style: valueStyle)),
                            ],
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              }
            )
          ],
        ),
      ),
    );
  }
}
