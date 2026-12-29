import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import '../../domain/entities/plugin.dart';

/// Simple WebView page for testing plugins and completing Cloudflare challenges
/// User can manually navigate and complete any challenges, then the session will be shared
class PluginTestWebViewPage extends StatefulWidget {
  final PluginEntity plugin;
  final String? initialUrl;

  const PluginTestWebViewPage({
    super.key,
    required this.plugin,
    this.initialUrl,
  });

  @override
  State<PluginTestWebViewPage> createState() => _PluginTestWebViewPageState();
}

class _PluginTestWebViewPageState extends State<PluginTestWebViewPage> {
  InAppWebViewController? _webViewController;
  PullToRefreshController? _pullToRefreshController;
  double _progress = 0;
  bool _canGoBack = false;
  bool _canGoForward = false;
  final _urlController = TextEditingController();
  Map<String, String> _headers = {};
  String? _userAgent;

  @override
  void initState() {
    super.initState();
    _pullToRefreshController = PullToRefreshController(
      onRefresh: () async {
        _webViewController?.reload();
      },
    );

    // Extract URL and headers from plugin config
    final config = _extractPluginConfig();
    _urlController.text = widget.initialUrl ?? config['url'] ?? 'about:blank';
    _headers = config['headers'] ?? {};
    _userAgent = config['userAgent'];
  }

