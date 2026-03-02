import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../common/utils/file.dart';
import '../i18n/strings.g.dart';
import '../models/otc.dart';
import '../models/payment.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';
import '../utils/overlays.dart';
import '../widgets/buttons.dart';
import '../widgets/overlays.dart';
import '../widgets/saved_to_album.dart';
import '../models/order.dart';
import '../utils/sheets.dart';
import '../widgets/sheets.dart';
import '../models/batch_transfer.dart';

class PaymentResultPage extends StatelessWidget {
  const PaymentResultPage({super.key, required this.data});
  final PaymentResult data;

  @override
  Widget build(BuildContext context) {
    final isEmbeddedWebResult = data is EmbeddedWebPaymentResult;
    final scaffold = Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !isEmbeddedWebResult,
        backgroundColor: AppColors.greyF8,
      ),
      backgroundColor: AppColors.greyF8,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(child: _ContentView(data: data)),
            ),
            if (data.status == PaymentStatus.succeed) _ExtraButtons(data: data),
            const SizedBox(height: 15),
            StateButton(
              label: t.common.done,
              state: ButtonState.enabled,
              onPressed: () {
                context.pop();
                if (isEmbeddedWebResult) {
                  context.pop();
                }
              },
            ),
            const SizedBox(height: 24),
            if (data is OtcPaymentResult)
              TextButton(
                style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                onPressed: () {
                  final result = data as OtcPaymentResult;
                  if (result.callbackLaunchUrl != null) {
                    launchUrlString(result.callbackLaunchUrl!);
                  } else {
                    launchUrl(Uri(scheme: paipayUrlScheme));
                  }
                },
                child: Text(
                  t.finance.returnToMerchant,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
          ],
        ),
      ),
    );
    return isEmbeddedWebResult
        ? PopScope(canPop: false, child: scaffold)
        : scaffold;
  }
}

class _ContentView extends StatelessWidget {
  const _ContentView({required this.data});
  final PaymentResult data;

  @override
  Widget build(BuildContext context) {
    final assetName = switch (data.status) {
      PaymentStatus.processing => 'payment_processing.png',
      PaymentStatus.succeed => 'payment_succeed.png',
      PaymentStatus.failed => 'payment_failed.png',
    };
    final typeText = switch (data.type) {
      PaymentType.transfer => t.transfer.self,
      PaymentType.exchange => t.exchange.self,
      PaymentType.scanToPay => t.common.pay,
      PaymentType.phoneBill => t.costOfLiving.payment,
      PaymentType.waterBill => t.costOfLiving.payment,
      PaymentType.elecBill => t.costOfLiving.payment,
      PaymentType.thunes => t.thunes.self,
      PaymentType.batchTransfer => t.common.pay,
    };
    final statusText = switch (data.status) {
      PaymentStatus.processing => t.paymentResult.processing,
      PaymentStatus.succeed => t.paymentResult.succeed,
      PaymentStatus.failed => t.paymentResult.failed,
    };
    final title = data.buildTitle();
    final header = data.buildHeader();
    Widget child = Column(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        if (title != null)
          title
        else ...[
          Image.asset('assets/$assetName'),
          const SizedBox(height: 10),
          Text(
            '$typeText$statusText',
            style: const TextStyle(fontSize: 20, color: AppColors.text),
          ),
          const SizedBox(height: 15),
        ],
        if (header != null) header,
      ],
    );
    child = Column(
      spacing: 20,
      children: [
        child,
        Image.asset('assets/payment_dotted_line.png'),
        _DetailView(data),
      ],
    );

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 15),
      padding: const EdgeInsets.only(left: 15, right: 15, bottom: 15, top: 25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }
}

class _DetailView extends ConsumerWidget {
  const _DetailView(this.data);
  final PaymentResult data;

