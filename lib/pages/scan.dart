import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../utils/constants.dart';
import '../utils/logger.dart';
import '../i18n/strings.g.dart';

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
    print('Scan page init');
    super.initState();
    _controller = MobileScannerController(formats: _detectingBarcodeFormats);
  }

  @override
  void dispose() {
    print('Scan page dispose');
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).viewPadding.top;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        foregroundColor: Colors.white,
        backgroundColor: Colors.transparent,
        title: Text(
          '扫码',
          style: Theme.of(
            context,
          ).textTheme.titleLarge!.copyWith(color: Colors.white),
        ),
      ),
      body: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final size = constraints.biggest;
          print('size $size');
          return MobileScanner(
            controller: _controller,
            onDetect: (capture) async {
              await Future.delayed(const Duration(milliseconds: 500));
              await _handleBarcodeCapture(capture);
            },
            overlayBuilder: (context, constraints) {
              return Container(color: Colors.green, width: 300, height: 700);
              // return Stack(
              //   children: [
              //     ColorFiltered(
              //       colorFilter: ColorFilter.mode(
              //         Colors.black.withAlpha(204),
              //         BlendMode.srcOut,
              //       ), // This one will create the magic
              //       child: Stack(
              //         fit: StackFit.expand,
              //         children: [
              //           Container(
              //             decoration: const BoxDecoration(
              //               color: Colors.black,
              //               backgroundBlendMode: BlendMode.dstOut,
              //             ), // This one will handle background + difference out
              //           ),
              //           Align(
              //             alignment: const Alignment(0, -0.2),
              //             child: Container(
              //               width: scanWindowSize,
              //               height: scanWindowSize,
              //               decoration: BoxDecoration(
              //                 color: Colors.black,
              //                 borderRadius: BorderRadius.circular(16),
              //               ),
              //             ),
              //           ),
              //         ],
              //       ),
              //     ),
              //     Positioned.fill(
              //       child: Column(
              //         children: [
              //           SizedBox(height: topPadding + kToolbarHeight + 44),
              //           Padding(
              //             padding: const EdgeInsets.symmetric(horizontal: 16),
              //             child: Text(
              //               't.barCodeScanner.scanHints',
              //               style: Theme.of(context)
              //                   .textTheme
              //                   .titleMedium
              //                   ?.copyWith(color: Colors.white),
              //               textAlign: TextAlign.center,
              //             ),
              //           ),
              //           SizedBox(height: scanWindowSize + 160),
              //           Row(
              //             mainAxisAlignment: MainAxisAlignment.center,
              //             children: [
              //               Column(
              //                 children: [
              //                   IconButton(
              //                     onPressed: () {
              //                       setState(() {
              //                         _torchOn = !_torchOn;
              //                       });
              //                       _controller.toggleTorch();
              //                     },
              //                     icon: Image.asset(
              //                       _torchOn
              //                           ? 'assets/camera_torch_on.png'
              //                           : 'assets/camera_torch_off.png',
              //                     ),
              //                   ),
              //                   Text(
              //                     t.barCodeScanner.flash,
              //                     style: Theme.of(context)
              //                         .textTheme
              //                         .bodyMedium!
              //                         .copyWith(color: Colors.white),
              //                   ),
              //                 ],
              //               ),
              //               const SizedBox(width: 60),
              //               Column(
              //                 children: [
              //                   IconButton(
              //                     onPressed: () async {
              //                       final imageFile = await ImagePicker()
              //                           .pickImage(
              //                               source: ImageSource.gallery,
              //                               maxWidth: 600,
              //                               maxHeight: 800);
              //                       if (imageFile == null) {
              //                         return;
              //                       }
              //                       final capture =
              //                           await _controller.analyzeImage(
              //                         imageFile.path,
              //                         formats: _detectingBarcodeFormats,
              //                       );
              //                       if (capture == null) {
              //                         showToast(t.barCodeScanner.unrecognize);
              //                         return;
              //                       }
              //                       await _handleBarcodeCapture(capture);
              //                     },
              //                     icon: Image.asset('assets/camera_gallery.png'),
              //                   ),
              //                   Text(
              //                     t.barCodeScanner.uploadQr,
              //                     style: Theme.of(context)
              //                         .textTheme
              //                         .bodyMedium!
              //                         .copyWith(color: Colors.white),
              //                   ),
              //                 ],
              //               ),
              //             ],
              //           )
              //         ],
              //       ),
              //     ),
              //   ],
              // );
            },
            // errorBuilder: (p0, p1, p2) => Center(
            //   child: Center(
            //     child: Column(
            //       mainAxisSize: MainAxisSize.min,
            //       children: [
            //         Text(
            //           t.barCodeScanner.cameraQuanity,
            //           style: Theme.of(context).textTheme.titleMedium,
            //         ),
            //         if (Platform.isIOS) ...[
            //           const SizedBox(height: 16),
            //           FilledButton(
            //             onPressed: () {
            //               // can only open the main settings on ios >= 18
            //               final settings =
            //                   OpenSettingsPlus.shared as OpenSettingsPlusIOS;
            //               settings.photosAndCamera();
            //             },
            //             child: Text(t.barCodeScanner.on),
            //           ),
            //         ]
            //       ],
            //     ),
            //   ),
            // ),
          );
        },
      ),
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
    // switch (widget.reason) {
    //   case ScanCodeReason.pay:
    //     return [BarcodeFormat.qrCode];
    //   default:
    //     return [];
    // }
    return [BarcodeFormat.qrCode];
  }

  Future<void> _beep() async {
    await AudioPlayer().play(AssetSource('beep.mp3'));
    await Future.delayed(const Duration(milliseconds: 300));
  }
}
