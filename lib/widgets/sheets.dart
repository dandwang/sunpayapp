import 'dart:io';
import 'dart:math';

import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lanton/models/cost_of_living.dart';
import 'package:lanton/models/payment.dart';
import 'package:lanton/providers/cost_of_living.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../common/extensions/iterable.dart';
import '../common/utils/file.dart';
import '../extensions/string.dart';
import '../extensions/text_style.dart';
import '../i18n/strings.g.dart';
import '../models/bill.dart';
import '../models/coin.dart';
import '../models/order.dart';
import '../models/user.dart';
import '../pages/customer_service.dart';
import '../pages/payment_process.dart';
import '../pages/pin_code_verify.dart';
import '../providers/apis.dart';
import '../providers/coin.dart';
import '../providers/locale.dart';
import '../providers/me.dart';
import '../providers/pin_code_auth_type.dart';
import '../utils/colors.dart';
import '../utils/overlays.dart';
import '../widgets/buttons.dart';
import '../widgets/tiles.dart';
import '../widgets/wrappers.dart';
import 'cupertino_keyboard.dart';
import 'images.dart';
import 'saved_to_album.dart';
import 'text.dart';
import 'user.dart';

class SheetTitle extends StatelessWidget {
  final Widget? title;
  final String? titleText;
  final bool showBar;
  const SheetTitle({
    super.key,
    this.title,
    this.titleText,
    this.showBar = true,
  });

  @override
  Widget build(BuildContext context) {
    const iconSize = 16.0;
    const barHeight = 4.0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          const IconButton(onPressed: null, icon: SizedBox(width: iconSize)),
          Column(
            children: [
              if (showBar)
                Container(
                  width: 48,
                  height: barHeight,
                  decoration: BoxDecoration(
                    color: AppColors.hintText,
                    borderRadius: BorderRadius.circular(barHeight / 2),
                  ),
                ),
              const SizedBox(height: 8),
              if (title != null)
                title!
              else if (titleText != null)
                AppText(
                  titleText!,
                  color: AppColors.text2,
                  size: AppFontSize.large,
                ),
            ],
          ),
          const IconButton(onPressed: null, icon: SizedBox(width: iconSize)),
          // IconButton(
          //   onPressed: () {
          //     Navigator.of(context).pop();
          //   },
          //   icon: const Icon(Icons.close, size: iconSize),
          // ),
        ],
      ),
    );
  }
}

class SheetBottom extends StatelessWidget {
  const SheetBottom({super.key});

  @override
  Widget build(BuildContext context) {
    /// 添加一个最小高度, 不然在Android上靠近屏幕最底部
    final minHeight = max(MediaQuery.of(context).viewPadding.bottom, 16.0);
    return SizedBox(height: minHeight);
  }
}

class EditAvatarSheet extends StatelessWidget {
  final WidgetRef ref;

  const EditAvatarSheet(this.ref, {super.key});

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(meProvider).valueOrNull;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _tile(
          title: t.system.takePhoto,
          onTap: () async {
            Navigator.of(context).pop();
            final image = await ImagePicker().pickImage(
              source: ImageSource.camera,
            );
            await _updateAvatar(image);
          },
        ),
        _divider(),
        _tile(
          title: t.system.selectFromAlbum,
          onTap: () async {
            Navigator.of(context).pop();
            final image = await ImagePicker().pickImage(
              source: ImageSource.gallery,
            );
            await _updateAvatar(image);
          },
        ),
        _divider(),
        _tile(
          title: t.common.save,
          onTap: () async {
            Navigator.of(context).pop();
            _saveAvatar(context, me);
          },
        ),
        _divider(),
        _tile(
          title: t.common.cancel,
          onTap: () {
            Navigator.of(context).pop();
          },
        ),
        const SheetBottom(),
      ],
    );
  }

  Future<void> _updateAvatar(XFile? image) async {
    if (image == null) return;
    try {
      showLoading(userInteraction: false);
      final avatarUrl = await ref.read(
        apiUploadFileProvider(file: File(image.path)).future,
      );
      await ref.read(apiUpdateMyAvatarProvider(avatarUrl: avatarUrl).future);
      ref.invalidate(meProvider);
    } catch (e) {
      showErrorToast(e);
    } finally {
      hideLoading();
    }
  }

  Future<void> _saveAvatar(BuildContext context, User? me) async {
    try {
      showLoading();
      await saveWidgeteToFile(
        context,
        Avatar(avatar: me?.avatar),
        'avatar',
        saveToAlbum: true,
      );
      showToast(t.system.savedToAlbum);
    } catch (e) {
      showErrorToast(e);
    } finally {
      hideLoading();
    }
  }

  Widget _tile({required String title, VoidCallback? onTap}) => AppListTile(
    title: Text(title, textAlign: TextAlign.center),
    onTap: onTap,
  );

  Widget _divider() => const AppDivider();
}

