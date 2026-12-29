import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:aura_wallpaper/infrastructure/plugin_engine/webview_service.dart';

class AuthorProfilePage extends ConsumerStatefulWidget {
  final String authorName;
  final String url;

  const AuthorProfilePage({
    super.key,
    required this.authorName,
    required this.url,
  });

  @override
  ConsumerState<AuthorProfilePage> createState() => _AuthorProfilePageState();
}

class _AuthorProfilePageState extends ConsumerState<AuthorProfilePage> {
  InAppWebViewController? _controller;
  double _progress = 0;

  @override
  Widget build(BuildContext context) {
    // Get shared User-Agent from WebViewService
    final userAgent = ref.read(webViewServiceProvider).userAgent;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.authorName),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _controller?.reload(),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: Stack(
        children: [
          InAppWebView(
              initialUrlRequest: URLRequest(url: WebUri(widget.url)),
              initialSettings: InAppWebViewSettings(
                userAgent: userAgent ??
                    'Mozilla/5.0 (Linux; Android 14; SM-S928B/DS) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.6099.230 Mobile Safari/537.36',
                javaScriptEnabled: true,
                domStorageEnabled: true,
                useShouldInterceptRequest: true, // Allow interception if needed
              ),
              onWebViewCreated: (controller) {
                _controller = controller;
              },
              onProgressChanged: (controller, progress) {
                setState(() {
                  _progress = progress / 100;
                });
              },
              shouldInterceptRequest: (controller, request) async {
                // We might want to use the shared interceptor logic here if bypassing
                // Cloudflare or similar is needed, but for a profile view,
                // standard webview behavior is usually sufficient.
                // However, if we need to share cookies, InAppWebView handles that
                // via CookieManager globally if domain matches.
                return null;
              }),
          if (_progress < 1.0)
            LinearProgressIndicator(value: _progress, color: Colors.blue),
        ],
      ),
    );
  }
}
