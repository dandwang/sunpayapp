import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/utils/overlays.dart';
import 'package:sunpay/widgets/buttons.dart';
import 'package:sunpay/widgets/tiles.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/apis.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';
import '../utils/logger.dart';
import '../utils/routes.dart';

class PaymentPage extends ConsumerStatefulWidget {
  final String orderId;
  final String bizType;
  final String paymentMethod;
  final String callbackRoute;

  const PaymentPage({
    super.key,
    required this.orderId,
    required this.bizType,
    required this.paymentMethod,
    required this.callbackRoute,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _PaymentPageState();
}

class _PaymentPageState extends ConsumerState<PaymentPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('支付')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              ActionButton(
                text: '支付',
                onPressed: () async {
                  await _submit();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    try {
      showLoading();
      // final authCode = await ref.read(
      //   apiAuthorizeAppProvider(
      //     authAppId: widget.authAppId,
      //     authState: widget.authState,
      //     authSign: widget.authSign,
      //   ).future,
      // );
      // logger.i('authCode $authCode');
      // final callbackUri = Uri(
      //   scheme: paipayUrlScheme,
      //   path: AppRoutePathParameter.responseAuthorize.name,
      //   queryParameters: {
      //     AppRouteQueryParameter.appCode.name: widget.appCode,
      //     AppRouteQueryParameter.authState.name: widget.authState,
      //     AppRouteQueryParameter.authCode.name: authCode,
      //     AppRouteQueryParameter.callbackRoute.name: widget.callbackRoute,
      //   },
      // );
      // logger.i('SunPay launch: $callbackUri');
      // launchUrl(callbackUri);
    } catch (e) {
      showErrorToast(e);
    } finally {
      hideLoading();
    }
  }
}
