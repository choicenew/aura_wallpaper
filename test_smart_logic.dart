// 模拟测试脚本：验证智能分流逻辑
import 'dart:async';

// 模拟响应结果
class MockResponse {
  final int statusCode;
  final String body;
  MockResponse(this.statusCode, this.body);
}

// 模拟 WebView Service
class MockWebViewService {
  String get userAgent => "Mozilla/5.0... (Mock UA)";

  Future<String> fetchPageContent(String url, {String? waitFor}) async {
    print('  [WebView] 🖥�?Starting Headless WebView for: $url');
    await Future.delayed(const Duration(seconds: 2));
    print('  [WebView] 🛡�?CF Challenge detected! Waiting...');
    await Future.delayed(const Duration(seconds: 2));
    return "<html><body><div id='real-content'>Rendered Data</div></body></html>";
  }
}

// 模拟 Smart Fetcher 逻辑
class SmartFetcher {
  final MockWebViewService _service;
  SmartFetcher(this._service);

  Future<String> fetch(String url) async {
    print('--- Starting Fetch for: $url ---');

    // 1. 模拟 HTTP 请求
    try {
      print('🌐 [Smart-Fetch] Attempting HTTP Direct...');

      // 模拟行为：如果访�?deviantart，返�?403 (挑战�?
      MockResponse response;
      if (url.contains("deviantart")) {
        response =
            MockResponse(403, "<html><title>Just a moment...</title></html>");
      } else {
        response = MockResponse(200, "Normal HTML Content");
      }

      bool isChallenge =
          response.statusCode == 403 || response.body.contains('Just a moment');

      if (!isChallenge) {
        print('�?[Smart-Fetch] HTTP Success.');
        return response.body;
      }

      print(
          '🛡�?[Smart-Fetch] Challenge Detected (${response.statusCode}). Falling back to WebView...');
    } catch (e) {
      print('⚠️ [Smart-Fetch] HTTP Failed. Falling back to WebView...');
    }

    // 2. 降级�?WebView
    return await _service.fetchPageContent(url);
  }
}

void main() async {
  final service = MockWebViewService();
  final fetcher = SmartFetcher(service);

  // 场景 A：普通网�?(直接 HTTP 成功)
  await fetcher.fetch("https://api.example.com/data");

  print('\n');

  // 场景 B：存�?Cloudflare 的网�?(触发降级)
  final result = await fetcher.fetch("https://www.deviantart.com/loish");
  print('\n[Final Result Snippet]: ${result.substring(0, 50)}...');
}
