import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class ErpWebViewScreen extends StatefulWidget {
  const ErpWebViewScreen({super.key});

  @override
  State<ErpWebViewScreen> createState() => _ErpWebViewScreenState();
}

class _ErpWebViewScreenState extends State<ErpWebViewScreen> {
  late final WebViewController controller;

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(
        Uri.parse("https://vip-erp.anmka.com"),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: WebViewWidget(
          controller: controller,
        ),
      ),
    );
  }
}
