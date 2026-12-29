import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Colors; // 🆕 引入 Colors
import 'shield_detector.dart';

part 'webview_service.g.dart';

@Riverpod(keepAlive: true)
WebViewService webViewService(Ref ref) => WebViewService();

class CookieBrowser extends InAppBrowser {
  final Completer<String> _completer;
  CookieBrowser(this._completer);

  @override
  void onLoadStop(WebUri? url) async {
    if (url == null) return;
    final cookieManager = CookieManager.instance();
    final cookies = await cookieManager.getCookies(url: url);
    final cookieString = cookies.map((c) => "${c.name}=${c.value}").join("; ");
    if (!_completer.isCompleted) {
      _completer.complete(cookieString);
    }
    await close();
  }
}

/// 🆕 专门用于人工过盾交互的浏览器
class ChallengeBrowser extends InAppBrowser {
  final Completer<bool> _completer;
  ChallengeBrowser(this._completer);

  @override
  void onExit() {
    if (!_completer.isCompleted) _completer.complete(true);
    super.onExit();
  }
}

class WebViewService {
  HeadlessInAppWebView? _headlessWebView;
  InAppWebViewController? _webViewController;
  final Completer<void> _initCompleter = Completer<void>();
  String? _userAgent;

  String? get userAgent => _userAgent;

  void _addLog(String message) {
    debugPrint('🌐 [WebViewService] $message');
  }

  Future<void> initialize() async {
    if (_headlessWebView != null) {
      return _initCompleter.future;
    }
    _addLog('Initializing Headless WebView...');

    String ua =
        'Mozilla/5.0 (Linux; Android 14; SM-S928B/DS) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.6099.230 Mobile Safari/537.36';
    try {
      ua = await InAppWebViewController.getDefaultUserAgent();
      _addLog('📱 Device Agent: $ua');
    } catch (e) {
      _addLog('⚠️ Failed to get device agent, using default: $e');
    }
    _userAgent = ua;

    _headlessWebView = HeadlessInAppWebView(
      initialUrlRequest: URLRequest(url: WebUri("about:blank")),
      initialSettings: InAppWebViewSettings(
        javaScriptEnabled: true,
        domStorageEnabled: true,
        databaseEnabled: true,
        useShouldInterceptRequest: false,
        userAgent: ua,
      ),
      onWebViewCreated: (controller) async {
        _webViewController = controller;
        _addLog('Headless WebView created');
        if (!_initCompleter.isCompleted) {
          _initCompleter.complete();
        }
      },
      onConsoleMessage: (controller, consoleMessage) {
        _addLog(
            'JS Console [${consoleMessage.messageLevel}]: ${consoleMessage.message}');
      },
    );

    await _headlessWebView?.run();
    return _initCompleter.future;
  }

