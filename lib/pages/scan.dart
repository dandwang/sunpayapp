import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../common/utils/text.dart';
import '../i18n/strings.g.dart';
import '../utils/logger.dart';
import '../widgets/buttons.dart';

class ScanPage extends ConsumerStatefulWidget {
  const ScanPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ScanPageState();
}

class _ScanPageState extends ConsumerState<ScanPage> {
  late MobileScannerController _controller;
  bool _torchOn = false;

  bool _processing = false;

  @override
  void initState() {
    super.initState();
    _controller = MobileScannerController(formats: _detectingBarcodeFormats);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        foregroundColor: Colors.white,
        backgroundColor: Colors.transparent,
        title: makeText(t.common.scan, color: Colors.white),
      ),
      body: MobileScanner(
        controller: _controller,
        onDetect: (capture) async {
          await Future.delayed(const Duration(milliseconds: 500));
          await _handleBarcodeCapture(capture);
        },
        overlayBuilder: (context, constraints) {
          return SizedBox.expand(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: Image.asset('assets/camera_focus.png')),
                FittedBox(
                  fit: BoxFit.fill,
                  child: Stack(
                    children: [
                      Image.asset('assets/camera_mask.png'),
                      Positioned.fill(
                        child: Column(
                          children: [
                            const SizedBox(height: 36),
                            _cameraButtonsRow(),
                            const SizedBox(height: 16),
                            _logosRow(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _cameraButtonsRow() {
    const textColor = Colors.white;
    final backgroundColor = Colors.white10;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        spacing: 20,
        children: [
          _cameraButton(
            icon:
                _torchOn
                    ? 'assets/camera_flash_on.png'
                    : 'assets/camera_flash.png',
            text: 'Flash',
            textColor: _torchOn ? Colors.black : textColor,
            backgroundColor: _torchOn ? Colors.white : backgroundColor,
            onPressed: () {
              setState(() {
                _torchOn = !_torchOn;
              });
              _controller.toggleTorch();
            },
          ),
          _cameraButton(
            icon: 'assets/camera_qrcode.png',
            text: 'Upload QR',
            textColor: textColor,
            backgroundColor: backgroundColor,
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _cameraButton({
    required String icon,
    required String text,
    required Color textColor,
    required Color backgroundColor,
    VoidCallback? onPressed,
  }) => Expanded(
    child: RowButton(
      iconString: icon,
      label: makeText(text, color: textColor, size: AppFontSize.small),
      spacing: 4,
      backgroundColor: backgroundColor,
      alignment: Alignment.center,
      onPressed: onPressed,
    ),
  );

  Widget _logosRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 20,
      children: [
        Image.asset('assets/camera_sunpay.png'),
        Image.asset('assets/camera_khqr.png'),
      ],
    );
  }

  Future<void> _handleBarcodeCapture(BarcodeCapture capture) async {
    logger.d('handleBarcodeCapture: processing $_processing');
    if (_processing) {
      return;
    }
    // try {
    //   _processing = true;
    //   final List<Barcode> codes = capture.barcodes;
    //   final rawCode = codes[0].rawValue!;
    //   logger.d('Detected QrCode: $rawCode');
    //   await _beep();
    //   switch (widget.reason) {
    //     case ScanCodeReason.fillWithdrawAddress:
    //       bool recognized = false;
    //       for (final code in rawCode.split(':')) {
    //         if (code.isAddress) {
    //           recognized = true;
    //           ref
    //             ..read(stringValueProvider(
    //                         StringValueType.initialWithdrawAddress)
    //                     .notifier)
    //                 .set(code)
    //             ..read(boolValueProvider(BoolValueType.withdrawAddressValueKey)
    //                     .notifier)
    //                 .toggle();
    //           Navigator.of(context).pop();
    //           break;
    //         }
    //       }
    //       if (!recognized) {
    //         showToast(t.barCodeScanner.unrecognizeAddr,
    //             duration: const Duration(seconds: 2));
    //       }
    //     case ScanCodeReason.pay:
    //       final uri = Uri.parse(rawCode);
    //       /// 授权登录
    //       if (uri.queryParameters.containsKey("loginCode")) {
    //         final String loginCode = uri.queryParameters['loginCode']!;
    //         context.pushReplacementNamed(AppRoute.webLoginAuth.name, extra: loginCode);
    //         return;
    //       }
    //       /// 批量转账
    //       if (uri.path.startsWith("/transfer/detail/")) {
    //         context.pushReplacementNamed(
    //           AppRoute.transferDetail.name,
    //           pathParameters: { "id": uri.pathSegments[2] }
    //         );
    //         return;
    //       }
    //       final amount = uri.queryParameters['amount'];
    //       final coinCode = uri.queryParameters['symbol'];
    //       await handleAsyncOperation(shouldShowLoading: true, () async {
    //         var parsedQrCode =
    //             await ref.read(apiParseQrCodeProvider(rawCode).future);
    //         if (coinCode?.isNotEmpty ?? false) {
    //           parsedQrCode =
    //               parsedQrCode.copyWith.transfer(coinCode: coinCode!);
    //         }
    //         if (amount?.isNotEmpty ?? false) {
    //           parsedQrCode = parsedQrCode.copyWith.transfer(amount: amount);
    //         }
    //         final extra = TransferArgs(
    //           payeeId: parsedQrCode.transfer.userId,
    //           coin: parsedQrCode.transferCoin,
    //           amount: parsedQrCode.transfer.amount,
    //         );
    //         context.pushReplacementNamed(AppRoute.transferP1.name,
    //             extra: extra);
    //       });
    //   }
    // } finally {
    //   // wait for route transition to complete
    //   await Future.delayed(const Duration(seconds: 2));
    //   _processing = false;
    // }
  }

  List<BarcodeFormat> get _detectingBarcodeFormats {
    return [BarcodeFormat.qrCode];
  }

  Future<void> _beep() async {
    await AudioPlayer().play(AssetSource('beep.mp3'));
    await Future.delayed(const Duration(milliseconds: 300));
  }
}
