import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pyro_fetch_protocol/pyro_fetch_protocol.dart';
import 'package:pyro_source_js/pyro_source_js.dart';

import '../../data/local/isar_service.dart';
import '../../domain/entities/plugin.dart';
import '../../domain/repository/plugin_repository.dart';
import '../../domain/services/plugin_executor.dart';
import '../translation/translation_service.dart';

/// Shared [JsSourceExecutor] instance provider for JS plugin execution.
final jsSourceExecutorProvider = Provider<JsSourceExecutor>((ref) {
  final executor = JsSourceExecutor();
  ref.onDispose(() {
    executor.dispose();
  });
  return executor;
});

/// Riverpod provider exposing the JS-backed [IPluginExecutor] implementation.
final jsPluginExecutorProvider = Provider<IPluginExecutor>((ref) {
  final jsSourceExecutor = ref.watch(jsSourceExecutorProvider);
  final pluginRepo = ref.watch(pluginRepositoryProvider);
  final translationService = ref.watch(translationServiceProvider);
  return JsPluginExecutor(
    jsSourceExecutor: jsSourceExecutor,
    pluginRepository: pluginRepo,
    translationService: translationService,
  );
});

/// JavaScript plugin executor adapter implementing [IPluginExecutor] on top of
/// `pyro_js_plugin_core` and `pyro_source_js`.
class JsPluginExecutor implements IPluginExecutor {
  JsPluginExecutor({
    required JsSourceExecutor jsSourceExecutor,
    required PluginRepository pluginRepository,
    required TranslationService translationService,
  })  : _jsSourceExecutor = jsSourceExecutor,
        _pluginRepository = pluginRepository,
        _translationService = translationService;

  final JsSourceExecutor _jsSourceExecutor;
  final PluginRepository _pluginRepository;
  final TranslationService _translationService;

  /// Preheats a JS plugin directory containing `manifest.json` and its entry script.
  Future<PyroSource> preheatFromDirectory(
    String dirPath, {
    bool verifyChecksum = true,
  }) {
    return _jsSourceExecutor.preheatFromDirectory(
      dirPath,
      verifyChecksum: verifyChecksum,
    );
  }

  /// Disposes the isolated JS runtime for [pluginId].
  Future<void> disposePlugin(String pluginId) {
    return _jsSourceExecutor.disposeSource(pluginId);
  }

  Future<PyroSource> _resolveSource(String pluginId) async {
    final plugin = await _pluginRepository.getPlugin(pluginId);
    final rawDefinition = plugin?.localPath ?? '';
    return PyroSource(
      id: pluginId,
      name: plugin?.name ?? pluginId,
      protocol: 'js',
      contentType: 'wallpaper',
      rawDefinition: rawDefinition,
      supportsSearch: true,
      supportsExplore: true,
      metadata: <String, dynamic>{
        if (plugin?.config != null) 'config': plugin!.config!,
      },
    );
  }

  Future<String> _maybeTranslateQuery(
    Plugin? plugin,
    String query,
    Map<String, dynamic>? params,
  ) async {
    if (plugin == null || query.isEmpty) {
      return query;
    }

    try {
      final supported = plugin.supportedLanguages ?? const ['en'];
      final simulatedLocale = params?['simulate_locale']?.toString();
      final systemLocale = (simulatedLocale != null && simulatedLocale.isNotEmpty)
          ? simulatedLocale
          : Platform.localeName.toLowerCase().split('_')[0];

      if (simulatedLocale != null && simulatedLocale.isNotEmpty) {
        debugPrint('[JsPluginExecutor] Using simulated locale: $systemLocale');
      }

      if (supported.isNotEmpty && !supported.contains(systemLocale)) {
        final targetLang = plugin.defaultLanguage ?? supported.first;
        if (targetLang != systemLocale) {
          debugPrint(
            '[JsPluginExecutor] Auto-translating query "$query" from $systemLocale to $targetLang',
          );
          return await _translationService.translate(
            query,
            targetLang: targetLang,
            sourceLang: systemLocale,
          );
        }
      }
    } catch (e) {
      debugPrint('[JsPluginExecutor] Auto-translation error: $e');
    }

    return query;
  }

  @override
  Future<Map<String, dynamic>> executePlugin({
    required String pluginId,
    required String method,
    String? query,
    Map<String, dynamic>? params,
  }) async {
    final plugin = await _pluginRepository.getPlugin(pluginId);
    final source = await _resolveSource(pluginId);
    final options = <String, dynamic>{
      if (params != null) ...params,
      if (plugin?.config != null) 'config': plugin!.config!,
    };

    debugPrint('[JsPluginExecutor] Executing $method on plugin: $pluginId');

    switch (method) {
      case 'search':
        final finalQuery = await _maybeTranslateQuery(
          plugin,
          query ?? '',
          params,
        );
        final page = (params?['page'] as num?)?.toInt() ?? 1;
        final items = await _jsSourceExecutor.search(
          source,
          finalQuery,
          page,
          options: options,
        );
        return <String, dynamic>{
          'results': items.map((e) => e.toJson()).toList(),
          'method': method,
        };

      case 'fetch':
        final page = (params?['page'] as num?)?.toInt() ?? 1;
        final filterId = query ?? 'random';
        final items = await _jsSourceExecutor.explore(
          source,
          filterId,
          page,
          options: options,
        );
        return <String, dynamic>{
          'results': items.map((e) => e.toJson()).toList(),
          'method': method,
        };

      case 'getDetail':
        final wallpaperId = params?['wallpaperId']?.toString() ?? query ?? '';
        final detail = await _jsSourceExecutor.getDetail(
          source,
          wallpaperId,
          options: options,
        );
        return <String, dynamic>{
          'result': detail?.toJson(),
          'method': method,
        };

      case 'getExploreConfig':
        final filters = await _jsSourceExecutor.getExploreConfig(source);
        return <String, dynamic>{
          'results': filters
              .map((f) => <String, dynamic>{'id': f.id, 'title': f.title})
              .toList(),
          'method': method,
        };

      case 'verifySource':
        final status = await _jsSourceExecutor.verifySource(source);
        return <String, dynamic>{
          'status': status,
          'method': method,
        };

      default:
        throw UnsupportedError(
          'Unsupported JS plugin method "$method" for plugin "$pluginId".',
        );
    }
  }
}
