import 'package:http/http.dart' as http;

void main() async {
  // 指定作者页测试
  await testUrl('https://www.deviantart.com/superalfredouniverse',
      'Specific Author Page');
  // 画廊页测�?
  await testUrl('https://www.deviantart.com/superalfredouniverse/gallery',
      'Specific Author Gallery');
}

Future<void> testUrl(String url, String label) async {
  final headers = {
    'User-Agent':
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
    'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
  };

  print('\n--- [Dio/Http Test] $label: $url ---');
  try {
    final response = await http.get(Uri.parse(url), headers: headers);
    print('Status Code: ${response.statusCode}');

    final body = response.body;
    final containsState = body.contains('__INITIAL_STATE__');
    print('Contains __INITIAL_STATE__: $containsState');

    if (containsState) {
      final hasGalleryData =
          body.contains('deviationId') || body.contains('@@entities');
      print('Contains actual data (deviationId/@@entities): $hasGalleryData');

      if (!hasGalleryData) {
        print(
            'Snippet of __INITIAL_STATE__: ${body.substring(body.indexOf('__INITIAL_STATE__'), body.indexOf('__INITIAL_STATE__') + 300)}');
      }
    } else {
      print('Body length: ${body.length}');
      if (body.contains('Cloudflare') || body.contains('challenge')) {
        print('Blocked by Cloudflare/Challenge!');
      }
    }
  } catch (e) {
    print('Error: $e');
  }
}
