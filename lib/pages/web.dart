import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../models/web.dart';

class WebPage extends StatelessWidget {
  final Web web;

  const WebPage(this.web, {super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(web.title)),
      body: SafeArea(
        child: InAppWebView(
          initialUrlRequest: URLRequest(
            url: WebUri(web.url,)
          ),
          initialSettings: InAppWebViewSettings(
            javaScriptEnabled: true
          ),
        )
      ),
    );
  }
}
