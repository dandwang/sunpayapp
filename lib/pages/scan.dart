import 'package:audioplayers/audioplayers.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../i18n/strings.g.dart';
import '../models/qrcode.dart';
import '../providers/apis.dart';
import '../providers/me.dart';
import '../providers/transfer.dart';
import '../utils/logger.dart';
import '../utils/overlays.dart';
import '../utils/permissions.dart';
import '../utils/routes.dart';
import '../widgets/buttons.dart';
import '../widgets/text.dart';

class ScanPage extends ConsumerStatefulWidget {
  const ScanPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _ScanPageState();
}

class _ScanPageState extends ConsumerState<ScanPage> {
  late MobileScannerController _controller;
  bool _torchOn = false;

  bool _processing = false;
  final configProvider = getTransferConfigProvider(
    bizType: 'TRANSFER_WALLET',
    dr: 1,
  );

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      .portraitUp,
    ]);
    _controller = MobileScannerController(formats: _detectingBarcodeFormats);
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([
      .portraitUp,
      .portraitDown,
      .landscapeLeft,
      .landscapeRight,
    ]);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(configProvider);
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        foregroundColor: Colors.white,
        backgroundColor: Colors.transparent,
        title: AppText(t.common.scan, color: Colors.white),
      ),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: (capture) async {
              await Future.delayed(const Duration(milliseconds: 500));
              await _handleBarcodeCapture(capture);
            },
            // overlayBuilder: (context, constraints) {
            //   return SizedBox.expand(
            //     child: Column(
            //       crossAxisAlignment: CrossAxisAlignment.stretch,
            //       children: [
            //         Expanded(child: Image.asset('assets/camera_focus.png')),
            //         FittedBox(
            //           fit: BoxFit.fill,
            //           child: Stack(
            //             children: [
            //               Image.asset('assets/camera_mask.png'),
            //               Positioned.fill(
            //                 child: Column(
            //                   children: [
            //                     const SizedBox(height: 36),
            //                     _cameraButtonsRow(),
            //                     const SizedBox(height: 16),
            //                     _logosRow(),
            //                   ],
            //                 ),
            //               ),
            //             ],
            //           ),
            //         ),
            //       ],
            //     ),
            //   );
            // },
          ),
          Positioned(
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
          ),
        ],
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
            icon: _torchOn
                ? 'assets/camera_flash_on.png'
                : 'assets/camera_flash.png',
            text: t.scanQrcode.torch,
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
            text: t.scanQrcode.uploadQR,
            textColor: textColor,
            backgroundColor: backgroundColor,
            onPressed: () async {
              await _pickQrcodeFromAlbum();
            },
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
      label: AppText(text, color: textColor, size: AppFontSize.small),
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
        Image.asset('assets/camera_lanton.png'),
        Image.asset('assets/camera_khqr.png'),
      ],
    );
  }

  Future<void> _pickQrcodeFromAlbum() async {
    final imageFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );
    if (imageFile == null) {
      return;
    }
    final capture = await _controller.analyzeImage(
      imageFile.path,
      formats: _detectingBarcodeFormats,
    );
    if (capture == null) {
      showToast(t.scanQrcode.cannotRecognize);
      return;
    }
    await _handleBarcodeCapture(capture);
  }

  Future<void> _handleBarcodeCapture(BarcodeCapture capture) async {
    logger.d('handleBarcodeCapture: processing $_processing');
    if (_processing) {
      return;
    }
    try {
      _processing = true;
      final permission = ref.read(apiGetPermissionsProvider).value;
      final me = ref.read(meProvider).value;
      final isReady = checkIfUserPermissionReady(me, permission);
      if (!isReady) return;
      if (!permission!.bakongEgress) {
        showToast(t.finance.unavailableFunction);
        return;
      }
      final List<Barcode> codes = capture.barcodes;
      final qrcode = codes[0].rawValue!;
      logger.d('Detected Qrcode: $qrcode');
      await _beep();
      if (!mounted) return;
      final uri = Uri.parse(qrcode);

      /// 授权登录
      if (uri.queryParameters.containsKey('loginCode')) {
        final String loginCode = uri.queryParameters['loginCode']!;
        context.pushReplacementNamed(
          AppRoute.webLoginAuth.name,
          extra: loginCode,
        );
        return;
      }

      /// 批量转账
      if (uri.path.startsWith('/transfer/detail/')) {
        context.pushReplacementNamed(
          AppRoute.batchTransfer.name,
          extra: {'id': uri.pathSegments[2]},
        );
        return;
      }

      showLoading();
      final payee = await ref.read(
        apiParseQrcodeProvider(qrcode: qrcode).future,
      );
      if (payee.coin == null) {
        showToast(t.scanQrcode.cannotRecognize);
        return;
      }
      final config = await ref.watch(configProvider.future);
      if (!mounted) return;
      final findCoin = config.firstWhereOrNull(
        (e) => e.currencyCode == payee.coin!.symbol,
      );
      if (findCoin == null) {
        showToast(t.scanQrcode.cannotRecognize);
        return;
      }
      if (me!.account == payee.account) {
        showToast(t.scanQrcode.dontPayForMyself);
        return;
      }
      if (payee.qrcodeType == ReceiveQrcodeType.bakong) {
        context.pushReplacementNamed(
          AppRoute.scanToPay.name,
          extra: (qrcode, payee),
        );
      } else {
        context.pushReplacementNamed(
          AppRoute.transfer2Lantonpay.name,
          extra: payee,
        );
      }
    } catch (err) {
      showErrorToast(err);
    } finally {
      hideLoading();
      // wait for route transition to complete
      await Future.delayed(const Duration(seconds: 2));
      _processing = false;
    }
  }

  List<BarcodeFormat> get _detectingBarcodeFormats {
    return [BarcodeFormat.qrCode];
  }

  Future<void> _beep() async {
    await AudioPlayer().play(AssetSource('beep.mp3'));
    await Future.delayed(const Duration(milliseconds: 300));
  }
}
