import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

enum WebVariant { fixed, original }

/// Loads the real web checkout in a WebView. On iOS the WebView uses the
/// simulator's own WebKit, so an iOS 15 / 16.0–16.3 simulator reproduces the
/// "Apply coupon does nothing" bug on the Original variant.
class WebCheckoutScreen extends StatefulWidget {
  const WebCheckoutScreen({super.key, required this.baseUrl});
  final String baseUrl;

  @override
  State<WebCheckoutScreen> createState() => _WebCheckoutScreenState();
}

class _WebCheckoutScreenState extends State<WebCheckoutScreen> {
  late final WebViewController _controller;
  WebVariant _variant = WebVariant.fixed;
  String? _loadError;
  bool? _couponJsLoaded;
  String _engine = '';

  String get _url =>
      '${widget.baseUrl}${_variant == WebVariant.fixed ? '/' : '/repro/'}';

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onPageStarted: (_) => setState(() {
          _loadError = null;
          _couponJsLoaded = null;
        }),
        onPageFinished: (_) => _diagnose(),
        onWebResourceError: (e) {
          if (e.isForMainFrame ?? true) {
            setState(() => _loadError = e.description);
          }
        },
      ))
      ..loadRequest(Uri.parse(_url));
  }

  /// coupon.js defines window.formatMoney. If it's missing after load, the
  /// engine failed to parse the file and the coupon button has no handler.
  Future<void> _diagnose() async {
    try {
      final raw = await _controller.runJavaScriptReturningResult(
          'JSON.stringify({ok: typeof window.formatMoney === "function", ua: navigator.userAgent})');
      // iOS returns the string as-is; Android returns it JSON-encoded again.
      dynamic data = jsonDecode(raw.toString());
      if (data is String) data = jsonDecode(data);
      final ua = data['ua'] as String;
      final ios = RegExp(r'OS (\d+)_(\d+)').firstMatch(ua);
      final chrome = RegExp(r'Chrome/(\d+)').firstMatch(ua);
      setState(() {
        _couponJsLoaded = data['ok'] as bool;
        _engine = ios != null
            ? 'WebKit · iOS ${ios[1]}.${ios[2]}'
            : chrome != null
                ? 'Chromium ${chrome[1]} (Android WebView)'
                : ua;
      });
    } catch (_) {
      // Page not ready / not our page; leave diagnostics empty.
    }
  }

  void _switchTo(WebVariant v) {
    setState(() => _variant = v);
    _controller.loadRequest(Uri.parse(_url));
  }

  Widget _banner() {
    final (Color color, String text) = switch ((_loadError, _couponJsLoaded)) {
      (String err, _) => (
          Colors.red.shade100,
          "Can't reach ${widget.baseUrl}. Is `npm start` running?\n$err"
        ),
      (_, null) => (Colors.grey.shade200, 'Loading $_url …'),
      (_, true) => (Colors.green.shade100, 'coupon.js loaded ✓ · $_engine'),
      (_, false) => (
          Colors.orange.shade100,
          'coupon.js FAILED to load ✗ · $_engine\n'
              '"Apply coupon" has no handler on this engine (the reported bug).'
        ),
    };
    return Container(
      key: const Key('web-diagnostics'),
      width: double.infinity,
      color: color,
      padding: const EdgeInsets.all(8),
      child: Text(text, style: const TextStyle(fontSize: 12)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              Expanded(
                child: SegmentedButton<WebVariant>(
                  segments: const [
                    ButtonSegment(value: WebVariant.fixed, label: Text('Fixed')),
                    ButtonSegment(
                        value: WebVariant.original, label: Text('Original (bug)')),
                  ],
                  selected: {_variant},
                  onSelectionChanged: (s) => _switchTo(s.first),
                ),
              ),
              IconButton(
                tooltip: 'Reload',
                icon: const Icon(Icons.refresh),
                onPressed: () => _controller.reload(),
              ),
            ],
          ),
        ),
        _banner(),
        Expanded(child: WebViewWidget(controller: _controller)),
      ],
    );
  }
}