class SelectCoinSheet extends StatefulWidget {
  final List<Coin> coins;
  final Coin? initialSelectedCoin;

  const SelectCoinSheet({
    super.key,
    required this.coins,
    this.initialSelectedCoin,
  });

  @override
  State<SelectCoinSheet> createState() => _SelectCoinSheetState();
}

class _SelectCoinSheetState extends State<SelectCoinSheet> {
  late ValueNotifier<Coin?> _selectedCoinNotifier;

  @override
  void initState() {
    super.initState();
    _selectedCoinNotifier = ValueNotifier(widget.initialSelectedCoin);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SheetTitle(titleText: t.finance.selectCoin),
        _listView(widget.coins),
        const SheetBottom(),
      ],
    );
  }

  Widget _listView(List<Coin> coins) => ListView.separated(
    shrinkWrap: true,
    itemBuilder:
        (BuildContext context, int index) => ValueListenableBuilder(
          valueListenable: _selectedCoinNotifier,
          builder:
              (context, coin, _) => _tile(
                widget.coins[index],
                coin?.symbol == widget.coins[index].symbol,
              ),
        ),
    separatorBuilder:
        (BuildContext context, int index) => const SizedBox(height: 4),
    itemCount: widget.coins.length,
  );

  Widget _tile(Coin coin, bool isSelected) => BoxWrapper(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: ListTile(
      onTap: () {
        _selectedCoinNotifier.value = coin;
        Navigator.of(context).pop(coin);
      },
      leading: UriImage(coin.icon, size: 36),
      title: Text(coin.symbol),
      trailing: Image.asset(
        isSelected ? 'assets/checked.png' : 'assets/unchecked.png',
      ),
    ),
  );
}

class LanguageSheet extends ConsumerWidget {
  const LanguageSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final langCode = LocaleSettings.currentLocale.languageCode;
    Widget child = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 5),
        Container(
          width: 45,
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.greyEE,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 15),
        AppText(
          context.t.languageSettings.self,
          size: AppFontSize.large,
          weight: AppFontWeight.medium,
        ),
        const SizedBox(height: 15),
        const Divider(color: AppColors.greyEE, thickness: 0, height: 1),
        const SizedBox(height: 10),
        ListTile(
          leading: Image.asset('assets/lang_en.png'),
          title: Text(context.t.languageSettings.en),
          subtitle: const Text('English'),
          trailing:
              langCode == 'en'
                  ? Image.asset('assets/checked.png', color: AppColors.primary)
                  : null,
          onTap: () {
            ref.read(languageProvider.notifier).set('en');
            Navigator.of(context).pop();
          },
        ),
        ListTile(
          leading: Image.asset('assets/lang_km.png'),
          title: Text(context.t.languageSettings.km),
          subtitle: const Text('ខ្មែរ'),
          trailing:
              langCode == 'km'
                  ? Image.asset('assets/checked.png', color: AppColors.primary)
                  : null,
          onTap: () {
            ref.read(languageProvider.notifier).set('km');
            Navigator.of(context).pop();
          },
        ),
        ListTile(
          leading: Image.asset('assets/lang_zh.png'),
          title: Text(context.t.languageSettings.zh),
          subtitle: const Text('简体中文'),
          trailing:
              langCode == 'zh'
                  ? Image.asset('assets/checked.png', color: AppColors.primary)
                  : null,
          onTap: () {
            ref.read(languageProvider.notifier).set('zh');
            Navigator.of(context).pop();
          },
        ),
        const SheetBottom(),
      ],
    );
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: child,
    );
  }
}

class ContactUsSheet extends StatelessWidget {
  const ContactUsSheet({super.key});

  onCall(String telNo) async {
    final uri = Uri(scheme: 'tel', path: telNo);
    launchUrlString(uri.toString());
  }

