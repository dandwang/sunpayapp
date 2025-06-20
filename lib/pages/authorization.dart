import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sunpay/utils/overlays.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/apis.dart';
import '../utils/constants.dart';
import '../utils/logger.dart';
import '../utils/routes.dart';

class AuthorizationPage extends ConsumerStatefulWidget {
  final String appCode;
  final String authAppId;
  final String authState;
  final String authSign;
  final String callbackRoute;

  const AuthorizationPage({
    super.key,
    required this.appCode,
    required this.authAppId,
    required this.authState,
    required this.authSign,
    required this.callbackRoute,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _AuthorizationPageState();
}

class _AuthorizationPageState extends ConsumerState<AuthorizationPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('授权')),
      body: SafeArea(
        child: Container(
          alignment: const Alignment(0, -0.2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FilledButton(
                onPressed: () async {
                  try {
                    showLoading();
                    final authCode = await ref.read(
                      apiAuthorizeAppProvider(
                        authAppId: widget.authAppId,
                        authState: widget.authState,
                        authSign: widget.authSign,
                      ).future,
                    );
                    logger.i('authCode $authCode');
                    final callbackUri = Uri(
                      scheme: paipayUrlScheme,
                      path: AppRoutePathParameter.responseAuthorize.name,
                      queryParameters: {
                        AppRouteQueryParameter.appCode.name: widget.appCode,
                        AppRouteQueryParameter.authState.name: widget.authState,
                        AppRouteQueryParameter.authCode.name: authCode,
                        AppRouteQueryParameter.callbackRoute.name:
                            widget.callbackRoute,
                      },
                    );
                    logger.i('SunPay launch: $callbackUri');
                    launchUrl(callbackUri);
                  } catch (e) {
                    showErrorToast(e);
                  } finally {
                    hideLoading();
                  }
                },
                child: const Text('授权'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
