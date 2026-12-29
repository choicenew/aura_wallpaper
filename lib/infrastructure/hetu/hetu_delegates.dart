import 'package:pyro_hetu_script_engine/delegates/delegates.dart';
import 'package:aura_wallpaper/infrastructure/plugin_engine/smart_fetch_service.dart';
import 'package:aura_wallpaper/domain/repository/plugin_repository.dart';
import 'package:aura_wallpaper/domain/repository/wallpaper_repository.dart';
import 'package:aura_wallpaper/domain/repository/collection_repository.dart';
import 'package:aura_wallpaper/infrastructure/translation/translation_service.dart';

import 'package:shared_preferences/shared_preferences.dart';

class AuraWebViewDelegate implements WebViewDelegate, CookieDelegate {
  final SmartFetchService _service;
  AuraWebViewDelegate(this._service);

  @override
  String? getUserAgent() => _service.userAgent;

  @override
  Future<String> fetch(String url,
      {List<String>? purgeRules,
      String? waitFor,
      Map<String, String>? headers,
      bool allowNavigation = false}) {
    // 逻辑已成功解耦到 SmartFetchService
    return _service.fetch(
      url,
      headers: headers,
      waitFor: waitFor,
      purgeRules: purgeRules,
      allowNavigation: allowNavigation,
    );
  }

  @override
  Future<String> openAndGetCookies(String url, {String? userAgent}) {
    // Cookie 操作依然直接使用 WebView 维护�?Session (底层�?WebViewService 处理)
    return _service.webViewService.openAndGetCookies(url, userAgent: userAgent);
  }

  // --- CookieDelegate Implementation ---

  @override
  Future<String?> getCookies(String url) async {
    return await _service.webViewService.getCookies(url);
  }

  @override
  Future<void> setCookies(String url, List<String> cookies) async {
    await _service.webViewService.setCookies(url, cookies);
  }

  @override
  Future<bool> solveChallenge(String url) async {
    return await _service.webViewService.solveChallenge(url);
  }
}

class AuraUserDelegate implements UserDelegate {
  final PluginRepository _pluginRepository;
  final WallpaperRepository _wallpaperRepository;
  final CollectionRepository _collectionRepository;

  AuraUserDelegate(this._pluginRepository, this._wallpaperRepository,
      this._collectionRepository);

  @override
  Future<Map<String, int>> getWeights() async {
    return await _wallpaperRepository.getTagWeights();
  }

  @override
  Future<List<String>> getLastTags() async {
    return await _wallpaperRepository.getLastShownTags();
  }

  @override
  Future<List<String>> getHistory() async {
    final history = await _wallpaperRepository.getHistory();
    return history.map((e) => e.url).toList();
  }

  @override
  Future<List<Map<String, dynamic>>> getCollections() async {
    final collections = await _collectionRepository.getAllCollections();
    return collections
        .map((c) => {
              'id': c.id,
              'name': c.name,
              'count': c.wallpaperUrls.length,
              'createdAt': c.createdAt.millisecondsSinceEpoch,
            })
        .toList();
  }

  @override
  Future<void> updateConfig(String id, Map<String, dynamic> config) async {
    // Handle loose Map conversion if needed, but package signature expects Map<String, dynamic>
    // The caller (binding) handles json decode/encode for safety usually, but here we just pass it.
    await _pluginRepository.updatePluginConfig(id, config);
  }
}

class AuraConfigDelegate implements ConfigDelegate {
  final PluginRepository _pluginRepository;
  AuraConfigDelegate(this._pluginRepository);

  @override
  Future<dynamic> getValue(String key) async {
    // Use _pluginRepository or ConfigService logic
    return null;
  }

  @override
  Future<void> setValue(String key, dynamic value) async {
    // Set value
  }
}

class AuraStorageDelegate implements StorageDelegate {
  @override
  Future<String?> getValue(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  @override
  Future<bool> setValue(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.setString(key, value);
  }
}

class AuraTranslationDelegate implements TranslationDelegate {
  final TranslationService _service;
  AuraTranslationDelegate(this._service);

  @override
  Future<String> translate(String text,
      {String targetLang = 'en', String sourceLang = 'auto'}) {
    return _service.translate(text,
        targetLang: targetLang, sourceLang: sourceLang);
  }
}