  @override
  Widget build(BuildContext context) {
    Widget child = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 5),
        Container(
          width: 45,
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.greyEE,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 15),
        AppText(
          context.t.common.select,
          size: AppFontSize.large,
          weight: AppFontWeight.medium,
        ),
        const SizedBox(height: 15),
        const Divider(color: AppColors.greyEE, thickness: 0, height: 1),
        Consumer(
          builder: (_, ref, child) {
            final telNo = ref.watch(apiGetCustomerServiceTelNoProvider);
            final child = switch (telNo) {
              AsyncValue(isLoading: true) => const CupertinoActivityIndicator(
                radius: 8,
              ),
              AsyncData(:final value) => Text(
                '($value)',
                style: const TextStyle().colored(Colors.blue[600]!),
              ),
              _ => const SizedBox(),
            };
            return CupertinoButton(
              onPressed:
                  telNo.value != null ? () => onCall(telNo.value!) : null,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppText(t.customerService.call, color: Colors.blue[600]),
                  child,
                ],
              ),
            );
          },
        ),
        const Divider(color: AppColors.greyEE, thickness: 0, height: 1),
        CupertinoButton(
          child: AppText(t.customerService.chat, color: Colors.blue[600]),
          onPressed: () => showCustomerService(context),
        ),
        const Divider(color: AppColors.greyEE, thickness: 0, height: 1),
        const SheetBottom(),
      ],
    );
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: child,
    );
  }
}

class InputNumberSheet extends ConsumerStatefulWidget {
  final RegExp? regExp;
  final bool showDot;
  const InputNumberSheet({super.key, this.regExp, this.showDot = false});

  @override
  ConsumerState<InputNumberSheet> createState() => _InputNumberSheetState();
}

class _InputNumberSheetState extends ConsumerState<InputNumberSheet> {
  final ValueNotifier<String> _inputNumberNotifier = ValueNotifier('');

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final selectedCoin =
        ref.watch(selectedCoinProvider(SelectedCoinClan.receiveQrcode))!;
    return ValueListenableBuilder(
      valueListenable: _inputNumberNotifier,
      builder: (context, inputText, _) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheetTitle(titleText: t.finance.inputAmount),
            Text.rich(
              TextSpan(
                text: inputText.isEmpty ? '0' : inputText,
                style: makeTextStyle(fontSize: 24, weight: AppFontWeight.bold),
                children: [
                  const WidgetSpan(child: SizedBox(width: 4)),
                  TextSpan(
                    text: selectedCoin.symbol,
                    style: makeTextStyle(
                      size: AppFontSize.medium,
                      weight: AppFontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: CupertinoNumberKeyboard2(
                showDot: widget.showDot,
                onInput: (value) {
                  final target = '$inputText$value';
                  if (target.canBeInput(widget.regExp)) {
                    _inputNumberNotifier.value = target;
                  }
                },
                onBackspace: () {
                  _inputNumberNotifier.value = inputText.removeLast;
                },
              ),
            ),
            Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: ActionButton(
                text: t.common.ok,
                onPressed: () {
                  final limits =
                      ref
                          .read(
                            apiBakongQrcodeAmountLimitProvider(
                              coin: selectedCoin.symbol,
                              payType: 0,
                              transferType: 'TRANSFER_WALLET',
                            ),
                          )
                          .valueOrNull;
                  if (limits != null) {
                    final minAmount = Decimal.tryParse(limits['minAmount']);
                    final maxAmount = Decimal.tryParse(limits['maxAmount']);
                    if (minAmount != null && maxAmount != null) {
                      final amount = Decimal.parse(_inputNumberNotifier.value);
                      if (amount > maxAmount || amount < minAmount) {
                        showToast(
                          '${t.exchange.limitAmount}: $minAmount ~ $maxAmount ${selectedCoin.symbol}',
                        );
                        return;
                      }
                    }
                  }
                  Navigator.of(context).pop(_inputNumberNotifier.value);
                },
              ),
            ),
            const SheetBottom(),
          ],
        );
      },
    );
  }
}

class BillDetailSheet extends ConsumerWidget {
  final IOrderDetailView bill;
  final bool showBar;
  final bool showButtons;

