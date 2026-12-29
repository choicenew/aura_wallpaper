import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'dart:convert';
import '../../domain/entities/plugin.dart';
import 'package:aura_wallpaper/infrastructure/plugin_engine/webview_service.dart';

class WebLoginScreen extends ConsumerStatefulWidget {
  final PluginEntity plugin;
  final String? initialUrl;
  const WebLoginScreen({super.key, required this.plugin, this.initialUrl});

  @override
  ConsumerState<WebLoginScreen> createState() => _WebLoginScreenState();
}

class _WebLoginScreenState extends ConsumerState<WebLoginScreen> {
  late final TextEditingController _urlController;
  InAppWebViewController? _webViewController;
  PullToRefreshController? _pullToRefreshController;
  double _progress = 0;
  bool _canGoBack = false;
  bool _canGoForward = false;
  String? _userAgent;
  Map<String, String>? _headers;
  Map<String, dynamic>? _interceptionRule;

  bool _isClosing = false; // [FIX] Prevent race conditions

  @override
  void initState() {
    super.initState();

    // Extract URL, user-agent, and headers from plugin config
    String? defaultUrl;
    if (widget.plugin.configJson != null) {
      try {
        final config = jsonDecode(widget.plugin.configJson!);
        defaultUrl = config['base_url'] ??
            config['website'] ??
            config['url'] ??
            config['login_url'];

        // Extract user-agent
        if (config['headers'] != null && config['headers'] is Map) {
          final configHeaders = config['headers'] as Map;
          _headers = configHeaders
              .map((key, value) => MapEntry(key.toString(), value.toString()));
          _userAgent = _headers!['user-agent'] ?? _headers!['User-Agent'];
        }
        if (_userAgent == null && config['user_agent'] != null) {
          _userAgent = config['user_agent'].toString();
        }

        // Extract Interception Rule
        if (config['auth_interception'] != null) {
          _interceptionRule = config['auth_interception'];
        }
      } catch (e) {
        print('[_WebLoginScreen] Error parsing config: $e');
      }
    }

    // Fallback user-agent
    _userAgent ??=
        'Mozilla/5.0 (Linux; Android 11; Pixel 5) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/90.0.4430.91 Mobile Safari/537.36';

    _urlController = TextEditingController(
      text: widget.initialUrl ?? defaultUrl ?? 'https://www.google.com',
    );
    _pullToRefreshController = PullToRefreshController(
      onRefresh: () async {
        if (_isClosing || !mounted) return;
        _webViewController?.reload();
      },
    );
  }

  @override
  void dispose() {
    _isClosing = true;
    _urlController.dispose();
    super.dispose();
  }