  void onTapExtra(BuildContext context, {required String extra}) {
    if (extra == t.batchTransfer.receiversDetail) {
      final orderId = (data as BatchTransferResult).billData!.orderId;
      showAppSheet(
        context,
        useSafeArea: true,
        builder: (_) => BatchTransferUserSheet(orderId: orderId),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tiles = data.buildDetailItemTiles();
    if (tiles != null) {
      return Column(children: tiles);
    }
    final items = data.detailItems()!;
    return Column(
      children: List.generate(items.length, (index) {
        final item = items[index];
        void Function()? func;
        if (item.rightTextExtra != null) {
          func = () => onTapExtra(context, extra: item.rightTextExtra!);
        }
        return _Tile(item: item, onTap: func);
      }),
    );
  }
}

class _ExtraButtons extends StatelessWidget {
  const _ExtraButtons({required this.data});
  final PaymentResult data;

  void onAction(BuildContext context, {bool isDownload = true}) async {
    final name = switch (data.type) {
      PaymentType.exchange => 'EXCHANGE',
      PaymentType.transfer || PaymentType.scanToPay => 'TRANSFER',
      PaymentType.phoneBill => 'RECHARGE',
      PaymentType.waterBill => 'RECHARGE',
      PaymentType.elecBill => 'RECHARGE',
      PaymentType.thunes => 'THUNES',
      PaymentType.batchTransfer => 'BATCH_TRANSFER',
    };
    final widget = AlbumBillDetail(bill: data);
    _showAnimator(
      context,
      child: widget,
      forDownload: isDownload,
      file: saveWidgeteToFile(
        context,
        widget,
        'LantonPay-$name-${DateTime.now().toString()}',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const textStyle = TextStyle(fontSize: 12, color: AppColors.grey8F);
    return Row(
      spacing: 40,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CupertinoButton(
          child: Column(
            spacing: 5,
            children: [
              Image.asset('assets/payment_download.png'),
              Text(t.common.download, style: textStyle),
            ],
          ),
          onPressed: () => onAction(context, isDownload: true),
        ),
        CupertinoButton(
          child: Column(
            spacing: 5,
            children: [
              Image.asset('assets/payment_share.png'),
              Text(t.common.share, style: textStyle),
            ],
          ),
          onPressed: () => onAction(context, isDownload: false),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.item, this.onTap});
  final OrderDetailItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textStyle = Theme.of(context).textTheme.bodyMedium;
    Widget rightTextLabel = Text(
      item.rightText,
      style: textStyle,
      maxLines: null,
      textAlign: TextAlign.right,
    );
    if (item.copyText != null) {
      rightTextLabel = Row(
        spacing: 5,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Flexible(child: rightTextLabel),
          SvgPicture.asset(
            'assets/copy_to_clipboard.svg',
            colorFilter: const ColorFilter.mode(
              AppColors.primary,
              BlendMode.srcIn,
            ),
          ),
        ],
      );
    }

    Widget contentView = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 35),
      child: Row(
        spacing: 10,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            item.leftText,
            style: textStyle?.copyWith(color: AppColors.grey8F),
          ),
          Flexible(
            child: Row(
              spacing: 10,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(child: rightTextLabel),
                if (item.rightTextExtra != null)
                  GestureDetector(
                    onTap: onTap,
                    child: Text(
                      item.rightTextExtra!,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    if (item.copyText != null) {
      contentView = GestureDetector(
        child: contentView,
        onTap: () {
          Clipboard.setData(ClipboardData(text: item.copyText!));
          showToast(t.system.copiedToClipboard);
        },
      );
    }
    return contentView;
  }
}

void _showAnimator(
  BuildContext context, {
  required Widget child,
  required bool forDownload,
  required Future<File> file,
}) async {
  await showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss',
    pageBuilder: (_, ani1, ani2) {
      return _AnimatorView(forDownload: forDownload, file: file, child: child);
    },
    transitionDuration: const Duration(milliseconds: 250),
    transitionBuilder: (_, ani1, ani2, child) {
      if (ani1.status == AnimationStatus.reverse) {
        return ScaleTransition(
          scale: Tween<double>(begin: 0.75, end: 0.75).animate(ani1),
          child: FadeTransition(
            opacity: Tween<double>(begin: 1, end: 0.35).animate(ani1),
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 1),
                end: Offset.zero,
              ).animate(ani1),
              child: child,
            ),
          ),
        );
      }
      return FadeTransition(
        opacity: ani1,
        child: ScaleTransition(
          scale: Tween<double>(begin: 1, end: 0.75).animate(ani1),
          child: child,
        ),
      );
    },
  );
  hideOverlay();
}

class _AnimatorView extends StatefulWidget {
  const _AnimatorView({
    required this.child,
    required this.forDownload,
    required this.file,
  });
  final Widget child;
  final bool forDownload;
  final Future<File> file;

  @override
  State<StatefulWidget> createState() => _AnimatorViewState();
}

class _AnimatorViewState extends State<_AnimatorView>
    with TickerProviderStateMixin {
  late AnimationController animator;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      runNextAction();
      showOverlay(
        const LoadingIndicatorOverlay(
          indicator: Indicator.ballClipRotateMultiple,
        ),
      );
    });
  }

  void runNextAction() async {
    final file = await widget.file;
    final fileName = file.path.substring(file.path.lastIndexOf('/') + 1);
    if (widget.forDownload) {
      showToast(t.system.savedToAlbum);
      saveFileToAlbum(file);
      if (mounted) {
        Navigator.of(context).pop();
      }
    } else {
      final xFile = XFile(file.path, mimeType: 'image/*');
      final params = ShareParams(text: fileName, files: [xFile]);
      await SharePlus.instance.share(params);
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(child: widget.child);
  }
}
