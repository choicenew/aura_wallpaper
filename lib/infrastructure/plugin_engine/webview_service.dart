import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Colors;
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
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

/// Interactive browser for manual challenge bypass.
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
    debugPrint('[WebViewService] $message');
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
      _addLog('Device Agent: $ua');
    } catch (e) {
      _addLog('Failed to get device agent, using default: $e');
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
    if (_webViewController == null) {
      throw Exception('WebView controller is not initialized');
    }

    final completer = Completer<String>();
    const maxAttempts = 180; // 90s timeout
    int attempts = 0;

    _addLog('Loading URL: $url');
    await _webViewController!
        .loadUrl(urlRequest: URLRequest(url: WebUri(url), headers: headers));

    // Use a chained Timer instead of Timer.periodic to prevent overlapping IPC calls
    Timer? pollTimer;
    late final void Function() checkStatus;
    void scheduleNextPoll(Duration delay) {
      pollTimer?.cancel();
      if (!completer.isCompleted) {
        pollTimer = Timer(delay, checkStatus);
      }
    }

    checkStatus = () async {
      if (completer.isCompleted) {
        pollTimer?.cancel();
        return;
      }

      attempts++;
      try {
        // 1. Check Cloudflare challenge via ShieldDetector
        final isCFChallenge = await _webViewController!
            .evaluateJavascript(source: ShieldDetector.cfDetectionScript);

        if (isCFChallenge == true) {
          if (attempts % 5 == 0) {
            _addLog('Cloudflare challenge detected, waiting for bypass...');
          }
          if (attempts < maxAttempts) {
            scheduleNextPoll(const Duration(milliseconds: 1500));
          } else if (!completer.isCompleted) {
            completer
                .completeError(TimeoutException('Cloudflare bypass timed out'));
          }
          return;
        }

        // 2. Check page readiness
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
          _addLog(isReady ? 'Content ready!' : 'Timeout reached.');
        } else {
          // Adaptive next poll interval (1200ms) to reduce CPU usage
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
    };

    // Initial check after 600ms delay
    scheduleNextPoll(const Duration(milliseconds: 600));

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

  /// Returns semicolon-separated cookies for [url] from CookieManager.
  Future<String?> getCookies(String url) async {
    try {
      final cookieManager = CookieManager.instance();
      final cookies = await cookieManager.getCookies(url: WebUri(url));
      if (cookies.isEmpty) return null;
      return cookies.map((c) => "${c.name}=${c.value}").join("; ");
    } catch (e) {
      _addLog('Error getting cookies for $url: $e');
      return null;
    }
  }

  /// Writes Set-Cookie headers intercepted from Dio back to CookieManager.
  Future<void> setCookies(String url, List<String> cookies) async {
    try {
      final uri = WebUri(url);
      for (var cookieStr in cookies) {
        final parts = cookieStr.split(';').map((it) => it.trim()).toList();
        if (parts.isEmpty) continue;

        final firstPart = parts.first.split('=');
        if (firstPart.length < 2) continue;

        final name = firstPart[0];
        final value = firstPart.sublist(1).join('=');

        await setCookie(
          Cookie(name: name, value: value),
          url: uri,
        );
        _addLog('Synced cookie back to system: $name');
      }
    } catch (e) {
      _addLog('Error setting cookies for $url: $e');
    }
  }

  /// Opens an interactive browser for manual challenge bypass.
  Future<bool> solveChallenge(String url) async {
    _addLog('Requesting manual bypass for: $url');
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
