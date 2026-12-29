import 'dart:convert';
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

/// Builds a [PyroSource] descriptor from a persisted [PluginEntity].
PyroSource buildPyroSourceFromPlugin(PluginEntity plugin) {
  return PyroSource(
    id: plugin.identifier,
    name: plugin.name,
    protocol: 'js',
    contentType: plugin.type.toLowerCase() == 'strategy'
        ? 'strategy'
        : 'wallpaper',
    rawDefinition: plugin.path,
    supportsSearch: true,
    supportsExplore: true,
    metadata: <String, dynamic>{
      if (plugin.config != null) 'config': plugin.config!,
      'pluginType': plugin.type,
      'version': plugin.version,
    },
  );
}

/// Extension helpers on [JsSourceExecutor] for host plugin lifecycle and
/// arbitrary JS hook invocation (e.g., strategy `decide` or settings actions).
extension JsSourceExecutorPluginX on JsSourceExecutor {
  /// Ensures a [PluginEntity]'s JS runtime is preheated from either a directory
  /// containing `manifest.json` or a standalone `.js` entry script.
  Future<PyroSource?> ensurePluginPreheated(
    PluginEntity plugin, {
    bool verifyChecksum = true,
  }) async {
    final existing = runtimeFor(plugin.identifier);
    if (existing != null && existing.isInitialized) {
      return buildPyroSourceFromPlugin(plugin);
    }

    final path = plugin.path;
    if (path.isEmpty) {
      return null;
    }

    final dir = Directory(path);
    if (dir.existsSync()) {
      final sep = path.endsWith(Platform.pathSeparator)
          ? ''
          : Platform.pathSeparator;
      if (File('$path${sep}manifest.json').existsSync()) {
        return preheatFromDirectory(path, verifyChecksum: verifyChecksum);
      }
      return null;
    }

    final file = File(path);
    if (file.existsSync()) {
      final parentManifest =
          File('${file.parent.path}${Platform.pathSeparator}manifest.json');
      if (parentManifest.existsSync()) {
        return preheatFromDirectory(
          file.parent.path,
          verifyChecksum: verifyChecksum,
        );
      }
      if (path.endsWith('.js')) {
        final source = buildPyroSourceFromPlugin(plugin);
        await preheatSource(source);
        return source;
      }
    }

    return null;
  }

  /// Invokes an arbitrary global JS function [functionName] on [source] and
  /// decodes its JSON return value.
  Future<dynamic> invokePluginFunction(
    PyroSource source,
    String functionName, [
    List<dynamic> args = const [],
  ]) async {
    if (!RegExp(r'^[a-zA-Z_$][a-zA-Z0-9_$]*$').hasMatch(functionName)) {
      throw ArgumentError.value(
        functionName,
        'functionName',
        'Invalid JavaScript identifier',
      );
    }

    var runtime = runtimeFor(source.id);
    if (runtime == null || !runtime.isInitialized) {
      await preheatSource(source);
      runtime = runtimeFor(source.id);
    }
    if (runtime == null || !runtime.isInitialized) {
      throw StateError(
        'JS runtime is not initialized for plugin "${source.id}".',
      );
    }

    final encodedArgs = args.map(jsonEncode).join(', ');
    final callScript = '''
      (async function() {
        var fn = (typeof $functionName === 'function')
          ? $functionName
          : (typeof globalThis !== 'undefined' && typeof globalThis.$functionName === 'function')
            ? globalThis.$functionName
            : null;
        if (!fn) {
          return JSON.stringify(null);
        }
        var res = await fn($encodedArgs);
        return JSON.stringify(res === undefined ? null : res);
      })()
    ''';

    final evalResult = await runtime.evaluateAsync(callScript);
    if (evalResult.isError) {
      throw StateError(
        'JS execution error [$functionName on ${source.id}]: ${evalResult.stringResult}',
      );
    }

    final raw = evalResult.stringResult.trim();
    if (raw.isEmpty || raw == 'null' || raw == 'undefined') {
      return null;
    }

    try {
      return jsonDecode(raw);
    } catch (_) {
      return raw;
    }
  }
}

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
    if (plugin != null) {
      final preheated = await _jsSourceExecutor.ensurePluginPreheated(plugin);
      if (preheated != null) {
        return preheated;
      }
      return buildPyroSourceFromPlugin(plugin);
    }
    return PyroSource(
      id: pluginId,
      name: pluginId,
      protocol: 'js',
      contentType: 'wallpaper',
      rawDefinition: '',
      supportsSearch: true,
      supportsExplore: true,
    );
  }

  Future<String> _maybeTranslateQuery(
    PluginEntity? plugin,
    String query,
    Map<String, dynamic>? params,
  ) async {
    if (plugin == null || query.isEmpty) {
      return query;
    }

    try {
      final supported = plugin.supportedLanguages ?? const ['en'];
      final simulatedLocale = params?['simulate_locale']?.toString();
      final systemLocale =
          (simulatedLocale != null && simulatedLocale.isNotEmpty)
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
          'results': items.map((e) => e.toMap()).toList(),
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
          'results': items.map((e) => e.toMap()).toList(),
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
          'result': detail?.toMap(),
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