  Map<String, dynamic> _extractPluginConfig() {
    String? url;
    Map<String, String> headers = {};
    String? userAgent;

    try {
      if (widget.plugin.configJson != null) {
        final config = jsonDecode(widget.plugin.configJson!);

        // Extract URL
        url = config['base_url'] ??
            config['website'] ??
            config['url'] ??
            config['login_url'];

        // Extract headers if present
        if (config['headers'] != null && config['headers'] is Map) {
          final configHeaders = config['headers'] as Map;
          headers = configHeaders
              .map((key, value) => MapEntry(key.toString(), value.toString()));
        }

        // Extract user-agent
        if (config['user_agent'] != null) {
          userAgent = config['user_agent'].toString();
        } else if (headers.containsKey('User-Agent')) {
          userAgent = headers['User-Agent'];
        }
      }
    } catch (e) {
      print('[PluginTestWebView] Error extracting config: $e');
    }

    return {
      'url': url,
      'headers': headers,
      'userAgent': userAgent,
    };
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  void _loadUrlFromInput() {
    final urlText = _urlController.text.trim();
    if (urlText.isNotEmpty) {
      final uri = Uri.tryParse(urlText);
      if (uri != null) {
        final finalUrl = (uri.scheme.isEmpty) ? 'https://$urlText' : urlText;
        _webViewController?.loadUrl(
            urlRequest: URLRequest(url: WebUri(finalUrl)));
      }
    }
  }

  Future<void> _syncCookies() async {
    try {
      final currentUrl = await _webViewController?.getUrl();
      if (currentUrl == null) {
        print('[PluginTestWebView] No current URL');
        return;
      }

      final cookieManager = CookieManager.instance();
      final cookies = await cookieManager.getCookies(url: currentUrl);
      print(
          '[PluginTestWebView] 🔄 Syncing ${cookies.length} cookies for ${currentUrl.host}');

      // 重新设置cookies确保它们被全局存储
      for (final cookie in cookies) {
        await cookieManager.setCookie(
          url: currentUrl,
          name: cookie.name,
          value: cookie.value,
          domain: cookie.domain,
          path: cookie.path ?? '/',
          expiresDate: cookie.expiresDate,
          isSecure: cookie.isSecure,
          isHttpOnly: cookie.isHttpOnly,
          sameSite: cookie.sameSite,
        );
        print(
            '[PluginTestWebView]   - ${cookie.name}: ${cookie.value.substring(0, (
              20,
              cookie.value.length
            ))}...');
      }
      print('[PluginTestWebView] �?Cookies synced successfully');
    } catch (e) {
      print('[PluginTestWebView] �?Failed to sync cookies: $e');
      rethrow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Test: ${widget.plugin.name}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _canGoBack ? () => _webViewController?.goBack() : null,
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward),
            onPressed:
                _canGoForward ? () => _webViewController?.goForward() : null,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _webViewController?.reload();
            },
          ),
          IconButton(
            icon: const Icon(Icons.sync),
            tooltip: '同步Cookies',
            onPressed: () async {
              await _syncCookies();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('�?Cookies已同�?)),
                );
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (_progress < 1.0 && _progress > 0)
              LinearProgressIndicator(value: _progress),
            _buildUrlBar(),
            Expanded(child: _buildWebView()),
          ],
        ),
      ),
    );
  }

  Widget _buildUrlBar() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: TextField(
        controller: _urlController,
        decoration: InputDecoration(
          hintText: 'Enter URL and press enter',
          border: const OutlineInputBorder(),
          suffixIcon: IconButton(
            icon: const Icon(Icons.arrow_forward),
            onPressed: _loadUrlFromInput,
          ),
        ),
        onSubmitted: (_) => _loadUrlFromInput(),
        keyboardType: TextInputType.url,
      ),
    );
  }

  Widget _buildWebView() {
    return InAppWebView(
      initialUrlRequest: URLRequest(
        url: WebUri(_urlController.text),
        headers: _headers.isNotEmpty ? _headers : null,
      ),
      initialSettings: InAppWebViewSettings(
        javaScriptEnabled: true,
        domStorageEnabled: true,
        databaseEnabled: true,
        mediaPlaybackRequiresUserGesture: false,
        useShouldInterceptRequest: true,
        userAgent: _userAgent ??
            'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
      ),
      pullToRefreshController: _pullToRefreshController,
      onWebViewCreated: (controller) {
        _webViewController = controller;
      },
      onLoadStart: (controller, url) {
        if (mounted && url != null) {
          setState(() {
            _urlController.text = url.toString();
            _progress = 0;
          });
        }
      },
      onLoadStop: (controller, url) async {
        if (mounted) {
          _pullToRefreshController?.endRefreshing();
          if (url != null) {
            setState(() {
              _urlController.text = url.toString();
            });

            // 🔥 关键：同步cookies到CookieManager，确保与HeadlessWebView共享
            try {
              final cookieManager = CookieManager.instance();
              final cookies = await cookieManager.getCookies(url: url);
              print(
                  '[PluginTestWebView] Syncing ${cookies.length} cookies for ${url.host}');

              // 重新设置cookies确保它们被全局存储
              for (final cookie in cookies) {
                await cookieManager.setCookie(
                  url: url,
                  name: cookie.name,
                  value: cookie.value,
                  domain: cookie.domain,
                  path: cookie.path ?? '/',
                  expiresDate: cookie.expiresDate,
                  isSecure: cookie.isSecure,
                  isHttpOnly: cookie.isHttpOnly,
                  sameSite: cookie.sameSite,
                );
              }
              print('[PluginTestWebView] �?Cookies synced successfully');
            } catch (e) {
              print('[PluginTestWebView] �?Failed to sync cookies: $e');
            }
          }
          final canGoBack = await _webViewController?.canGoBack() ?? false;
          final canGoForward =
              await _webViewController?.canGoForward() ?? false;
          setState(() {
            _canGoBack = canGoBack;
            _canGoForward = canGoForward;
          });
        }
      },
      onReceivedError: (controller, request, error) {
        if (mounted) {
          _pullToRefreshController?.endRefreshing();
        }
      },
      onProgressChanged: (controller, progress) {
        if (progress == 100) {
          _pullToRefreshController?.endRefreshing();
        }
        if (mounted) {
          setState(() {
            _progress = progress / 100;
          });
        }
      },
      onUpdateVisitedHistory: (controller, url, androidIsReload) async {
        if (mounted) {
          final canGoBack = await _webViewController?.canGoBack() ?? false;
          final canGoForward =
              await _webViewController?.canGoForward() ?? false;
          setState(() {
            _canGoBack = canGoBack;
            _canGoForward = canGoForward;
            if (url != null) {
              _urlController.text = url.toString();
            }
          });
        }
      },
    );
  }
}
