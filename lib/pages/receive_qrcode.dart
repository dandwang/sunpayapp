import 'package:auto_size_text/auto_size_text.dart';
import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sunpay/providers/kyc.dart';

import '../common/utils/file.dart';
import '../extensions/object.dart';
import '../i18n/strings.g.dart';
import '../models/coin.dart';
import '../models/kyc.dart';
import '../models/qrcode.dart';
import '../models/user.dart';
import '../providers/apis.dart';
import '../providers/coin.dart';
import '../providers/me.dart';
import '../providers/values.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';
import '../utils/overlays.dart';
import '../utils/sheets.dart';
import '../widgets/buttons.dart';
import '../widgets/saved_to_album.dart';
import '../widgets/sheets.dart';
import '../widgets/text.dart';
import '../widgets/tiles.dart';
import '../widgets/views.dart';
import '../providers/transfer.dart';

final _defaultCoin = Coin.khr;
mixin _Providers {
  SelectedCoinProvider get coinProvider =>
      selectedCoinProvider(SelectedCoinClan.receiveQrcode);
  StringValueProvider get amountProvider =>
      stringValueProvider(StringValueClan.receiveQrcodeAmount);
  BoolValueProvider get viewHiddenProvider =>
      boolValueProvider(BoolValueClan.receiveViewHidden);
}

class ReceiveQrcodePage extends ConsumerWidget with _Providers {
  const ReceiveQrcodePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hidden = ref.watch(viewHiddenProvider);
    final coins = ref.watch(
      getTransferConfigProvider(bizType: 'TRANSFER_WALLET'),
    );
    final contentView = switch (coins) {
      AsyncValue(isLoading: true) => const Center(
        child: CupertinoActivityIndicator(),
      ),
      AsyncData(:final value) when value.isNotEmpty => Visibility.maintain(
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
            const _SetCoinAndAmountButton(),
            const SizedBox(height: 16),
            const _DownloadShareButtons(),
          ],
        ),
      ),
      AsyncValue(:final error) => Column(
        children: [
          Text('$error', style: const TextStyle(color: AppColors.grey8F)),
          FilledButton.icon(
            onPressed: () {
              ref.invalidate(getTransferConfigProvider);
            },
            label: Text(t.common.reload),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
    };
    return Scaffold(
      appBar: AppBar(title: Image.asset('assets/receive_title.png')),
      body: SafeArea(child: contentView),
    );
  }
}