  const BillDetailSheet({
    super.key,
    required this.bill,
    this.showBar = true,
    this.showButtons = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = bill.buildTitle();
    final header = bill.buildHeader();
    final tiles = bill.buildDetailItemTiles();
    final items = bill.detailItems();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SheetTitle(title: title, titleText: t.bill.detail, showBar: showBar),
        header,
        const SizedBox(height: 16),
        const AppDivider(),
        const SizedBox(height: 8),
        if (tiles != null)
          ...tiles
        else
          ...items!.map((item) => _detailItemTile(item)),
        const SizedBox(height: 8),
        const AppDivider(),
        const SizedBox(height: 16),
        if (showButtons) _buttonsRow(context),
        if (_hasPaymentButton)
          SizedBox(
            width: double.infinity,
            child: ActionButton(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              text: t.common.pay,
              onPressed: () async {
                await _pay(ref);
              },
            ),
          ),
        const SheetBottom(),
      ],
    );
  }

  Widget _detailItemTile(OrderDetailItem item) {
    final rightText = Text(
      item.rightText,
      style: makeTextStyle(size: AppFontSize.mediumLarge),
      textAlign: TextAlign.end,
    );
    return LeftRightTile(
      padding: const EdgeInsets.fromLTRB(16, 8, 24, 8),
      left: AppText(
        item.leftText,
        color: AppColors.text2,
        size: AppFontSize.mediumLarge,
      ),
      right:
          item.copyText == null
              ? rightText
              : Row(
                children: [
                  Expanded(child: rightText),
                  CopyToClipboardButton(
                    item.copyText!,
                    color: AppColors.primary,
                  ),
                ],
              ),
    );
  }

  Widget _buttonsRow(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          _button(
            iconString: 'assets/bill_download.png',
            labelString: t.common.download,
            onPressed: () async {
              showLoading();
              await _saveToAlbum(context);
              hideLoading();
              showToast(t.system.savedToAlbum);
              Navigator.of(context).pop();
            },
          ),
          _button(
            iconString: 'assets/bill_share.png',
            labelString: t.common.share,
            onPressed: () async {
              showLoading();
              final file = await _saveToAlbum(context);
              hideLoading();
              Navigator.of(context).pop();
              shareFile(file);
            },
          ),
        ],
      ),
    );
  }

  Widget _button({
    required String iconString,
    required String labelString,
    VoidCallback? onPressed,
  }) => Expanded(
    child: ColumnButton(
      onPressed: onPressed,
      iconString: iconString,
      spacing: 4,
      label: AppText(labelString, color: AppColors.text2),
    ),
  );

  Future<File> _saveToAlbum(BuildContext context) async {
    final file = await saveWidgeteToFile(
      context,
      AlbumBillDetail(bill: bill),
      'bill_detail',
      saveToAlbum: true,
    );
    return file;
  }

  bool get _hasPaymentButton {
    if (bill is! Bill) return false;
    final billModel = bill as Bill;
    return billModel.billStatus == BillStatus.billMobileRechargePendingPay;
  }

  Future<void> _pay(WidgetRef ref) async {
    if (bill is! Bill) return;
    final billModel = bill as Bill;
    switch (billModel.billStatus) {
      case BillStatus.billMobileRechargePendingPay:
        final pinCode = await showPinCodeVerify(ref);
        if (pinCode == null) return;
        showPaymentProcess(
          context: ref.context,
          accountId: billModel.outAccount!,
          asyncPayment: () async {
            final orderId = billModel.orderId;
            try {
              // sign order
              final signature = await ref.read(
                apiClientSignProvider(clientSign: billModel.clientSign!).future,
              );
              // pay order
              await ref.read(
                apiPayMobileRechargeOrderProvider(
                  orderId: orderId,
                  password: pinCode,
                  clientSign: signature,
                ).future,
              );
              final result = await ref.read(
                getPhoneBillOrderProvider(orderId).future,
              );
              return result;
            } catch (e) {
              showErrorToast(e);
              return ColBillResult.failed(orderId, PaymentType.phoneBill);
            }
          },
        );
      default:
    }
  }
}

class ListTileSheet extends StatelessWidget {
  const ListTileSheet({
    super.key,
    required this.title,
    required this.items,
    this.selectedItem,
  });
  final String title;
  final List<String> items;
  final String? selectedItem;

  @override
  Widget build(BuildContext context) {
    Widget child = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 5),
        Container(
          width: 45,
          height: 4,
          decoration: BoxDecoration(
            color: AppColors.greyEE,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 15),
        Text(title, style: const TextStyle().large().bold()),
        const SizedBox(height: 15),
        const Divider(color: AppColors.greyEE, thickness: 0, height: 1),
        Flexible(
          child: SingleChildScrollView(
            child: Column(
              children: List.generate(items.length, (index) {
                return ListTile(
                  title: Text(items[index]),
                  trailing:
                      items[index] == selectedItem
                          ? Image.asset('assets/checked.png')
                          : null,
                  onTap: () {
                    Navigator.of(context).pop(items[index]);
                  },
                );
              }),
            ),
          ),
        ),
        const SheetBottom(),
      ],
    );
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: child,
    );
  }
}

