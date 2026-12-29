import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pyro_hetu_script_engine/pyro_hetu_script_engine.dart';
import 'package:pyro_hetu_script_engine/delegates/delegates.dart';

class MockWebViewDelegate implements WebViewDelegate, CookieDelegate {
  @override
  Future<String> fetch(String url, {String? method, dynamic data, List<String>? purgeRules, String? waitFor, Map<String, String>? headers, bool allowNavigation = false}) async {
    return '';
  }
  @override
  Future<String> openAndGetCookies(String url, {String? userAgent}) async => '';
  @override
  String? getUserAgent() => 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36';

  @override
  Future<String?> getCookies(String url) async => null;
  @override
  Future<void> setCookies(String url, List<String> cookies) async {}
  @override
  Future<bool> solveChallenge(String url) async => true;
}

class MockUserDelegate implements UserDelegate {
  @override
  Future<Map<String, int>> getWeights() async => {};
  @override
  Future<List<String>> getLastTags() async => [];
  @override
  Future<List<String>> getHistory() async => [];
  @override
  Future<List<Map<String, dynamic>>> getCollections() async => [];
  @override
  Future<void> updateConfig(String id, Map<String, dynamic> config) async {}
}

class MockConfigDelegate implements ConfigDelegate {
  @override
  Future getValue(String key) async => null;
  @override
  Future<void> setValue(String key, value) async {}
}

class MockStorageDelegate implements StorageDelegate {
  @override
  Future<String?> getValue(String key) async => null;
  @override
  Future<bool> setValue(String key, String value) async => true;
}

class MockTranslationDelegate implements TranslationDelegate {
  @override
  Future<String> translate(String text, {String targetLang = 'en', String sourceLang = 'auto'}) async => text;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  
  // Set global HttpOverrides to null to allow real network requests in tests
  HttpOverrides.global = null;

  test('Test DeviantArt HTTP Hetu script', () async {
    final engine = PyroHetuEngine(
      webViewDelegate: MockWebViewDelegate(),
      userDelegate: MockUserDelegate(),
      configDelegate: MockConfigDelegate(),
      storageDelegate: MockStorageDelegate(),
      translationDelegate: MockTranslationDelegate(),
    );

    await engine.init();

    final scriptFile = File('assets/templates/source_deviantart_http.ht');
    final source = await scriptFile.readAsString();
    await engine.eval(source);
    
    // Create an instance of Source and wrap methods to be callable via invoke
    await engine.eval('''
      // Ensure we export the instance so top-level functions can use it
      var plugin = Source()
      
      async fun runSearch() {
        return await plugin.search('landscape', 1)
      }
      
      async fun runAuthorSearch() {
        return await plugin.search('author:loish', 1)
      }
      
      async fun runDetail(id) {
        return await plugin.getDetail(id)
      }
    ''');

    print('\n--- Starting Search for "landscape" on DeviantArt (HTTP) ---');
    final searchResults = await engine.invoke('runSearch');
    
    expect(searchResults, isA<List>());
    print('Search Results: ${searchResults.length} items found.');
    
    if (searchResults.isNotEmpty) {
      for (var i = 0; i < searchResults.length; i++) {
        final item = searchResults[i];
        print('[$i] ${item['title']}');
        print('    URL: ${item['url']}');
        if (i >= 2) break;
      }

      print('\n--- Testing Author Search (gallery_root) ---');
      final authorResults = await engine.invoke('runAuthorSearch');
      expect(authorResults, isA<List>());
      print('Author Folders: ${authorResults.length} found.');
      
      if (authorResults.isNotEmpty) {
          final firstFolder = authorResults[0];
          print('First Folder: ${firstFolder['title']}');
          print('Folder ID: ${firstFolder['id']}');
          
          print('\n--- Testing getDetail (Folder Contents) ---');
          final details = await engine.invoke(
            'runDetail',
            positionalArgs: [firstFolder['id']],
          );
          
          expect(details, isNotNull);
          print('Folder Title: ${details['title']}');
          print('Images Count: ${details['images'].length}');
          expect(details['images'], isNotEmpty);
      }
    }
    
    print('--- DeviantArt HTTP Test Finished ---\n');
  }, timeout: Timeout(Duration(minutes: 5)));
}
