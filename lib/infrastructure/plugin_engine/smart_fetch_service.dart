import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'dart:async';
import 'webview_service.dart';
import 'shield_detector.dart';

/// 智能抓取管理中心 - 协调高性能抓取与复杂绕�?
class SmartFetchService {
  final WebViewService webViewService;

  SmartFetchService(this.webViewService);

  String? get userAgent => webViewService.userAgent;
  Future<String> fetch(
    String url, {
    Map<String, String>? headers,
    String? waitFor,
    List<String>? purgeRules,
    bool allowNavigation = false,
  }) async {
    // 1. 优先尝试 Dio/Http 直接请求
    try {
      final requestHeaders = headers ?? {};
      if (!requestHeaders.containsKey('User-Agent') &&
          webViewService.userAgent != null) {
        requestHeaders['User-Agent'] = webViewService.userAgent!;
      }

      debugPrint('🌐 [Smart-Fetch] HTTP Strategy: $url');
      final response = await http
          .get(Uri.parse(url), headers: requestHeaders)
          .timeout(const Duration(seconds: 15));

      // 2. 使用 ShieldDetector 探测是否由盾牌拦�?
      final isShielded = ShieldDetector.isShielded(response);

      if (!isShielded && response.statusCode == 200) {
        debugPrint('�?[Smart-Fetch] HTTP Direct Success.');
        return response.body;
      }

      debugPrint(
          '🛡�?[Smart-Fetch] Shield/Challenge Detected (${response.statusCode}). Switching to WebView...');
    } catch (e) {
      debugPrint(
          '⚠️ [Smart-Fetch] HTTP Strategy Failed ($e). Switching to WebView...');
    }

    // 3. 兜底方案：使�?WebView 环境执行
    return webViewService.fetchPageContent(
      url,
      purgeRules: purgeRules,
      waitFor: waitFor,
      headers: headers,
      allowNavigation: allowNavigation,
    );
  }
}