  /// [HELPER] Generic Interception Logic
  /// Returns true if intercepted and action taken.
  bool _attemptInterception(WebUri? url) {
    if (url == null || _interceptionRule == null) return false;

    final scheme = _interceptionRule!['scheme'];
    // Match Scheme (e.g. pixiv:// or myapp://)
    if (scheme != null && url.scheme == scheme) {
      final pattern = _interceptionRule!['pattern'];
      final targetGroup = _interceptionRule!['target'] ?? 1;

      if (pattern != null) {
        try {
          final regExp = RegExp(pattern.toString());
          final match = regExp.firstMatch(url.toString());
          if (match != null && match.groupCount >= targetGroup) {
            final capturedValue = match.group(targetGroup);
            if (capturedValue != null) {
              print(
                  '[_WebLoginScreen] üéØ Intercepted ${url.scheme}: $capturedValue');
              if (mounted && !_isClosing) {
                _isClosing = true; // [FIX] Locking
                Navigator.of(context).pop({
                  'value': capturedValue,
                  'key': _interceptionRule!['target_key']
                });
              }
              return true;
            }
          }
        } catch (e) {
          print('[_WebLoginScreen] ‚ù?Interception Regex Error: $e');
        }
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _urlController,
          decoration: const InputDecoration(
            hintText: 'Enter URL to login...',
            border: InputBorder.none,
          ),
          style:
              TextStyle(color: Theme.of(context).textTheme.titleLarge?.color),
          onSubmitted: (val) {
            if (val.isNotEmpty && !_isClosing) {
              _webViewController?.loadUrl(
                  urlRequest: URLRequest(url: WebUri(val)));
            }
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: (_canGoBack && !_isClosing)
                ? () => _webViewController?.goBack()
                : null,
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward),
            onPressed: (_canGoForward && !_isClosing)
                ? () => _webViewController?.goForward()
                : null,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              if (!_isClosing) _webViewController?.reload();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (_progress < 1.0 && _progress > 0)
            LinearProgressIndicator(value: _progress),
          Expanded(
            child: InAppWebView(
              initialUrlRequest: URLRequest(url: WebUri(_urlController.text)),
              initialSettings: InAppWebViewSettings(
                javaScriptEnabled: true,
                domStorageEnabled: true,
                databaseEnabled: true,
                useShouldInterceptRequest: true,
                userAgent: _userAgent,
              ),
              pullToRefreshController: _pullToRefreshController,
              onWebViewCreated: (controller) {
                _webViewController = controller;
              },
              onLoadStart: (controller, url) {
                if (mounted && url != null && !_isClosing) {
                  _attemptInterception(url); // Check on Start
                  if (!_isClosing) {
                    setState(() {
                      _urlController.text = url.toString();
                      _progress = 0;
                    });
                  }
                }
              },
              onProgressChanged: (controller, progress) {
                // [FIX] Strict Check: Do NOT touch controller if closing
                if (_isClosing || !mounted) return;

                if (progress == 100) {
                  _pullToRefreshController?.endRefreshing();
                }
                setState(() {
                  _progress = progress / 100;
                });
              },
              onLoadStop: (controller, url) async {
                if (mounted && !_isClosing) {
                  _pullToRefreshController?.endRefreshing();
                  if (url != null) {
                    if (_attemptInterception(url)) return; // Check on Stop

                    if (!_isClosing && mounted) {
                      setState(() {
                        _urlController.text = url.toString();
                      });

                      // üî• CRITICAL: Share cookies with PluginWebViewService!
                      try {
                        final cookieManager = CookieManager.instance();
                        final cookies =
                            await cookieManager.getCookies(url: url);
                        if (_isClosing) return; // fast exit

                        print(
                            '[_WebLoginScreen] üç™ Got ${cookies.length} cookies from $url');

                        // Get WebViewService and share cookies
                        final webViewService = ref.read(webViewServiceProvider);
                        for (final cookie in cookies) {
                          await webViewService.setCookie(cookie, url: url);
                          print(
                              '[_WebLoginScreen] üç™ Shared cookie: ${cookie.name}');
                        }
                        print(
                            '[_WebLoginScreen] ‚ú?All cookies shared with WebViewService');
                      } catch (e) {
                        print('[_WebLoginScreen] ‚ù?Cookie sharing failed: $e');
                      }
                    }
                  }

                  // Safe check for back/forward support
                  if (!mounted || _isClosing) return;
                  try {
                    final canGoBack =
                        await _webViewController?.canGoBack() ?? false;
                    final canGoForward =
                        await _webViewController?.canGoForward() ?? false;

                    if (mounted && !_isClosing) {
                      setState(() {
                        _canGoBack = canGoBack;
                        _canGoForward = canGoForward;
                      });
                    }
                  } catch (e) {
                    // Ignore if controller is disposed
                  }
                }
              },
              shouldOverrideUrlLoading: (controller, navigationAction) async {
                final uri = navigationAction.request.url;
                if (uri != null && _attemptInterception(uri)) {
                  return NavigationActionPolicy.CANCEL;
                }
                return NavigationActionPolicy.ALLOW;
              },
              onReceivedError: (controller, request, error) async {
                // Check on Error (Fallback)
                _attemptInterception(request.url);
              },
              onUpdateVisitedHistory: (controller, url, androidIsReload) async {
                if (mounted) {
                  try {
                    final canGoBack =
                        await _webViewController?.canGoBack() ?? false;
                    final canGoForward =
                        await _webViewController?.canGoForward() ?? false;
                    setState(() {
                      _canGoBack = canGoBack;
                      _canGoForward = canGoForward;
                      if (url != null) {
                        _urlController.text = url.toString();
                        _attemptInterception(url); // Check History Update
                      }
                    });
                  } catch (e) {
                    // Ignore
                  }
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
