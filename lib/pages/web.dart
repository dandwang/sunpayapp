import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../models/web.dart';

var _appDidLoadWebPageOnce = false;

class WebPage extends ConsumerStatefulWidget {
  final Web web;

  const WebPage(this.web, {super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _WebPageState();
}

class _WebPageState extends ConsumerState<WebPage> {
  final _controller = WebViewController();

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.web.title)),
      body: SafeArea(child: WebViewWidget(controller: _controller)),
    );
  }

  Future<void> _init() async {
    await _controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    if (Uri.tryParse(widget.web.url) case final uri?) {
      if (uri.hasScheme) {
        await _controller.loadRequest(uri);
      } else {
        await _controller.loadFlutterAsset(widget.web.url);
      }
      if (widget.web.backgroundColor case final color?) {
        await _controller.setBackgroundColor(color);
      }
    }
    _controller.setNavigationDelegate(
      NavigationDelegate(
        onPageFinished: (url) {
          // WORKROUND: Web page is not loading correctly in the first time on HuaWei mobile
          // reload it once when page finished
          if (Platform.isAndroid && !_appDidLoadWebPageOnce) {
            _appDidLoadWebPageOnce = true;
            _controller.reload();
          }
        },
      ),
    );
  }
}