class PinCodeSheet extends ConsumerWidget {
  const PinCodeSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SheetTitle(titleText: t.pin.authTime.set),
        ..._tiles(context, ref),
        const SheetBottom(),
      ],
    );
  }

  void _setPinCodeAuthType(WidgetRef ref, PinCodeAuth type) async {
    ref.read(pinCodeAuthTypeProvider.notifier).set(type);
  }

  List<Widget> _tiles(BuildContext context, WidgetRef ref) {
    final authType = ref.watch(pinCodeAuthTypeProvider);
    return PinCodeAuth.values
        .map(
          (e) => _tile(
            e,
            selected: e == authType,
            onTap: () {
              Navigator.of(context).pop();
              _setPinCodeAuthType(ref, e);
            },
          ),
        )
        .joinAny(_divider())
        .toList();
  }

  Widget _tile(
    PinCodeAuth authType, {
    required bool selected,
    VoidCallback? onTap,
  }) => ListTile(
    title: Text(
      authType.description,
      style: TextStyle(color: selected ? AppColors.red : AppColors.text),
      textAlign: TextAlign.center,
    ),
    onTap: onTap,
  );

  Widget _divider() => const AppDivider();
}

class SelectDateSheet extends StatefulWidget {
  final DateTime? initialDate;

  const SelectDateSheet({super.key, this.initialDate});

  @override
  State<SelectDateSheet> createState() => _SelectDateSheetState();
}

class _SelectDateSheetState extends State<SelectDateSheet> {
  late ValueNotifier<DateTime?> _selectedDateNotifier;

  @override
  void initState() {
    super.initState();
    _selectedDateNotifier = ValueNotifier(widget.initialDate);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SheetTitle(titleText: t.thunes.selectBirthday),
        SizedBox(
          height: 200,
          child: CupertinoDatePicker(
            mode: CupertinoDatePickerMode.date,
            onDateTimeChanged: (date) => _selectedDateNotifier.value = date,
            initialDateTime: widget.initialDate ?? DateTime.now(),
            maximumDate: DateTime.now(),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          width: double.infinity,
          child: TextButton(
            onPressed: () {
              Navigator.of(
                context,
              ).pop(_selectedDateNotifier.value ?? DateTime.now());
            },
            child: Text(
              t.common.ok,
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SheetBottom(),
      ],
    );
  }
}

// class DateTimerPickerView extends StatelessWidget {
//   const _DateTimerPickerView({this.title, this.initDate, this.limitDate});
//   final String? title;
//   final DateTime? initDate;
//   final DateTime? limitDate;

//   @override
//   Widget build(BuildContext context) {
//     final paddingBottom = MediaQuery.of(context).viewPadding.bottom;

//     /// header
//     final headerView = AppBar(
//       automaticallyImplyLeading: false,
//       backgroundColor: Colors.white,
//       title: Text(title ?? t.widgets.datePicker),
//       actions: [CloseButton(onPressed: Navigator.of(context).pop)],
//     );

//     /// date picker
//     DateTime? dateTime;
//     final pickerView = CupertinoDatePicker(
//       mode: CupertinoDatePickerMode.monthYear,
//       onDateTimeChanged: (date) => dateTime = date,
//       initialDateTime: initDate,
//       maximumDate: limitDate,
//       dateOrder: DatePickerDateOrder.ymd,
//       itemExtent: 80,
//     );

//     /// submit button
//     final submitButton = StateButton(
//         text: t.finance.confirm,
//         color: Colors.white,
//         textColor: AppColors.primary,
//         onTap: () {
//           Navigator.of(context).pop(dateTime ?? initDate ?? DateTime.now());
//         });

//     Widget contentView = Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         headerView,
//         SizedBox(
//           height: 260,
//           child: pickerView,
//         ),
//         submitButton
//       ],
//     );

//     return Container(
//       clipBehavior: Clip.hardEdge,
//       padding: EdgeInsets.only(bottom: paddingBottom),
//       decoration: const BoxDecoration(
//           borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
//           color: Colors.white),
//       child: contentView,
//     );
//   }
// }