class _Qrcode extends ConsumerWidget with _Providers {
  final EdgeInsets? margin;
  const _Qrcode({this.margin});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kycData = ref.watch(kycDataProvider).value;
    final me = ref.watch(meProvider).value;
    final coin = ref.watch(coinProvider);
    final amount = ref.watch(amountProvider);
    final asyncQrcode = ref.watch(
      apiGenerateReceiveQrcodeProvider(
        receiveQrcode: ReceiveQrcode.bakong,
        amount: amount,
        symbol: coin?.symbol,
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(32, 16, 32, 4),
                  child: Text(
                    _name(me, kycData),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                InkWell(
                  onTap: () async {
                    // await _handleEnterAmount(context, ref);
                  },
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(32, 0, 32, 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text.rich(
                          TextSpan(
                            text: (coin == null)
                                ? (amount.isEmpty ? '0' : amount)
                                : amount,
                            style: makeTextStyle(
                              fontSize: 24,
                              weight: AppFontWeight.bold,
                            ),
                            children: [
                              const WidgetSpan(child: SizedBox(width: 4)),
                              TextSpan(
                                text: coin?.symbol ?? '',
                                style: makeTextStyle(
                                  size: AppFontSize.medium,
                                  weight: AppFontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          textAlign: TextAlign.left,
                        ),
                        if (coin != null || amount.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              ref.invalidate(coinProvider);
                              ref.invalidate(amountProvider);
                            },
                            child: Image.asset('assets/close_circle.png'),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const AppDottedLine(),
                const SizedBox(height: 10),
                _CoinLimitView(),
                const SizedBox(height: 10),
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
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDF6E9),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    t.receiveQrcode.noCurrencyHint,
                    style: const TextStyle(color: Color(0xFFFF8D28)),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 4),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _name(User? me, KycData? kycData) {
    if (me == null) return '';
    if (me.isKYCed) return kycData?.englishFullName ?? '';
    return me.nickname;
  }
}

Widget _qrcodeSquare(WidgetRef ref, AsyncValue<String> asyncQrcode) {
  const height = 210.0;
  return switch (asyncQrcode) {
    AsyncData(value: final data) => BarcodeWidget(
      barcode: Barcode.qrCode(),
      data: data,
      height: height,
    ),
    AsyncError(:final error) => Container(
      padding: const EdgeInsets.all(16),
      height: height,
      child: ErrorView(
        error: error.errorMessage ?? t.error.common.network,
        onPressed: () {
          ref.invalidate(apiGenerateReceiveQrcodeProvider);
        },
      ),
    ),
    _ => const SizedBox(height: height, child: LoadingView()),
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
            text: me?.displayedAccount ?? User.noAccount,
            style: makeTextStyle(color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}

class _CoinLimitView extends ConsumerWidget with _Providers {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coin = ref.watch(coinProvider);
    if (coin == null) {
      return const SizedBox.shrink();
    }
    final limits = ref.watch(
      apiBakongQrcodeAmountLimitProvider(
        coin: coin.symbol,
        payType: 0,
        transferType: 'TRANSFER_WALLET',
      ),
    );

    return switch (limits) {
      AsyncData(:final value) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 20, maxHeight: 30),
        child: Center(
          child: AutoSizeText(
            '${t.exchange.limitAmount}: ${value['minAmount']}~${value['maxAmount']} ${coin.symbol}',
            style: const TextStyle(color: AppColors.orange),
            minFontSize: 10,
          ),
        ),
      ),
      _ => const SizedBox(height: 20),
    };
  }
}

class _SetCoinAndAmountButton extends ConsumerWidget with _Providers {
  const _SetCoinAndAmountButton();

  void onSetCoinAndAmount(WidgetRef ref) async {
    final result = await showAppSheet<(Coin, String)>(
      ref.context,
      builder: (_) => const SetCoinAndAmountSheet(),
    );
    if (result != null) {
      ref.read(coinProvider.notifier).set(result.$1);
      ref.read(amountProvider.notifier).set(result.$2);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 48),
      child: Center(
        child: FilledButton(
          onPressed: () {
            onSetCoinAndAmount(ref);
          },
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            textStyle: makeTextStyle(weight: AppFontWeight.semiBold),
          ),
          child: Text(t.finance.setCoinAndAmount),
        ),
      ),
    );
  }
}

class _DownloadShareButtons extends ConsumerWidget with _Providers {
  const _DownloadShareButtons();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider).value;
    final kycData = ref.watch(kycDataProvider).value;
    final coin = ref.watch(coinProvider);
    final amount = ref.watch(amountProvider);
    final qrcode = ref
        .watch(
          apiGenerateReceiveQrcodeProvider(
            receiveQrcode: ReceiveQrcode.bakong,
            forDownload: true,
            amount: amount,
            symbol: coin?.symbol,
          ),
        )
        .value;
    final qrcodeInfo = ref
        .watch(
          apiGetReceiveQrcodeInfoProvider(receiveQrcode: ReceiveQrcode.bakong),
        )
        .value;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _button(
            iconString: 'assets/receive_download.png',
            labelString: t.common.download,
            onPressed: () async {
              final isReady = _isReady(me, kycData, qrcode, qrcodeInfo);
              if (!isReady) return;
              await _download(
                context,
                me: me!,
                kycData: kycData,
                symbol: coin?.symbol ?? _defaultCoin.symbol,
                amount: amount,
                qrcode: qrcode!,
                qrcodeInfo: qrcodeInfo!,
              );
            },
          ),
          _button(
            iconString: 'assets/receive_share.png',
            labelString: t.common.share,
            onPressed: () async {
              final isReady = _isReady(me, kycData, qrcode, qrcodeInfo);
              if (!isReady) return;
              await _share(
                context,
                me: me!,
                kycData: kycData,
                symbol: coin?.symbol ?? _defaultCoin.symbol,
                amount: amount,
                qrcode: qrcode!,
                qrcodeInfo: qrcodeInfo!,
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
      label: AppText(labelString, color: AppColors.text2),
    ),
  );

  Future<void> _download(
    BuildContext context, {
    required User me,
    KycData? kycData,
    required String symbol,
    required String amount,
    required String qrcode,
    required QrcodeInfo qrcodeInfo,
  }) async {
    try {
      // show widget
      final widget = AlbumReceiveQrcode(
        me: me,
        kycData: kycData,
        symbol: symbol,
        amount: amount,
        qrcode: qrcode,
        qrcodeInfo: qrcodeInfo,
      );
      showOverlay(
        Container(
          alignment: Alignment.center,
          transformAlignment: Alignment.center,
          transform: Matrix4.identity().scaledByDouble(0.8, 0.8, 1, 1),
          child: widget,
        ),
      );
      await Future.delayed(overlayAnimationWaitingDuration);
      await Future.delayed(const Duration(milliseconds: 500));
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
    KycData? kycData,
    required String symbol,
    required String amount,
    required String qrcode,
    required QrcodeInfo qrcodeInfo,
  }) async {
    try {
      showLoading();
      final file = await saveWidgeteToFile(
        context,
        AlbumReceiveQrcode(
          me: me,
          kycData: kycData,
          symbol: symbol,
          amount: amount,
          qrcode: qrcode,
          qrcodeInfo: qrcodeInfo,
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

  bool _isReady(User? me, KycData? kycData, String? qrcode, QrcodeInfo? info) {
    if (me == null) {
      showToast(t.error.common.tryLater);
      return false;
    }
    if (me.isKYCed && kycData == null) {
      showToast(t.error.common.tryLater);
      return false;
    }
    if (qrcode == null || info == null) {
      showToast(t.error.common.tryLater);
      return false;
    }
    return true;
  }
}
