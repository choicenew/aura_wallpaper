import 'package:flutter_test/flutter_test.dart';
import 'package:aura_wallpaper/infrastructure/hetu/hetu_delegates.dart';
import 'package:pyro_hetu_script_engine/pyro_hetu_script_engine.dart';

// Mocks (Minimal)
class MockWebViewDelegate implements WebViewDelegate {
  @override
  String getUserAgent() => 'Mock';
  @override
  Future<String> fetch(String url,
          {List<String>? purgeRules,
          String? waitFor,
          Map<String, String>? headers,
          bool allowNavigation = false}) async =>
      '';
  @override
  Future<String> openAndGetCookies(String url, {String? userAgent}) async => '';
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
  @override
  Future<String?> getValue(String key) async => null;
  @override
  Future<bool> setValue(String key, String value) async => true;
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
    await engine.init();
  });

  test('Should import module:time', () {
    engine.hetu.eval("import 'module:time' as time;");
  });

  test('Should import module:translate', () {
    engine.hetu.eval("import 'module:translate' as translate;");
  });

  test('Should import module:host_html', () {
    engine.hetu.eval("import 'module:host_html' as html;");
  });
}
