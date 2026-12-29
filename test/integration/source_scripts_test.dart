import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:aura_wallpaper/infrastructure/hetu/hetu_delegates.dart';
import 'package:pyro_hetu_script_engine/pyro_hetu_script_engine.dart';

// Mock implementations for testing
class MockWebViewDelegate implements WebViewDelegate {
  @override
  String getUserAgent() => 'Mock/1.0';

  @override
  Future<dynamic> openWebView(String url, {String? targetOrigin}) async =>
      'MockResponse';

  @override
  String preprocessHtml(String html, String targetOrigin) => html;

  @override
  String getReceiverScript({required String origin}) => '';

  @override
  Future<String> fetch(
    String url, {
    List<String>? purgeRules,
    String? waitFor,
    Map<String, String>? headers,
    bool allowNavigation = false,
  }) async =>
      'MockResponse';

  @override
  Future<String> openAndGetCookies(String url, {String? userAgent}) async =>
      'cookie=mock';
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
  Future<dynamic> getValue(String key) async => null;

  @override
  Future<void> setValue(String key, dynamic value) async {}
}

class MockStorageDelegate implements StorageDelegate {
  final Map<String, String> _storage = {};

  @override
  Future<String?> getValue(String key) async => _storage[key];

  @override
  Future<bool> setValue(String key, String value) async {
    _storage[key] = value;
    return true;
  }
}

class MockWeatherDelegate implements WeatherDelegate {
  @override
  Future<Map<String, dynamic>> getWeather(double lat, double lng) async => {};
}

class MockTranslationDelegate implements TranslationDelegate {
  @override
  Future<String> translate(String text,
          {String targetLang = 'en', String sourceLang = 'auto'}) async =>
      text;
}

void main() {
  late PyroHetuEngine engine;

  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    engine = PyroHetuEngine(
      webViewDelegate: MockWebViewDelegate(),
      userDelegate: MockUserDelegate(),
      configDelegate: MockConfigDelegate(),
      storageDelegate: MockStorageDelegate(),
      weatherDelegate: MockWeatherDelegate(),
      translationDelegate: MockTranslationDelegate(),
    );

    // Initialize engine (loads SDKs)
    await engine.init();
  });

  // Helper to read script content
  String readScript(String relativePath) {
    // Adjust based on where test is run. Assuming run from project root.
    final file = File(relativePath);
    if (!file.existsSync()) {
      throw Exception('Script not found at: $relativePath');
    }
    return file.readAsStringSync();
  }

  test('Should execute source_artstation.ht successfully', () async {
    final scriptContent = readScript('assets/scripts/source_artstation.ht');
    engine.hetu.eval(scriptContent);

    // Instantiate Source
    final instance = engine.hetu.eval('Source()');
    expect(instance, isNotNull);

    // Invoke manifest
    // Assuming manifest returns a Map or something similar
    // We can use engine.hetu.invoke, but on the instance.
    // If instance is HTInstance, it has memberGet.
    // Easiest is to eval method call.
    final manifest = engine.hetu.eval('Source().manifest()');
    expect(manifest, isNotNull);
  });

  test('Should execute source_deviantart.ht successfully', () async {
    final scriptContent = readScript('assets/templates/source_deviantart.ht');
    engine.hetu.eval(scriptContent);

    final instance = engine.hetu.eval('Source()');
    expect(instance, isNotNull);

    final manifest = engine.hetu.eval('Source().manifest()');
    expect(manifest, isNotNull);
  });
}