  Future<String> fetchPageContent(String url,
      {List<String>? purgeRules,
      String? waitFor,
      Map<String, String>? headers,
      bool allowNavigation = false}) async {
    await _initCompleter.future;
    if (_webViewController == null) throw Exception('WebView控制器未初始�?);

    final completer = Completer<String>();
    const maxAttempts = 180; // 90秒超�?
    int attempts = 0;

    _addLog('🚀 Loading URL: $url');
    await _webViewController!
        .loadUrl(urlRequest: URLRequest(url: WebUri(url), headers: headers));

    // 优化：采用动态链�?Timer 替代无脑 Timer.periodic(500ms)，防高频 IPC 重叠触发打满 CPU
    Timer? pollTimer;
    void scheduleNextPoll(Duration delay) {
      pollTimer?.cancel();
      if (!completer.isCompleted) {
        pollTimer = Timer(delay, () => checkStatus());
      }
    }

    void checkStatus() async {
      if (completer.isCompleted) {
        pollTimer?.cancel();
        return;
      }

      attempts++;
      try {
        // 1. 使用 ShieldDetector 的解耦规则探�?Cloudflare 盾牌
        final isCFChallenge = await _webViewController!
            .evaluateJavascript(source: ShieldDetector.cfDetectionScript);

        if (isCFChallenge == true) {
          if (attempts % 5 == 0) {
            _addLog('🛡�?Cloudflare challenge detected, waiting for bypass...');
          }
          if (attempts < maxAttempts) {
            scheduleNextPoll(const Duration(milliseconds: 1500));
          } else if (!completer.isCompleted) {
            completer.completeError(TimeoutException('Cloudflare bypass timed out'));
          }
          return;
        }

        // 2. 正常状态检�?
        bool isReady = false;
        if (waitFor != null && waitFor.isNotEmpty) {
          final result = await _webViewController!.evaluateJavascript(
              source: "document.querySelector('$waitFor') != null");
          isReady = result == true;
        } else {
          final result = await _webViewController!
              .evaluateJavascript(source: "document.readyState === 'complete'");
          isReady = result == true;
        }

        if (isReady || attempts >= maxAttempts) {
          pollTimer?.cancel();
          final html = await _webViewController!
              .evaluateJavascript(source: "document.documentElement.outerHTML");
          if (!completer.isCompleted) {
            completer.complete(html?.toString() ?? "");
          }
          _addLog(isReady ? '�?Content ready!' : '⚠️ Timeout reached.');
        } else {
          // 动态智能调节下一次检测间�?(1200ms)，大幅释�?CPU 资源
          scheduleNextPoll(const Duration(milliseconds: 1200));
        }
      } catch (e) {
        if (attempts >= maxAttempts && !completer.isCompleted) {
          pollTimer?.cancel();
          completer.completeError(e);
        } else {
          scheduleNextPoll(const Duration(milliseconds: 1500));
        }
      }
    }

    // 首次检测延�?600ms 启动
    scheduleNextPoll(const Duration(milliseconds: 600));
        }
      }
    });

    return completer.future;
  }

  Future<String> openAndGetCookies(String url, {String? userAgent}) async {
    final completer = Completer<String>();
    final cookieBrowser = CookieBrowser(completer);
    await cookieBrowser.openUrlRequest(
      urlRequest: URLRequest(url: WebUri(url)),
      settings: InAppBrowserClassSettings(
        browserSettings: InAppBrowserSettings(hideUrlBar: false),
        webViewSettings: InAppWebViewSettings(
          userAgent: userAgent ?? _userAgent,
          javaScriptEnabled: true,
          domStorageEnabled: true,
        ),
      ),
    );
    return completer.future;
  }

  Future<void> setCookie(Cookie cookie, {WebUri? url}) async {
    final cookieManager = CookieManager.instance();
    // 如果未提�?URL，则尝试根据 domain 构造一�?WebUri 用于 CookieManager 存储
    final effectiveUrl = url ??
        WebUri(
            "https://${cookie.domain?.replaceAll(RegExp(r'^\.'), '') ?? 'localhost'}${cookie.path ?? '/'}");

    await cookieManager.setCookie(
      url: effectiveUrl,
      name: cookie.name,
      value: cookie.value.toString(),
      domain: cookie.domain,
      path: cookie.path ?? "/",
      expiresDate: cookie.expiresDate,
      isSecure: cookie.isSecure,
      isHttpOnly: cookie.isHttpOnly,
      sameSite: cookie.sameSite,
    );
  }

  // --- CookieDelegate Implementation Assistants ---

  /// 从系�?CookieManager 获取指定 URL 的分号分�?Cookie 字符�?
  Future<String?> getCookies(String url) async {
    try {
      final cookieManager = CookieManager.instance();
      final cookies = await cookieManager.getCookies(url: WebUri(url));
      if (cookies.isEmpty) return null;
      return cookies.map((c) => "${c.name}=${c.value}").join("; ");
    } catch (e) {
      _addLog('�?Error getting cookies for $url: $e');
      return null;
    }
  }

  /// �?Dio 拦截到的 Set-Cookie 列表写回系统 CookieManager
  Future<void> setCookies(String url, List<String> cookies) async {
    try {
      final uri = WebUri(url);
      for (var cookieStr in cookies) {
        // 解析 Set-Cookie 头部 (简单解析，主要用于同步核心 token)
        final parts = cookieStr.split(';').map((it) => it.trim()).toList();
        if (parts.isEmpty) continue;

        final firstPart = parts.first.split('=');
        if (firstPart.length < 2) continue;

        final name = firstPart[0];
        final value = firstPart.sublist(1).join('=');

        // 构建基本�?Cookie 对象并存入系�?
        await setCookie(
          Cookie(name: name, value: value),
          url: uri,
        );
        _addLog('📥 Synced cookie back to system: $name');
      }
    } catch (e) {
      _addLog('�?Error setting cookies for $url: $e');
    }
  }

  /// 弹出人工过盾界面
  Future<bool> solveChallenge(String url) async {
    _addLog('🛡�?Requesting manual bypass for: $url');
    final completer = Completer<bool>();
    final browser = ChallengeBrowser(completer);
    await browser.openUrlRequest(
      urlRequest: URLRequest(url: WebUri(url)),
      settings: InAppBrowserClassSettings(
        browserSettings: InAppBrowserSettings(
          hideUrlBar: false,
          toolbarTopBackgroundColor: Colors.black87,
        ),
        webViewSettings: InAppWebViewSettings(
          userAgent: _userAgent,
          javaScriptEnabled: true,
          domStorageEnabled: true,
        ),
      ),
    );
    return completer.future;
  }

  void dispose() {
    _headlessWebView?.dispose();
    _headlessWebView = null;
  }
}
