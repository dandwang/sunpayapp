import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/web.dart';

class WebPage extends ConsumerStatefulWidget {
  final WebInfo webInfo;

  const WebPage(this.webInfo, {super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _WebPageState();
}

class _WebPageState extends ConsumerState<WebPage> {
  @override
  Widget build(BuildContext context) {
    final title = widget.webInfo.title;
    final url = widget.webInfo.url;
    final html = widget.webInfo.html;
    return Scaffold(
      backgroundColor: widget.webInfo.backgroundColor,
      appBar: AppBar(title: Text(title ?? '')),
      body: SafeArea(
        child: InAppWebView(
          initialSettings: InAppWebViewSettings(
              javaScriptEnabled: true, transparentBackground: true),
          initialUrlRequest: url != null ? URLRequest(url: WebUri(url)) : null,
          initialData:
              html != null ? InAppWebViewInitialData(data: html) : null,
        ),
      ),
    );
  }
}
