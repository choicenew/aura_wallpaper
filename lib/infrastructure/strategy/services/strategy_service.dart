import 'dart:convert';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:aura_wallpaper/data/local/isar_service.dart';
import 'package:aura_wallpaper/domain/repository/plugin_repository.dart';
import 'package:aura_wallpaper/domain/entities/plugin.dart';
import 'package:aura_wallpaper/infrastructure/hetu/hetu_service.dart';
import 'package:aura_wallpaper/infrastructure/plugin_engine/plugin_manager.dart';
import 'package:aura_wallpaper/domain/repository/collection_repository.dart';

import 'package:aura_wallpaper/infrastructure/translation/translation_service.dart'; // [NEW]
import 'package:collection/collection.dart';

part 'strategy_service.g.dart';

@riverpod
StrategyService strategyService(Ref ref) {
  final hetuService = ref.watch(hetuServiceProvider);
  final pluginRepository = ref.watch(pluginRepositoryProvider);
  final pluginManager = ref.watch(pluginManagerProvider);
  final collectionRepository = ref.watch(collectionRepositoryProvider);
  final translationService = ref.watch(translationServiceProvider); // [NEW]
  return StrategyService(hetuService, pluginRepository, pluginManager,
      collectionRepository, translationService);
}

class StrategyService {
  final HetuService _hetuService;
  final PluginRepository _pluginRepository;
  final PluginManager _pluginManager;
  final CollectionRepository _collectionRepository;
  final TranslationService _translationService; // [NEW]

  StrategyService(
      this._hetuService,
      this._pluginRepository,
      this._pluginManager,
      this._collectionRepository,
      this._translationService);

  Future<Map<String, dynamic>> executeStrategy() async {
    // 【核心修复】确保插件已加载
    await _pluginManager.loadAllPlugins();

    // Get enabled strategies
    final allStrategies = await _pluginRepository.getPluginsByType("STRATEGY");
    final activeStrategy = allStrategies.where((p) => p.isEnabled).firstOrNull;

    if (activeStrategy == null) {
      return _fallbackResult();
    }

    final moduleName = activeStrategy.identifier;
    print('[StrategyService] Using strategy: $moduleName');

    try {
      final configJson = jsonEncode(activeStrategy.config ?? {});
      final glueCode = '''
        import 'module:$moduleName' as plugin;
        var StrategyClass = plugin.Strategy;
        var instance = StrategyClass();
        var config = $configJson;
        instance.decide(config);
      ''';

      print('[StrategyService] Executing strategy: $moduleName');
      var result = _hetuService.eval(glueCode);

      if (result is Future) {
        result = await result;
      }

      if (result is Map) {
        // [New V2 Logic] Process the Intent
        return await _processIntent(Map<String, dynamic>.from(result));
      }

      throw Exception(
          "Strategy execution returned invalid type: ${result.runtimeType}");
    } catch (e, stack) {
      print('[StrategyService] Error: $e');
      print('[StrategyService] Stack: $stack');
      return _fallbackResult();
    }
  }

  /// [V2 Logic] Process the Smart Strategy Intent
  Future<Map<String, dynamic>> _processIntent(
      Map<String, dynamic> intent) async {
    print('[StrategyService] Processing Intent: $intent');

    final mode = (intent['mode'] ?? 'normal').toString().toLowerCase();
    final source = intent['source'] ?? 'local';
    final tags = (intent['tags'] as List?)
            ?.map((e) => e.toString().toLowerCase())
            .toList() ??
        [];
    final allowNetwork = intent['allowNetwork'] == true;
    final color = intent['color'] ?? '#000000';
    final constraints = intent['constraints'] as Map<String, dynamic>? ?? {};
    final allowedCollections = (constraints['allowed_collections'] as List?)
            ?.map((e) => e.toString())
            .toList() ??
        [];

    // 1. If Intent specifically requests Network Source and it is allowed
    if (source == 'network' && allowNetwork) {
      String query = tags.isNotEmpty ? tags.join(', ') : 'random';
      print('[StrategyRouter] Routing to Network Search: $query');
      return _createFetchAction(query, tags);
    }

    // 2. Try to find a local collection matching Mode or Tags
    try {
      var allCollections = await _collectionRepository.getAllCollections();

      // [Whitelist Filter]
      if (allowedCollections.isNotEmpty) {
        print('[StrategyRouter] Applying Whitelist: $allowedCollections');
        allCollections = allCollections
            .where((c) => allowedCollections.contains(c.id))
            .toList();
      }

      // [Smart Translation Match]
      final searchTerms = <String>{mode};
      searchTerms.addAll(tags);

      for (var term in [...searchTerms]) {
        final translated =
            await _translationService.translate(term, targetLang: 'zh-cn');
        if (translated != term) {
          searchTerms.add(translated.toLowerCase());
        }
      }

      print('[StrategyRouter] Expanded Search Terms: $searchTerms');

      bool isMatch(String collectionName) {
        final name = collectionName.toLowerCase();
        return searchTerms.any((term) => name.contains(term));
      }

      final collectionMatch =
          allCollections.firstWhereOrNull((c) => isMatch(c.name));

      if (collectionMatch != null) {
        print(
            '[StrategyRouter] Found Local Collection Match: ${collectionMatch.name}');
        return _createCollectionAction(
            collectionMatch.id, collectionMatch.name);
      }
    } catch (e) {
      print('[StrategyRouter] Local Lookup Failed: $e');
    }

    // 3. System Fallback: Network
    if (allowNetwork) {
      String query = tags.isNotEmpty ? tags.join(', ') : 'nature';
      print('[StrategyRouter] Local failed, Fallback to Network: $query');
      return _createFetchAction(query, tags);
    }

    // [Smart Shuffle Fallback]
    print(
        '[StrategyRouter] Local Lookup Failed. Attempting Shuffle (Whitelist: ${allowedCollections.length}).');
    return {
      "action": "SHUFFLE",
      "mode": mode,
      "color": color,
      "interval": 15,
      "allowed_collections": allowedCollections
    };
  }

  Map<String, dynamic> _createFetchAction(String query, List<String> tags) {
    return {
      "action": "FETCH",
      "query": query,
      "interval": 15,
      "params": {'tags': tags}
    };
  }

  Map<String, dynamic> _createCollectionAction(String id, String name) {
    return {
      "action": "COLLECTION",
      "id": id,
      "query": name,
      "interval": 15,
    };
  }

  Map<String, dynamic> _fallbackResult() {
    return {
      "action": "FETCH",
      "query": "nature",
      "interval": 15,
      "params": {},
    };
  }

  Future<List<PluginEntity>> getAllStrategies() async {
    return _pluginRepository.getPluginsByType('STRATEGY');
  }

  Future<void> activateStrategy(String id) async {
    // Disable all other strategies
    final strategies = await getAllStrategies();
    for (var strategy in strategies) {
      if (strategy.identifier == id) {
        await _pluginRepository.updatePluginStatus(strategy.identifier,
            isEnabled: true);
      } else {
        await _pluginRepository.updatePluginStatus(strategy.identifier,
            isEnabled: false);
      }
    }
  }

  Future<void> deleteStrategy(String id) async {
    await _pluginRepository.deletePlugin(id);
  }
}
