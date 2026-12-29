import 'package:http/http.dart' as http;

/// 盾牌探测�?- 专门识别各种防火墙和人机挑战
class ShieldDetector {
  /// 识别是否触发�?Cloudflare 的挑战、盾牌或拦截
  static bool isCloudflare(http.Response response) {
    final body = response.body.toLowerCase();
    final status = response.statusCode;

    // 典型�?CF 拦截状态码
    if (status == 403 || status == 503 || status == 429) {
      if (body.contains('cloudflare') ||
          body.contains('challenges.cloudflare.com') ||
          body.contains('just a moment...') ||
          body.contains('verify you are human')) {
        return true;
      }
    }
    return false;
  }

  /// 识别通用的网络拦截或 403 错误 (例如需�?WebView 环境)
  static bool isShielded(http.Response response) {
    if (isCloudflare(response)) return true;

    // 其它通用的拦截逻辑 (例如响应�?403 �?Body 极短)
    if (response.statusCode == 403 && response.body.length < 500) {
      return true;
    }

    return false;
  }

  /// 用于 WebView.evaluateJavascript 的探测脚�?
  static const String cfDetectionScript = """
    (function() {
      return !!document.querySelector('iframe[src*="challenges.cloudflare.com"]') || 
             document.body.innerText.includes('Just a moment...') ||
             document.body.innerText.includes('Verify you are human');
    })()
  """;
}
