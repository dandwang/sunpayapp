import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../common/text_input_formatters.dart';
import '../common/widgets/custom_safe_area.dart' show CustomSafeArea;
import '../extensions/date_time2.dart';
import '../extensions/generics.dart';
import '../extensions/object.dart';
import '../i18n/strings.g.dart';
import '../providers/apis.dart';
import '../providers/date_range.dart';
import '../providers/me.dart';
import '../utils/colors.dart';
import '../utils/overlays.dart';
import '../utils/routes.dart';
import '../utils/validators.dart';
import '../widgets/alert.dart';
import '../widgets/buttons.dart';
import '../widgets/filters.dart';
import '../widgets/order_status_card.dart';
import '/widgets/scaffolds.dart';

class ExportBillsPage extends ConsumerStatefulWidget {
  const ExportBillsPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ExportBillsPageState();
}

class _ExportBillsPageState extends ConsumerState<ExportBillsPage> {
  final formKey = GlobalKey<FormState>();
  late final dateProvider = dateRangeProvider(DateRangeClan.exportBills);

  String? currency; // 币种编码
  String? email; // 邮箱
  String exportType = 'PDF'; // PDF | EXCEL

  @override
  Widget build(BuildContext context) {
    final dateRange = ref.watch(dateProvider);
    final me = ref.watch(meProvider).value;
    final labelTextStyle = const TextStyle(
      color: AppColors.grey21,
      fontSize: 15,
      fontWeight: .w500,
    );
    final valueTextStyle = labelTextStyle.copyWith(
      color: AppColors.text,
    );
    final placeholderTextStyle = labelTextStyle.copyWith(
      color: AppColors.grey21.withValues(alpha: .4),
    );
    final buttonStyle = TextButton.styleFrom(
      shape: RoundedRectangleBorder(
        borderRadius: .circular(6),
      ),
      padding: const .symmetric(horizontal: 17, vertical: 4),
      minimumSize: .zero,
      tapTargetSize: .shrinkWrap,
      backgroundColor: exportType == 'PDF' ? AppColors.primary : AppColors.buttonBackground,
    );
    final divider = const Padding(
      padding: .symmetric(vertical: 10),
      child: Divider(color: AppColors.greyEE, height: .5),
    );

    return GestureDetector(
      onTap: FocusManager.instance.primaryFocus?.unfocus,
      child: AppScaffold(
        extendBody: true,
        resizeToAvoidBottomInset: false,
        // padding: const .only(left: 15, right: 15, bottom: 24),
        appBar: ScaffoldAppBar(
          title: Text(t.exportBills.export),
          // automaticallyImplyLeading: false,
          // decoratedForLeading: false,
          actions: [
            IconButton(
              onPressed: () => context.pushNamed(AppRoute.exportBillsHistory.name),
              // icon: const Icon(Icons.assignment_outlined),
              icon: Image.asset('assets/order_list.png', width: 18),
            ),
          ]
        ),
        bottomNavigationBar: CustomSafeArea(
          top: false,
          child: FractionallySizedBox(
            widthFactor: 1,
            child: ActionButton(
              useSafeArea: false,
              onPressed: dateRange.hasValue && email != null ? () async {
                if (!formKey.currentState.letBoolean((it) => it.validate())) return;
            
                final isOk = await Alert.confirm(
                  context,
                  title: t.exportBills.alert.email,
                  content: Column(
                    spacing: 5,
                    mainAxisSize: .min,
                    // crossAxisAlignment: .start,
                    children: [
                      Text('${t.exportBills.alert.title}:', style: const .new(fontSize: 16, color: AppColors.grey21)),
                      Text(t.exportBills.alert.subtitle(email: email ?? '--'), style: const .new(fontSize: 16, color: AppColors.grey21)),
                    ],
                  ),
                  cancel: TextButton(
                    style: TextButton.styleFrom(
                      side: const BorderSide(color: AppColors.greyEE, width: 1),
                      shape: RoundedRectangleBorder(borderRadius: .circular(12)),
                      backgroundColor: Colors.white,
                    ),
                    onPressed: () => Navigator.of(context).pop(false), 
                    child: Text(t.exportBills.alert.cancel, style: const .new(color: AppColors.text, fontSize: 16)),
                  ),
                );
            
                if (!isOk) return;
            
                try {
                  showLoading();
            
                  await ref.read(apiAddExportBillsRecordProvider(
                    currency: currency,
                    email: email!,
                    exportType: exportType,
                  ).future);
            
                  if (!context.mounted) return;
      
                  Navigator.of(context).push(
                    MaterialPageRoute<dynamic>(
                      builder: (BuildContext context) => OrderStatusCard.succeed(
                        useSafeArea: true,
                        hasBack: true,
                        title: t.exportBills.success.title,
                        subtitle: t.exportBills.success.subtitle,
                        items: [
                          .new(label: t.exportBills.success.email, value: email),
                          .new(label: t.exportBills.createDate, value: DateTime.now().yyyyMMddHHmmss),
                        ],
                      ),
                    )
                  );
                } catch(error) {
                  if (!context.mounted) return;
            
                  Navigator.of(context).push(
                    MaterialPageRoute<dynamic>(
                      builder: (BuildContext context) => OrderStatusCard.failed(
                        useSafeArea: true,
                        hasBack: true,
                        title: t.exportBills.fail.title,
                        subtitle: error.errorMessage,
                      ),
                    )
                  );
                } finally {
                  hideLoading();
                }
              } : null,
              text: t.exportBills.confirm,
            ),
          ),
        ),
        body: Column(
          spacing: 10,
          children: [
            Flexible(
              child: SingleChildScrollView(child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: .min,
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    Flexible(
                      child: Container(
                        margin: const .symmetric(horizontal: 15),
                        padding: const .symmetric(vertical: 15, horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: .circular(12),
                        ),
                        child: Column(
                          mainAxisSize: .min,
                          children: [
                            Row(
                              spacing: 10,
                              mainAxisAlignment: .spaceBetween,
                              children: [
                                Text(t.costOfLiving.telNo, style: labelTextStyle),
                                Expanded(child: Text(me?.countryPhoneNumber ?? '--', textAlign: .right, style: valueTextStyle)),
                              ],
                            ),
                            divider,
                            Row(
                              spacing: 10,
                              mainAxisAlignment: .spaceBetween,
                              children: [
                                Text(t.user.account, style: labelTextStyle),
                                Expanded(child: Text(me?.xoneId ?? '', textAlign: .right, style: valueTextStyle)),
                              ],
                            ),
                            divider,
                            Row(
                              spacing: 10,
                              mainAxisAlignment: .spaceBetween,
                              children: [
                                Text(t.exportBills.coin, style: labelTextStyle),
                                Flexible(
                                  child: SingleFilter<String>.placeholder(
                                    title: t.coin.filter,
                                    placeholderBuilder: (context, {item}) => Container(
                                      padding: const .symmetric(horizontal: 7, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: AppColors.buttonBackground,
                                        borderRadius: .circular(6),
                                      ),
                                      child: Row(
                                        spacing: 5,
                                        mainAxisSize: .min,
                                        children: [
                                          Text(item?.label ?? t.coin.all, style: valueTextStyle),
                                          const Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.grey99),
                                        ],
                                      ),
                                    ),
                                    value: currency,
                                    options: ref.watch(apiGetCoinListProvider).value.or([]).where((e) => e.valid && e.showStatus).map((coin) => .new(
                                      icon: coin.icon,
                                      label: coin.symbol,
                                      value: coin.symbol,
                                    )),
                                    onChange: (value) => setState(() {
                                      currency = value;
                                    }),
                                  ),
                                ),
                              ],
                            ),
                            divider,
                            Row(
                              spacing: 10,
                              mainAxisAlignment: .spaceBetween,
                              children: [
                                Text(t.exportBills.rangeDate, style: labelTextStyle),
                                Flexible(
                                  child: FormField(
                                    initialValue: dateRange,
                                    validator: nonNullValidator,
                                    autovalidateMode: .onUnfocus,
                                    errorBuilder: (context, errorText) => Align(alignment: .centerRight, child: Text(errorText, textAlign: .right)),
                                    builder: (field) => Consumer(
                                      builder: (context, ref, _) {
                                        ref.listen(dateProvider, (_, value) {
                                          field.didChange(value);
                                        });
                        
                                        return DateRangeFilter.placeholder(
                                          primaryColor: AppColors.primary,
                                          DateRangeClan.exportBills,
                                          duration: const Duration(days: 365),
                                          maximumDate: .now().endOfDay,
                                          // mode: .monthYear,
                                          placeholderBuilder: (context, {required date}) => date.isNull ? Text(t.exportBills.form.dateTime, style: placeholderTextStyle) : Container(
                                            padding: const .symmetric(horizontal: 7, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: AppColors.buttonBackground,
                                              borderRadius: .circular(6),
                                            ),
                                            child: Row(
                                              spacing: 5,
                                              mainAxisSize: .min,
                                              children: [
                                                Flexible(child: Text('${date.start?.yyyyMMdd2}-${date.end?.yyyyMMdd2}', style: valueTextStyle)),
                                                const Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.grey99),
                                              ],
                                            ),
                                          ),
                                        );
                                      }
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            divider,
                            Row(
                              spacing: 10,
                              mainAxisAlignment: .spaceBetween,
                              children: [
                                Text(t.exportBills.receiveEmail, style: labelTextStyle),
                                Expanded(
                                  child: TextFormField(
                                    textAlign: .end,
                                    style: valueTextStyle,
                                    autovalidateMode: .onUnfocus,
                                    inputFormatters: [
                                      trimmedTextInputFormatter,
                                    ],
                                    errorBuilder: (context, errorText) => Align(alignment: .centerRight, child: Text(errorText, textAlign: .right)),
                                    decoration: .new(
                                      // label: Text(t.exportBills.form.email, textAlign: .right, style: placeholderTextStyle),
                                      hintText: t.exportBills.form.email,
                                      hintStyle: placeholderTextStyle,
                                      border: .none,
                                      floatingLabelBehavior: .never,
                                      alignLabelWithHint: true,
                                    ),
                                    onChanged: (value) => setState(() {
                                      email = value;
                                    }),
                                    validator: emailValidator,
                                  ),
                                ),
                              ],
                            ),
                            divider,
                            Row(
                              spacing: 10,
                              mainAxisAlignment: .spaceBetween,
                              children: [
                                Text(t.exportBills.fileType, style: labelTextStyle),
                                Expanded(
                                  child: FormField<String>(
                                    initialValue: exportType,
                                    validator: nonNullValidator,
                                    autovalidateMode: .onUserInteraction,
                                    errorBuilder: (context, errorText) => Align(alignment: .centerRight, child: Text(errorText, textAlign: .right)),
                                    onSaved: (value) => value.let((it) => setState(() {
                                      exportType = it;
                                    })),
                                    builder: (field) {
                                      return Wrap(
                                        spacing: 20,
                                        runSpacing: 10,
                                        alignment: WrapAlignment.end,
                                        // mainAxisSize: .min,
                                        // mainAxisAlignment: .end,
                                        children: [
                                          TextButton(
                                            style: buttonStyle.copyWith(
                                              backgroundColor: .all(exportType == 'PDF' ? AppColors.primary : AppColors.buttonBackground),
                                            ),
                                            onPressed: () => field..didChange('PDF')..save(),
                                            child: Text('PDF', style: valueTextStyle.copyWith(color: exportType == 'PDF' ? Colors.white : AppColors.grey21)),
                                          ),
                                          TextButton(
                                            style: buttonStyle.copyWith(
                                              backgroundColor: .all(exportType == 'EXCEL' ? AppColors.primary : AppColors.buttonBackground),
                                            ),
                                            onPressed: () => field..didChange('EXCEL')..save(),
                                            child: Text('EXCEL', style: valueTextStyle.copyWith(color: exportType == 'EXCEL' ? Colors.white : AppColors.grey21)),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),),
            ),
            Container(
              padding: const .all(12),
              margin: const .symmetric(horizontal: 15),
              decoration: BoxDecoration(
                color: AppColors.orangeF6,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(t.exportBills.timeTips, style: const .new(color: AppColors.orange60)),
            ),
          ],
        ),
      ),
    );
  }
}
