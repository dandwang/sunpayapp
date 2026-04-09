import 'dart:io';
import 'dart:math';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:decimal/decimal.dart';
import 'package:dotted_line/dotted_line.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:loadmore_listview/loadmore_listview.dart';

import '../common/extensions/iterable.dart';
import '../common/utils/file.dart';
import '../extensions/string.dart';
import '../extensions/text_style.dart';
import '../i18n/strings.g.dart';
import '../models/bill.dart';
import '../models/coin.dart';
import '../models/order.dart';
import '../models/user.dart';
import '../pages/payment_process.dart';
import '../pages/pin_code_verify.dart';
import '../providers/apis.dart';
import '../providers/coin.dart';
import '../providers/local_auth.dart';
import '../providers/locale.dart';
import '../providers/me.dart';
import '../providers/utils.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import '../utils/local_auth.dart';
import '../utils/overlays.dart';
import '../widgets/buttons.dart';
import '../widgets/tiles.dart';
import '../widgets/wrappers.dart';
import '../models/cost_of_living.dart';
import '../models/payment.dart';
import '../providers/cost_of_living.dart';
import '../providers/pay_crypto.dart';
import '../models/batch_transfer.dart';
import '../providers/batch_transfer.dart';
import '../widgets/views.dart';
import '../providers/transfer.dart';
import '../utils/sheets.dart';
import 'cupertino_keyboard.dart';
import 'images.dart';
import 'saved_to_album.dart';
import 'text.dart';
import 'user.dart';
import '/pages/customer_service.dart';

class SheetTitle extends StatelessWidget {
  final Widget? title;
  final String? titleText;
  final bool showBar;
  final bool hasClose;

