import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/widgets/async_view.dart';

/// Страница сайта во встроенном WebView (политика, оферта).
class WebPageScreen extends StatefulWidget {
  const WebPageScreen({super.key, required this.title, required this.path});
  final String title;
  final String path;

  @override
  State<WebPageScreen> createState() => _WebPageScreenState();
}

class _WebPageScreenState extends State<WebPageScreen> {
  late final WebViewController _c;
  bool _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _c = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(KColors.bg)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) => setState(() => _loading = false),
          onWebResourceError: (e) {
            if (e.isForMainFrame ?? true) setState(() => _error = e);
          },
        ),
      )
      ..loadRequest(Uri.parse('${Endpoints.baseUrl}${widget.path}'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: _error != null
          ? ErrorView(
              error: _error!,
              onRetry: () {
                setState(() {
                  _error = null;
                  _loading = true;
                });
                _c.reload();
              },
            )
          : Stack(
              children: [
                WebViewWidget(controller: _c),
                if (_loading) const LinearProgressIndicator(minHeight: 2),
              ],
            ),
    );
  }
}
