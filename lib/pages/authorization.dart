import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../i18n/strings.g.dart';
import '../models/web.dart';
import '../providers/apis.dart';
import '../providers/locale.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';
import '../utils/logger.dart';
import '../utils/overlays.dart';
import '../utils/routes.dart';
import '../widgets/buttons.dart';
import '../widgets/tiles.dart';

class AuthorizationPage extends ConsumerStatefulWidget {
  final String appCode;
  final String authAppId;
  final String authState;
  final String authSign;

  const AuthorizationPage({
    super.key,
    required this.appCode,
    required this.authAppId,
    required this.authState,
    required this.authSign,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _AuthorizationPageState();
}

class _AuthorizationPageState extends ConsumerState<AuthorizationPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('$appName ${t.common.authorize}')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Row(
                children: [
                  Image.asset('assets/pai_logo.png'),
                  const SizedBox(width: 8),
                  Text(
                    t.common.xxxApplyFor(xxx: paipayAppName),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const AppDivider(),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  t.authorization.requirePermissions,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  t.authorization.purpose,
                  style: const TextStyle(
                    color: AppColors.text2,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '• ${t.authorization.requireAccount}',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '• ${t.authorization.requireMobile}',
                  style: const TextStyle(fontWeight: FontWeight.w500),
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
                            text: t.common.agree,
                            style: const TextStyle(
                              color: AppColors.text,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                            children: [
                              TextSpan(
                                text: t.authorization.agreement,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.orange,
                                  fontWeight: FontWeight.w500,
                                ),
                                recognizer:
                                    TapGestureRecognizer()
                                      ..onTap = () {
                                        final lang =
                                            LocaleSettings
                                                .currentLocale
                                                .languageRegionCode;
                                        final url =
                                            '$h5DocBaseURL/setting/doc?type=2&lang=$lang';
                                        context.pushNamed(
                                          AppRoute.web.name,
                                          extra: WebInfo(
                                            title:
                                                context
                                                    .t
                                                    .authorization
                                                    .agreement,
                                            url: url,
                                          ),
                                        );
                                      },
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
                          margin: EdgeInsets.zero,
                          onPressed: () async {
                            await _submit();
                          },
                          text: t.common.agree,
                        ),
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: TextButton(
                          onPressed: () {
                            context.goNamed(AppRoute.home.name);
                            launchUrl(
                              Uri(
                                scheme: paipayUrlScheme,
                                path: AppRoutePathParameter.open.name,
                              ),
                            );
                          },
                          child: Text(t.common.reject),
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
      final callbackUri = Uri(
        scheme: paipayUrlScheme,
        path: AppRoutePathParameter.responseAuthorize.name,
        queryParameters: {
          AppRouteQueryParameter.appCode.name: widget.appCode,
          AppRouteQueryParameter.authState.name: widget.authState,
          AppRouteQueryParameter.authCode.name: authCode,
        },
      );
      logger.i('LantonApp launch: $callbackUri');
      context.goNamed(AppRoute.home.name);
      await launchUrl(callbackUri);
    } catch (e) {
      showErrorToast(e);
    } finally {
      hideLoading();
    }
  }
}
