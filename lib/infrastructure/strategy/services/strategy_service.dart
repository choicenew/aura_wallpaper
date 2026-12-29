import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:pyro_source_js/pyro_source_js.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:aura_wallpaper/data/local/isar_service.dart';
import 'package:aura_wallpaper/domain/repository/plugin_repository.dart';
import 'package:aura_wallpaper/domain/entities/plugin.dart';
import 'package:aura_wallpaper/infrastructure/js/js_plugin_executor.dart';
import 'package:aura_wallpaper/infrastructure/plugin_engine/plugin_manager.dart';
import 'package:aura_wallpaper/domain/repository/collection_repository.dart';
import 'package:aura_wallpaper/infrastructure/translation/translation_service.dart';

part 'strategy_service.g.dart';

@riverpod
StrategyService strategyService(Ref ref) {
  final jsSourceExecutor = ref.watch(jsSourceExecutorProvider);
  final pluginRepository = ref.watch(pluginRepositoryProvider);
  final pluginManager = ref.watch(pluginManagerProvider);
  final collectionRepository = ref.watch(collectionRepositoryProvider);
  final translationService = ref.watch(translationServiceProvider);
  return StrategyService(
    jsSourceExecutor,
    pluginRepository,
    pluginManager,
    collectionRepository,
    translationService,
  );
}

class StrategyService {
  final JsSourceExecutor _jsSourceExecutor;
  final PluginRepository _pluginRepository;
  final PluginManager _pluginManager;
  final CollectionRepository _collectionRepository;
  final TranslationService _translationService;

  StrategyService(
    this._jsSourceExecutor,
    this._pluginRepository,
    this._pluginManager,
    this._collectionRepository,
    this._translationService,
  );

  Future<Map<String, dynamic>> executeStrategy() async {
    await _pluginManager.loadAllPlugins();

    final allStrategies = await _pluginRepository.getPluginsByType('STRATEGY');
    final activeStrategy = allStrategies.where((p) => p.isEnabled).firstOrNull;

    if (activeStrategy == null) {
      return _fallbackResult();
    }

    final moduleName = activeStrategy.identifier;
    debugPrint('[StrategyService] Using strategy: $moduleName');

    try {
      final source =
          await _jsSourceExecutor.ensurePluginPreheated(activeStrategy);
      if (source == null) {
        debugPrint(
          '[StrategyService] Strategy "$moduleName" is not a valid JS plugin (${activeStrategy.path}). Using fallback.',
        );
        return _fallbackResult();
      }

      debugPrint('[StrategyService] Executing JS strategy: $moduleName');
      final result = await _jsSourceExecutor.invokePluginFunction(
        source,
        'decide',
        [activeStrategy.config ?? const <String, dynamic>{}],
      );

      if (result is Map) {
        return await _processIntent(Map<String, dynamic>.from(result));
      }

      throw Exception(
          'Strategy execution returned invalid type: ${result.runtimeType}');
    } catch (e, stack) {
      debugPrint('[StrategyService] Error: $e');
      debugPrint('[StrategyService] Stack: $stack');
      return _fallbackResult();
    }
  }

  /// Processes the smart strategy intent map into a concrete action.
  Future<Map<String, dynamic>> _processIntent(
      Map<String, dynamic> intent) async {
    debugPrint('[StrategyService] Processing Intent: $intent');

    final mode = (intent['mode'] ?? 'normal').toString().toLowerCase();
    final source = intent['source'] ?? 'local';
    final tags = (intent['tags'] as List?)
            ?.map((e) => e.toString().toLowerCase())
            .toList() ??
        [];
    final allowNetwork = intent['allowNetwork'] == true;
    final color = intent['color'] ?? '#000000';
    final constraints = intent['constraints'] is Map
        ? Map<String, dynamic>.from(intent['constraints'] as Map)
        : <String, dynamic>{};
    final allowedCollections = (constraints['allowed_collections'] as List?)
            ?.map((e) => e.toString())
            .toList() ??
        [];

    // 1. If Intent specifically requests Network Source and it is allowed
    if (source == 'network' && allowNetwork) {
      final query = tags.isNotEmpty ? tags.join(', ') : 'random';
      debugPrint('[StrategyRouter] Routing to Network Search: $query');
      return _createFetchAction(query, tags);
    }

    // 2. Try to find a local collection matching Mode or Tags
    try {
      var allCollections = await _collectionRepository.getAllCollections();

      if (allowedCollections.isNotEmpty) {
        debugPrint('[StrategyRouter] Applying Whitelist: $allowedCollections');
        allCollections = allCollections
            .where((c) => allowedCollections.contains(c.id))
            .toList();
      }

      final searchTerms = <String>{mode};
      searchTerms.addAll(tags);

      for (final term in [...searchTerms]) {
        final translated =
            await _translationService.translate(term, targetLang: 'zh-cn');
        if (translated != term) {
          searchTerms.add(translated.toLowerCase());
        }
      }

      debugPrint('[StrategyRouter] Expanded Search Terms: $searchTerms');

      bool isMatch(String collectionName) {
        final name = collectionName.toLowerCase();
        return searchTerms.any((term) => name.contains(term));
      }

      final collectionMatch =
          allCollections.firstWhereOrNull((c) => isMatch(c.name));

      if (collectionMatch != null) {
        debugPrint(
            '[StrategyRouter] Found Local Collection Match: ${collectionMatch.name}');
        return _createCollectionAction(
            collectionMatch.id, collectionMatch.name);
      }
    } catch (e) {
      debugPrint('[StrategyRouter] Local Lookup Failed: $e');
    }

    // 3. System Fallback: Network
    if (allowNetwork) {
      final query = tags.isNotEmpty ? tags.join(', ') : 'nature';
      debugPrint('[StrategyRouter] Local failed, Fallback to Network: $query');
      return _createFetchAction(query, tags);
    }

    // 4. Smart Shuffle Fallback
    debugPrint(
        '[StrategyRouter] Local Lookup Failed. Attempting Shuffle (Whitelist: ${allowedCollections.length}).');
    return {
      'action': 'SHUFFLE',
      'mode': mode,
      'color': color,
      'interval': 15,
      'allowed_collections': allowedCollections,
    };
  }

  Map<String, dynamic> _createFetchAction(String query, List<String> tags) {
    return {
      'action': 'FETCH',
      'query': query,
      'interval': 15,
      'params': {'tags': tags},
    };
  }

  Map<String, dynamic> _createCollectionAction(String id, String name) {
    return {
      'action': 'COLLECTION',
      'id': id,
      'query': name,
      'interval': 15,
    };
  }

  Map<String, dynamic> _fallbackResult() {
    return {
      'action': 'FETCH',
      'query': 'nature',
      'interval': 15,
      'params': {},
    };
  }

  Future<List<PluginEntity>> getAllStrategies() async {
    return _pluginRepository.getPluginsByType('STRATEGY');
  }

  Future<void> activateStrategy(String id) async {
    final strategies = await getAllStrategies();
    for (final strategy in strategies) {
      await _pluginRepository.updatePluginStatus(
        strategy.identifier,
        isEnabled: strategy.identifier == id,
      );
    }
  }

  Future<void> deleteStrategy(String id) async {
    await _pluginRepository.deletePlugin(id);
  }
}
