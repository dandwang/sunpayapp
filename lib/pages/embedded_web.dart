import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher_string.dart';

import '../i18n/strings.g.dart';
import '../models/order.dart';
import '../models/payment.dart';
import '../providers/apis.dart';
import '../providers/locale.dart';
import '../providers/pay_crypto.dart';
import '../providers/simples.dart';
import '../providers/utils.dart';
import '../utils/overlays.dart';
import '../widgets/views.dart';
import 'payment_process.dart';
import 'pin_code_verify.dart';

const _jsBridge = 'PaiBridge';

class EmbeddedWebPage extends ConsumerStatefulWidget {
  const EmbeddedWebPage({super.key, required this.url});
  final String url;

  @override
  ConsumerState<ConsumerStatefulWidget> createState() {
    return _EmbeddedWebPageState();
  }
}

class _EmbeddedWebPageState extends ConsumerState<EmbeddedWebPage>
    with WidgetsBindingObserver {
  bool _loading = true;
  String? _loadError;
  InAppWebViewController? _webViewController;

  @override
  initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    ref.listenManual(shouldReloadWebViewProvider, (_, shouldReload) {
      if (shouldReload) {
        ref.read(utilsProvider.notifier).reloadWebView(_webViewController);
        ref.read(shouldReloadWebViewProvider.notifier).set(false);
      }
    });
  }

  @override
  didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(shouldReloadWebViewProvider.notifier).set(true);
    }
  }

  void onBack() async {
    context.pop();
  }

  void reload() {
    /// why use `loadUrl` on iOS, refer to [https://inappwebview.dev/docs/webview/pull-to-refresh-controller]
    ///
    /// ignore local and remote cache.
    _webViewController?.loadUrl(
      urlRequest: URLRequest(
        url: WebUri(widget.url),
        cachePolicy: URLRequestCachePolicy.fromValue(4),
      ),
    );
    if (mounted) {
      setState(() {
        _loading = true;
        _loadError = null;
      });
    }
  }

  void onLoadStart(String? url) {
    debugPrint('--------> load start: $url');
  }

  void onLoadEnd(String? url) {
    debugPrint('--------> load end: $url');
  }

  void onLoading(int progress) {
    debugPrint('--------> $progress');
    if (progress == 100 && mounted) {
      setState(() {
        _loading = false;
      });
    }
  }

  void onLoadFailed(
    String error,
    WebResourceRequest request, {
    bool isHttp = true,
  }) {
    if (isHttp) {
      debugPrint('--------> load http error:$request $error');
    } else {
      debugPrint('--------> load error:$request $error');
    }
  }

  void injectHandlers() {
    _webViewController?.addJavaScriptHandler(
      handlerName: _jsBridge,
      callback: (message) async {
        final args = jsonDecode(message[0]);
        final method = args['method'];
        final params = args['params'];
        debugPrint('💡💡💡 js call: $method $params');
        switch (method) {
          case 'pay':
            try {
              final result = await _onPay(params['orderNo']);
              debugPrint('💡💡💡 result: $result');
              return result;
            } catch (e) {
              debugPrint('💡💡💡 error: $e');
              return null;
            }
          case 'language':
            final lang = LocaleSettings.currentLocale.languageRegionCode;
            return lang.replaceAll('-', '_');
          case 'loading':
            final show = params['show'];
            if (show) {
              showLoading();
            } else {
              hideLoading();
            }
          case 'close':
            context.pop();
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final webview = InAppWebView(
      gestureRecognizers: {Factory(() => EagerGestureRecognizer())},
      initialSettings: InAppWebViewSettings(
        javaScriptEnabled: true,
        isInspectable: kDebugMode,
        transparentBackground: true,
        allowsBackForwardNavigationGestures: false,
      ),
      initialUrlRequest: URLRequest(url: WebUri(widget.url)),
      onWebViewCreated: (controller) {
        _webViewController = controller;
        injectHandlers();
      },
      shouldOverrideUrlLoading: (controller, navigationAction) async {
        final uri = navigationAction.request.url;
        // Check if the URL scheme is 'tel', 'mailto', or 'sms'
        if (uri?.scheme == 'tel' ||
            uri?.scheme == 'mailto' ||
            uri?.scheme == 'sms') {
          // Launch the URL using the native application
          if (await canLaunchUrlString(uri.toString())) {
            await launchUrlString(uri.toString());
            // Cancel the InAppWebView navigation
            return NavigationActionPolicy.CANCEL;
          } else {
            // Handle cases where the link can't be launched (e.g., no phone app on the device)
            return NavigationActionPolicy.CANCEL;
          }
        }
        // For all other URLs, allow the navigation
        return NavigationActionPolicy.ALLOW;
      },
      onProgressChanged: (context, progress) {
        onLoading(progress);
      },
      onLoadStart: (controller, url) {
        onLoadStart(url?.uriValue.toString());
      },
      onLoadStop: (controller, url) {
        onLoadEnd(url?.toString());
      },
      onReceivedHttpError: (controller, request, errorResponse) {
        onLoadFailed(t.error.common.network, request);
      },
      onReceivedError: (controller, request, error) {
        onLoadFailed(error.description, request, isHttp: false);
      },
    );

    final extraView = switch (_loading) {
      true => const Center(child: CupertinoActivityIndicator()),
      _ => switch (_loadError) {
        != null => ErrorView(error: _loadError!, onPressed: reload),
        _ => null,
      },
    };

    return Scaffold(
      body: SafeArea(
        child: Stack(children: [webview, if (extraView != null) extraView]),
      ),
    );
  }

  Future<bool?> _onPay(String orderId) async {
    try {
      debugPrint('--------> onPay');
      showLoading();
      // attach order
      final order = await ref.read(
        apiConfirmExternalOrderProvider(orderId: orderId).future,
      );
      hideLoading();
      final pinCode = await showPinCodeVerify(ref);
      debugPrint('--------> pinCode $pinCode');
      if (pinCode == null) return null;
      if (!mounted) return null;
      ref.read(shouldReloadWebViewProvider.notifier).set(true);
      debugPrint('--------> payment start');
      await showPaymentProcess(
        context: context,
        accountId: order.appName,
        asyncPayment: () async {
          try {
            // create order
            final order = await ref.read(
              apiConfirmExternalOrderProvider(orderId: orderId).future,
            );
            // sign order
            final signature = await ref
                .read(payCryptoInstanceProvider.notifier)
                .sign(order.clientSign);
            // pay order
            await ref.read(
              apiPayExternalOrderProvider(
                orderId: orderId,
                symbol: order.symbol,
                amount: order.amount,
                bizType: order.bizType,
                password: pinCode,
                clientSign: signature,
              ).future,
            );
            // payment succeeded
            return EmbeddedWebPaymentResult(
              orderId: orderId,
              status: PaymentStatus.succeed,
              symbol: order.symbol,
              amount: order.amount,
            );
          } catch (e) {
            showErrorToast(e);
            return EmbeddedWebPaymentResult(
              orderId: orderId,
              status: PaymentStatus.failed,
              symbol: order.symbol,
              amount: order.amount,
            );
          }
        },
      );
      debugPrint('--------> payment end');
      return true;
    } catch (e) {
      showErrorToast(e);
      return null;
    } finally {
      hideLoading();
    }
  }
}