  const SheetTitle({
    super.key,
    this.title,
    this.titleText,
    this.showBar = true,
    this.hasClose = false,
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
          IconButton(
            onPressed: hasClose ? Navigator.of(context).pop : null,
            icon: hasClose
                ? const Icon(Icons.close, size: iconSize)
                : const SizedBox(width: iconSize),
          ),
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
    final me = ref.watch(meProvider).value;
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
      showLoading();
      final avatarUrl = await ref.read(
        apiUploadFileProvider(file: File(image.path)).future,
      );
      await ref.read(apiUpdateMyAvatarProvider(avatarUrl: avatarUrl).future);
      ref.read(meProvider.notifier).reload();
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
    itemBuilder: (BuildContext context, int index) => ValueListenableBuilder(
      valueListenable: _selectedCoinNotifier,
      builder: (context, coin, _) => _tile(
        widget.coins[index],
        coin?.symbol == widget.coins[index].symbol,
      ),
    ),
    separatorBuilder: (BuildContext context, int index) =>
        const SizedBox(height: 4),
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
          trailing: langCode == 'en'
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
          trailing: langCode == 'km'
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
          trailing: langCode == 'zh'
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

class ContactUsSheet extends ConsumerWidget {
  const ContactUsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncTypes = ref.watch(apiGetCustomerServiceTypesProvider);
    const textStyle = TextStyle(
      color: Color(0xFF0066FF),
      fontSize: 16,
      fontWeight: FontWeight.w600,
    );
    final listView = switch (asyncTypes) {
      AsyncValue(isLoading: true) => const SizedBox(
        width: double.infinity,
        height: 120,
        child: Center(child: CupertinoActivityIndicator()),
      ),
      AsyncData(:final value) => ListView.separated(
        shrinkWrap: true,
        itemBuilder: (_, index) {
          final assetName = switch (value[index].value) {
            'PHONE' => 'assets/contact_phone.png',
            'TELEGRAM' => 'assets/contact_customer_service.png',
            _ => null,
          };
          return Container(
            constraints: const BoxConstraints(minHeight: 50),
            child: InkWell(
              onTap: () async {
                context.pop();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => CustomerServicePage(type: value[index],),
                  ),
                );
                // context.pushNamed(
                //   AppRoute.customerService.name,
                //   extra: value[index],
                // );
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: .min,
                children: [
                  if (assetName != null)
                  Image.asset(assetName, width: 24, height: 24),
                  const SizedBox(width: 4),
                  Text(value[index].label, style: textStyle),
                ],
              ),
            ),
          );
        },
        separatorBuilder: (_, _) {
          return const Divider(
            color: AppColors.greyEE,
            thickness: 0,
            height: 1,
          );
        },
        itemCount: value.length,
      ),
      AsyncValue(:final error) => SizedBox(
        height: 200,
        child: ErrorView(
          error: error!.toString(),
          onPressed: () {
            ref.invalidate(apiGetCustomerServiceTypesProvider);
          },
        ),
      ),
    };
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
        listView,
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

class SetCoinAndAmountSheet extends ConsumerStatefulWidget {
  const SetCoinAndAmountSheet({super.key});

  @override
  ConsumerState<SetCoinAndAmountSheet> createState() =>
      _SetCoinAndAmountSheetState();
}

class _SetCoinAndAmountSheetState extends ConsumerState<SetCoinAndAmountSheet> {
  final coinProvider = selectedCoinProvider(SelectedCoinClan.sheet);
  late final ValueNotifier<String> _inputNumberNotifier;
  bool expandedCoinPicker = false;

  @override
  void initState() {
    super.initState();
    final amount = ref.read(
      stringValueProvider(StringValueClan.receiveQrcodeAmount),
    );
    _inputNumberNotifier = ValueNotifier(amount);
  }

  /// 点击确认触发
  void onAction() {
    final coin = ref.read(coinProvider);
    final limits = ref
        .read(
          apiBakongQrcodeAmountLimitProvider(
            coin: coin!.symbol,
            payType: 0,
            transferType: 'TRANSFER_WALLET',
          ),
        )
        .value;

    final amount = _inputNumberNotifier.value.isEmpty
        ? '0'
        : _inputNumberNotifier.value;
    final nonZero = Decimal.parse(amount) > Decimal.zero;
    if (limits != null && nonZero) {
      final minAmount = Decimal.tryParse(limits['minAmount']);
      final maxAmount = Decimal.tryParse(limits['maxAmount']);
      if (minAmount != null && maxAmount != null) {
        final amount = Decimal.parse(_inputNumberNotifier.value);
        if (amount > maxAmount || amount < minAmount) {
          showToast(
            '${t.exchange.limitAmount}: $minAmount ~ $maxAmount ${coin.symbol}',
          );
          return;
        }
      }
    }
    Navigator.of(
      context,
    ).pop((coin, nonZero ? _inputNumberNotifier.value : ''));
  }

  /// 币种按钮
  Widget buildCoinButton(
    Coin coin, {
    bool selected = true,
    bool showArrow = true,
  }) {
    final color = selected ? Colors.white : Colors.grey;
    return Container(
      decoration: BoxDecoration(
        color: selected ? AppColors.primary : Colors.white,
        borderRadius: BorderRadius.circular(5),
      ),
      padding: const EdgeInsets.only(left: 5, right: 0),
      child: GestureDetector(
        onTap: () {
          setState(() {
            expandedCoinPicker = !expandedCoinPicker;
          });
          ref.read(coinProvider.notifier).set(coin);
        },
        child: Row(
          spacing: 4,
          children: [
            Text(
              coin.symbol,
              style: TextStyle(fontSize: 16, color: color),
              textScaler: TextScaler.noScaling,
            ),
            if (showArrow) Icon(Icons.keyboard_arrow_down, color: color),
          ],
        ),
      ),
    );
  }

  /// 币种选择下拉按钮
  Widget buildCoinButtonDropdown(Coin coin) {
    final coins = ref
        .read(getTransferConfigProvider(bizType: 'TRANSFER_WALLET'))
        .unwrapPrevious()
        .value!;
    final padding = switch (expandedCoinPicker) {
      true => const EdgeInsets.all(5),
      _ => null,
    };
    final decoration = switch (expandedCoinPicker) {
      true => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(5),
        boxShadow: kElevationToShadow[1]!,
      ),
      _ => null,
    };
    final child = switch (expandedCoinPicker) {
      true => Column(
        spacing: 5,
        children: List.generate(coins.length, (index) {
          final builtCoin = switch (coins[index].currencyCode) {
            'USD' => Coin.usd,
            'KHR' => Coin.khr,
            _ => Coin(symbol: coins[index].currencyCode, valid: true, showStatus: true),
          };
          return buildCoinButton(
            builtCoin,
            selected: coin.symbol == coins[index].currencyCode,
            showArrow: false,
          );
        }),
      ),
      _ => buildCoinButton(coin),
    };
    return AnimatedContainer(
      width: expandedCoinPicker ? 78 : 68,
      height: expandedCoinPicker ? 65 : 25,
      duration: const Duration(milliseconds: 250),
      padding: padding,
      decoration: decoration,
      child: child,
    );
  }

  /// 金额
  Widget buildAmountView(String amount) {
    final amountColor = switch (amount.isEmpty) {
      false => Colors.black,
      _ => AppColors.greyBB,
    };
    return Flexible(
      child: AutoSizeText(
        maxLines: 1,
        amount.isEmpty ? '0' : amount,
        style: TextStyle(
          fontSize: 64,
          fontWeight: FontWeight.bold,
          color: amountColor,
          height: 0.8,
        ),
        minFontSize: 8,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedCoin = ref.watch(coinProvider)!;
    final amountLimits = ref.watch(
      apiBakongQrcodeAmountLimitProvider(
        coin: selectedCoin.symbol,
        payType: 0,
        transferType: 'TRANSFER_WALLET',
      ),
    );
    final amountLimitView = switch (amountLimits) {
      AsyncValue(isLoading: true) => const Center(
        child: CupertinoActivityIndicator(),
      ),
      AsyncData(:final value) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 20, maxHeight: 30),
        child: Center(
          child: AutoSizeText(
            '${t.exchange.limitAmount}: ${value['minAmount']}~${value['maxAmount']} ${selectedCoin.symbol}',
            style: const TextStyle(color: AppColors.orange),
            minFontSize: 10,
          ),
        ),
      ),
      _ => const SizedBox(height: 20),
    };

    return ValueListenableBuilder(
      valueListenable: _inputNumberNotifier,
      builder: (context, inputText, _) {
        void Function()? actionCallback = onAction;
        if (amountLimits.unwrapPrevious().value == null) {
          actionCallback = null;
        }
        if (inputText.isEmpty || Decimal.tryParse(inputText) == Decimal.zero) {
          actionCallback = null;
        }
        return Column(
          spacing: 10,
          mainAxisSize: MainAxisSize.min,
          children: [
            SheetTitle(titleText: t.finance.inputAmount),
            Container(
              height: 80,
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Row(
                spacing: 5,
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildAmountView(inputText),
                  buildCoinButtonDropdown(selectedCoin),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: CupertinoNumberKeyboard2(
                showDot: selectedCoin.allowInputDecimalPoint,
                onInput: (value) {
                  final target = '$inputText$value';
                  if (target.canBeInput(selectedCoin.regExpForInput)) {
                    _inputNumberNotifier.value = target;
                  }
                },
                onBackspace: () {
                  _inputNumberNotifier.value = inputText.removeLast;
                },
              ),
            ),
            amountLimitView,
            SizedBox(
              width: double.infinity,
              child: ActionButton(text: t.common.ok, onPressed: actionCallback),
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
      // mainAxisSize: MainAxisSize.min,
      children: [
        SheetTitle(title: title, titleText: t.bill.detail, showBar: showBar),
        ?header,
        const SizedBox(height: 16),
        const AppDivider(),
        const SizedBox(height: 8),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                if (tiles != null)
                  ...tiles
                else
                  ...items?.map(
                        (item) => _detailItemTile(item, context: context),
                      ) ??
                      [],
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        const AppDivider(),
        const SizedBox(height: 16),
        if (showButtons) _buttonsRow(context),
        if (_hasPaymentButton)
          SizedBox(
            width: double.infinity,
            child: ActionButton(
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

  Widget _detailItemTile(
    OrderDetailItem item, {
    required BuildContext context,
  }) {
    Widget rightText = Text(
      item.rightText,
      style: makeTextStyle(size: AppFontSize.mediumLarge),
      textAlign: TextAlign.end,
    );
    if (item.rightTextExtra != null) {
      rightText = Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          rightText,
          const SizedBox(width: 10),
          Flexible(
            child: GestureDetector(
              onTap: () {
                if (item.rightTextExtra == t.batchTransfer.receiversDetail) {
                  final orderId = (bill as Bill).orderId;
                  showAppSheet(
                    context,
                    useSafeArea: true,
                    builder: (_) => BatchTransferUserSheet(orderId: orderId),
                  );
                }
              },
              child: Text(
                item.rightTextExtra!,
                style: makeTextStyle(
                  color: AppColors.primary,
                  size: AppFontSize.mediumLarge,
                  weight: AppFontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return LeftRightTile(
      padding: const EdgeInsets.fromLTRB(16, 8, 24, 8),
      left: AppText(
        item.leftText,
        color: AppColors.text2,
        size: AppFontSize.mediumLarge,
      ),
      right: item.copyText == null
          ? rightText
          : Row(
              children: [
                Expanded(child: rightText),
                CopyToClipboardButton(item.copyText!, color: AppColors.primary),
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
              try {
                showLoading();
                await _saveToAlbum(context);
                showToast(t.system.savedToAlbum);
                if (!context.mounted) return;
                Navigator.of(context).pop();
              } catch (e) {
                showErrorToast(e);
              } finally {
                hideLoading();
              }
            },
          ),
          _button(
            iconString: 'assets/bill_share.png',
            labelString: t.common.share,
            onPressed: () async {
              try {
                showLoading();
                final file = await _saveToAlbum(context);
                if (!context.mounted) return;
                Navigator.of(context).pop();
                shareFile(file);
              } catch (e) {
                showErrorToast(e);
              } finally {
                hideLoading();
              }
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
    final status = billModel.billStatus.id;
    return status == BillStatus.billMobileRechargePendingPay ||
        status == BillStatus.billBatchTransferWaitPay;
  }

  Future<void> _pay(WidgetRef ref) async {
    if (bill is! Bill) return;
    final billModel = bill as Bill;
    switch (billModel.billStatus.id) {
      case BillStatus.billMobileRechargePendingPay:
        final pinCode = await showPinCodeVerify(ref);
        if (pinCode == null) return;
        if (!ref.context.mounted) return;
        showPaymentProcess(
          context: ref.context,
          accountId: billModel.outAccount!,
          asyncPayment: () async {
            final orderId = billModel.orderId;
            try {
              // sign order
              final signature = await ref
                  .read(payCryptoInstanceProvider.notifier)
                  .sign(billModel.clientSign!);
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
              if (ref.context.mounted) {
                showErrorToast(e);
              }
              return ColBillResult.failed(orderId, PaymentType.phoneBill);
            }
          },
        );
        break;
      case BillStatus.billBatchTransferWaitPay:
        final pinCode = await showPinCodeVerify(
          ref,
          contentView: BatchTransferContentView(
            symbol: billModel.symbol,
            amount: billModel.amount,
          ),
        );
        if (pinCode == null) return;
        if (!ref.context.mounted) return;
        showPaymentProcess(
          context: ref.context,
          accountId:
              '${t.batchTransfer.self}: ${billModel.amount} ${billModel.symbol}',
          asyncPayment: () async {
            final orderId = billModel.orderId;
            try {
              // sign order
              final signature = await ref
                  .read(payCryptoInstanceProvider.notifier)
                  .sign(billModel.clientSign!);
              // pay order
              final payOptions = {
                'transferCode': orderId,
                'clientSign': signature,
                'payPassword': pinCode,
              };
              await ref.read(payTransferOrderProvider(payOptions).future);
              final result = await ref.refresh(
                getBatchTransferDetailProvider(orderId).future,
              );
              return result;
            } catch (e) {
              showErrorToast(e);
              return BatchTransferResult.failed(orderId);
            }
          },
        );
        break;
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
                  trailing: items[index] == selectedItem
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

class BackgroundLockLatencySheet extends ConsumerWidget {
  const BackgroundLockLatencySheet({super.key});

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

  List<Widget> _tiles(BuildContext context, WidgetRef ref) {
    final backgroundLockLatency = ref.watch(backgroundLockLatencyEnumProvider);
    return BackgroundLockLatency.values
        .map(
          (e) => _tile(
            e,
            selected: e == backgroundLockLatency,
            onTap: () {
              Navigator.of(context).pop();
              ref.read(backgroundLockLatencyEnumProvider.notifier).set(e);
            },
          ),
        )
        .joinAny(_divider())
        .toList();
  }

  Widget _tile(
    BackgroundLockLatency backgroundLockLatency, {
    required bool selected,
    VoidCallback? onTap,
  }) => ListTile(
    title: Text(
      backgroundLockLatency.description,
      style: TextStyle(color: selected ? AppColors.primary : AppColors.text),
      textAlign: TextAlign.center,
    ),
    onTap: onTap,
  );

  Widget _divider() => const AppDivider();
}

class SelectDateSheet extends StatefulWidget {
  final String? title;
  final DateTime? initialDate;

  const SelectDateSheet({super.key, this.title, this.initialDate});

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
        SheetTitle(titleText: widget.title ?? t.thunes.selectDate),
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

class LocalAuthSheet extends ConsumerStatefulWidget {
  const LocalAuthSheet({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _LocalAuthSheetState();
}

class _LocalAuthSheetState extends ConsumerState<LocalAuthSheet> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final systemEnabled =
        ref.watch(localAuthSystemEnabledProvider).value ?? false;
    return ListView(
      shrinkWrap: true,
      padding: MediaQuery.of(context).viewInsets,
      children: [
        SheetTitle(titleText: t.common.select),
        if (systemEnabled)
          ListTile(
            leading: const Icon(Icons.key, color: AppColors.primary),
            title: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Text(t.localAuth.system.self),
            ),
            onTap: () {
              Navigator.of(context).pop();
              authenticateLocally(ref);
            },
          ),
        ListTile(
          leading: const Icon(Icons.logout, color: AppColors.primary),
          title: Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Text(t.localAuth.switchAccount),
          ),
          onTap: () {
            Navigator.of(context).pop();
            ref.read(utilsProvider.notifier).askToLogout();
          },
        ),
        const SheetBottom(),
      ],
    );
  }
}

/// 批量转账人列表
class BatchTransferUserSheet extends StatelessWidget {
  const BatchTransferUserSheet({super.key, required this.orderId});
  final String orderId;

  Widget buildHeader() {
    final textStyle = const TextStyle().size(14).colored(AppColors.grey77);
    return Row(
      children: [
        Expanded(child: Text(t.batchTransfer.mobile, style: textStyle)),
        Expanded(
          child: Text(
            t.batchTransfer.symbol(symbol: 'USD'),
            style: textStyle,
            textAlign: TextAlign.center,
          ),
        ),
        Expanded(
          child: Text(
            t.batchTransfer.status,
            style: textStyle,
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  Widget buildRow(List<String> texts, Color color) {
    return Row(
      children: [
        Expanded(
          child: Text(
            texts[0],
            style: const TextStyle().size(14).colored(AppColors.grey77),
          ),
        ),
        Expanded(
          child: Text(
            texts[1],
            style: const TextStyle().size(14).colored(Colors.black),
            textAlign: TextAlign.center,
          ),
        ),
        Expanded(
          child: Text(
            texts[2],
            style: const TextStyle().size(14).colored(color),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(t.batchTransfer.usersDetail),
        backgroundColor: Colors.white,
        actions: const [CloseButton()],
      ),
      backgroundColor: Colors.white,
      body: Column(
        children: [
          Container(
            height: 40,
            margin: const EdgeInsets.symmetric(horizontal: 15),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: buildHeader(),
          ),
          const DottedLine(dashColor: AppColors.dashline),
          Expanded(
            child: Consumer(
              builder: (_, ref, _) {
                final provider = batchTransferUserPaginationProvider(orderId);
                final pagination = ref.watch(provider);
                return switch (pagination) {
                  AsyncValue(isLoading: true) => const Center(
                    child: CupertinoActivityIndicator(),
                  ),
                  AsyncData(:final value) => LoadMoreListView.builder(
                    onLoadMore: () async {
                      await ref.read(provider.notifier).loadMore(orderId);
                    },
                    hasMoreItem: value.hasMoreItems,
                    itemCount: value.items.length,
                    itemBuilder: (_, index) {
                      final e = value.items[index];
                      return Container(
                        height: 40,
                        margin: const EdgeInsets.symmetric(horizontal: 15),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: buildRow([
                          e.userPhone,
                          e.amount,
                          e.statusText,
                        ], e.statusColor),
                      );
                    },
                  ),
                  AsyncValue(:final error) => ErrorView(
                    error: error!,
                    onPressed: () {
                      ref.invalidate(provider);
                    },
                  ),
                };
              },
            ),
          ),
        ],
      ),
    );
  }
}
