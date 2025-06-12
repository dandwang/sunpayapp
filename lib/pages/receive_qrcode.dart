import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sunpay/providers/apis.dart';
import 'package:sunpay/providers/coin.dart';
import 'package:sunpay/utils/misc.dart';
import 'package:sunpay/utils/overlays.dart';

import '../common/regular_expressions.dart';
import '../common/utils/file.dart';
import '../common/utils/text.dart';
import '../i18n/strings.g.dart';
import '../models/coin.dart';
import '../models/receive_qrcode.dart';
import '../models/user.dart';
import '../providers/me.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';
import '../utils/sheets.dart';
import '../widgets/buttons.dart';
import '../widgets/saved_to_album.dart';
import '../widgets/sheets.dart';
import '../widgets/tiles.dart';
import '../widgets/views.dart';

final _coinProvider = selectedCoinProvider(SelectedCoinClan.receiveQrcode);
final _amountProvider = stringValueProvider(
  StringValueClan.receiveQrcodeAmount,
);
final _viewHiddenProvider = boolValueProvider(BoolValueClan.receiveViewHidden);

class ReceiveQrcodePage extends ConsumerWidget {
  const ReceiveQrcodePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hidden = ref.watch(_viewHiddenProvider);
    return Scaffold(
      appBar: AppBar(title: Image.asset('assets/receive_title.png')),
      body: SafeArea(
        child: Visibility.maintain(
          visible: !hidden,
          child: ListView(
            shrinkWrap: true,
            children: [
              Text(t.receiveQrcode.hint, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              const _Qrcode(margin: EdgeInsets.symmetric(horizontal: 44)),
              const SizedBox(height: 16),
              const _ReceiveTo(),
              const SizedBox(height: 16),
              const _CoinAmountButtons(),
              const SizedBox(height: 16),
              const _DownloadShareButtons(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Qrcode extends ConsumerWidget {
  final EdgeInsets? margin;
  const _Qrcode({this.margin});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).valueOrNull;
    final coin = ref.watch(_coinProvider)!;
    final amount = ref.watch(_amountProvider);
    final asyncQrcode = ref.watch(
      apiGenerateReceiveQrcodeProvider(
        qrcodeType: ReceiveQrcode.personal,
        amount: amount,
        symbol: coin.symbol,
      ),
    );
    return Container(
      margin: margin,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        color: AppColors.red,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey[350]!,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(height: 50, child: SvgPicture.asset('assets/khqr.svg')),
          Material(
            color: Colors.white,
            clipBehavior: Clip.hardEdge,
            shape: const BeveledRectangleBorder(
              borderRadius: BorderRadius.only(topRight: Radius.circular(20.0)),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(32, 16, 32, 4),
                  alignment: Alignment.center,
                  child: Text(
                    me?.nickname ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                InkWell(
                  onTap: () async {
                    await _handleEnterAmount(context, ref, coin);
                  },
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(32, 0, 32, 0),
                    alignment: Alignment.center,
                    child: Text.rich(
                      TextSpan(
                        text: amount.isEmpty ? '0' : amount,
                        style: makeTextStyle(
                          fontSize: 24,
                          weight: AppFontWeight.bold,
                        ),
                        children: [
                          const WidgetSpan(child: SizedBox(width: 4)),
                          TextSpan(
                            text: coin.symbol,
                            style: makeTextStyle(
                              size: AppFontSize.medium,
                              weight: AppFontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const AppDottedLine(),
                const SizedBox(height: 40),
                Stack(
                  children: [
                    _qrcodeSquare(ref, asyncQrcode),
                    if (!asyncQrcode.hasError && asyncQrcode.hasValue)
                      Positioned.fill(
                        child: Center(
                          child: CircleAvatar(
                            backgroundColor: Colors.white,
                            radius: 20,
                            child: Image.asset(
                              'assets/receive_bakong_logo.png',
                              width: 34,
                              height: 34,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget _qrcodeSquare(WidgetRef ref, AsyncValue<String> asyncQrcode) {
  const height = 210.0;
  return switch (asyncQrcode) {
    AsyncLoading() => const SizedBox(height: height, child: LoadingView()),
    AsyncData(value: final data) => BarcodeWidget(
      barcode: Barcode.qrCode(),
      data: data,
      height: height,
    ),
    _ => SizedBox(
      height: height,
      child: ErrorView(
        error: t.error.common.network,
        onPressed: () {
          ref.invalidate(apiGenerateReceiveQrcodeProvider);
        },
      ),
    ),
  };
}

class _ReceiveTo extends ConsumerWidget {
  const _ReceiveTo();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).valueOrNull;
    return Text.rich(
      textAlign: TextAlign.center,
      TextSpan(
        text: t.receiveQrcode.payeeAccount,
        style: makeTextStyle(
          size: AppFontSize.medium,
          weight: AppFontWeight.medium,
        ),
        children: [
          const WidgetSpan(child: SizedBox(width: 4)),
          TextSpan(
            text: me?.account ?? User.noAccount,
            style: makeTextStyle(color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}

class _CoinAmountButtons extends ConsumerWidget {
  const _CoinAmountButtons();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coin = ref.watch(_coinProvider)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 48),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 20,
        children: [
          _button(
            text: t.finance.setCoin,
            onPressed: () async {
              final selectedCoin = await showAppSheet(
                context,
                builder:
                    (_) => SelectCoinSheet(
                      coins: Coin.receivableCoins,
                      initialSelectedCoin: coin,
                    ),
              );
              if (selectedCoin != null) {
                ref.read(_coinProvider.notifier).set(selectedCoin);
                ref.read(_amountProvider.notifier).set('');
              }
            },
          ),
          _button(
            text: t.finance.setAmount,
            onPressed: () async {
              await _handleEnterAmount(context, ref, coin);
            },
          ),
        ],
      ),
    );
  }

  Widget _button({required String text, VoidCallback? onPressed}) => Expanded(
    child: FilledButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: makeTextStyle(weight: AppFontWeight.semiBold),
      ),
      child: Text(text),
    ),
  );
}

class _DownloadShareButtons extends ConsumerWidget {
  const _DownloadShareButtons();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).valueOrNull;
    final coin = ref.watch(_coinProvider)!;
    final amount = ref.watch(_amountProvider);
    final asyncValue = ref.watch(
      apiGenerateReceiveQrcodeProvider(
        qrcodeType: ReceiveQrcode.personal,
        amount: amount,
        symbol: coin.symbol,
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _button(
            iconString: 'assets/receive_download.png',
            labelString: t.common.download,
            onPressed: () async {
              final isReady = _isReady(me, asyncValue);
              if (!isReady) return;
              await _download(
                context,
                me: me!,
                symbol: coin.symbol,
                amount: amount,
                qrcode: asyncValue.requireValue,
              );
            },
          ),
          _button(
            iconString: 'assets/receive_share.png',
            labelString: t.common.share,
            onPressed: () async {
              final passed = _isReady(me, asyncValue);
              if (!passed) return;
              await _share(
                context,
                me: me!,
                symbol: coin.symbol,
                amount: amount,
                qrcode: asyncValue.requireValue,
              );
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
      label: makeText(labelString, color: AppColors.text2),
    ),
  );

  Future<void> _download(
    BuildContext context, {
    required User me,
    required String symbol,
    required String amount,
    required String qrcode,
  }) async {
    try {
      // show widget
      final widget = AlbumReceiveQrcode(
        me: me,
        symbol: symbol,
        amount: amount,
        uri: makeReceiveQrcodeUri(qrcode, symbol, amount),
      );
      showOverlay(
        Container(
          alignment: Alignment.center,
          transformAlignment: Alignment.center,
          transform: Matrix4.identity().scaled(0.8, 0.8),
          child: widget,
        ),
      );
      await Future.delayed(overlayAnimationWaitingDuration);
      await Future.delayed(const Duration(milliseconds: 5000));
      hideOverlay();
      await Future.delayed(overlayAnimationWaitingDuration);
      // save widget to album
      showLoading();
      await saveWidgeteToFile(
        context,
        widget,
        'qrcode_download',
        saveToAlbum: true,
      );
      hideLoading();
      showToast(t.system.savedToAlbum);
    } catch (e) {
      showErrorToast(e);
    } finally {
      hideLoading();
    }
  }

  Future<void> _share(
    BuildContext context, {
    required User me,
    required String symbol,
    required String amount,
    required String qrcode,
  }) async {
    try {
      showLoading();
      final file = await saveWidgeteToFile(
        context,
        AlbumReceiveQrcode(
          me: me,
          symbol: symbol,
          amount: amount,
          uri: makeReceiveQrcodeUri(qrcode, symbol, amount),
        ),
        'qrcode_download',
      );
      hideLoading();
      await shareFile(file);
    } catch (e) {
      showErrorToast(e);
    } finally {
      hideLoading();
    }
  }

  bool _isReady(User? me, AsyncValue<String> asyncValue) {
    if (me == null) {
      showToast(t.error.common.network);
      return false;
    }
    if (asyncValue.hasError || !asyncValue.hasValue) {
      showToast(t.error.common.network);
      return false;
    }
    return true;
  }
}

Future<void> _handleEnterAmount(
  BuildContext context,
  WidgetRef ref,
  Coin coin,
) async {
  const maxIntegerDigits = 13;
  final fractionDigits = coin.displayDecimals;
  final amount = await showAppSheet<String>(
    context,
    builder:
        (_) => InputNumberSheet(
          showDot: fractionDigits == null || fractionDigits > 0,
          regExp:
              fractionDigits != null
                  ? regxDecimal(
                    maxIntegerDigits + fractionDigits,
                    fractionDigits,
                  )
                  : null,
        ),
  );
  if (amount != null) {
    ref.read(_amountProvider.notifier).set(amount);
  }
}
