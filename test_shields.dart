import 'package:http/http.dart' as http;

void main() async {
  await testUrl('https://slick.ly/hk', 'Slick.ly');
  await testUrl('https://www.listaspam.com/', 'ListaSpam');
}

Future<void> testUrl(String url, String label) async {
  final headers = {
    'User-Agent':
        'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
    'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
  };

  print('\n--- [Shield Test] $label: $url ---');
  try {
    final response = await http.get(Uri.parse(url), headers: headers);
    print('Status Code: ${response.statusCode}');

    final body = response.body;
    bool isBlocked = response.statusCode == 403 ||
        response.statusCode == 503 ||
        body.contains('challenges.cloudflare.com') ||
        body.contains('Just a moment...');

    print('Is Blocked/Shielded: $isBlocked');
    if (isBlocked) {
      print(
          'Detection: Status=${response.statusCode}, Content snippet: ${body.length > 200 ? body.substring(0, 200).replaceAll('\n', ' ') : body}');
    } else {
      print('Success! Body length: ${body.length}');
    }
  } catch (e) {
    print('Error: $e');
  }
}
