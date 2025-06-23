import 'dart:io';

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
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Row(
                children: [
                  Image.asset('assets/pai_logo.png'),
                  const SizedBox(width: 8),
                  const Text(
                    'Pai App申请',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const AppDivider(),
              const SizedBox(height: 16),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '获取以下权限',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 6),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '将用于为您提供本应用当前服务',
                  style: TextStyle(
                    color: AppColors.text2,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '• 获取你的账户ID',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
              const SizedBox(height: 8),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '• 获取你的昵称和手机号码',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
              Expanded(
                child: Container(
                  alignment: Alignment.bottomCenter,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text.rich(
                          TextSpan(
                            text: '同意',
                            style: const TextStyle(
                              color: AppColors.text,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                            children: [
                              TextSpan(
                                text: '《用户授权协议》',
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.orange,
                                  fontWeight: FontWeight.w500,
                                ),
                                recognizer:
                                    TapGestureRecognizer()..onTap = () {},
                              ),
                            ],
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.red,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ActionButton(
                          onPressed: () async {
                            await _submit();
                          },
                          text: '同意',
                        ),
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: TextButton(
                          onPressed: () {
                            exit(0);
                          },
                          child: const Text('拒绝'),
                        ),
                      ),
                    ],
                  ),
                ),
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
          AppRouteQueryParameter.callbackRoute.name: widget.callbackRoute,
        },
      );
      logger.i('SunPay launch: $callbackUri');
      await launchUrl(callbackUri);
      exit(0);
    } catch (e) {
      showErrorToast(e);
    } finally {
      hideLoading();
    }
  }
}
