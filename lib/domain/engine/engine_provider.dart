import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'aura_master_engine.dart';
import 'algorithm_types.dart';
import '../../data/services/weather_service.dart';
import 'package:aura_wallpaper/data/services/user_behavior_service.dart';
import 'package:aura_wallpaper/data/services/user_profiling_service.dart'; // [NEW]
import '../../data/services/analytics_service.dart';
import '../../data/services/wallpaper_remote_config_service.dart'; // [NEW]
import '../../data/services/fcm_service.dart';
import '../../infrastructure/services/secure_storage_service.dart';
import '../repository/wallpaper_repository.dart';
import '../repository/plugin_repository.dart';
import '../../data/local/isar_service.dart';
import '../../data/services/image_preloader_service.dart'; // [NEW]
import '../../data/repository/isar/isar_feed_cache_repository.dart';
import '../../domain/entities/wallpaper.dart';
import '../../data/services/pyro_config_loader.dart';

// import 'package:aura_wallpaper/data/local/isar_service.dart'; // Duplicate removed

// Services Providers
final weatherServiceProvider = Provider((ref) => WeatherService());
// userBehaviorServiceProvider is imported from data/services
final userProfilingServiceProvider = Provider(
    (ref) => UserProfilingService(ref.read(isarInstanceProvider))); // [NEW]
final analyticsServiceProvider = Provider((ref) => AnalyticsService());
final wallpaperRemoteConfigServiceProvider =
    Provider((ref) => WallpaperRemoteConfigService()); // [NEW]
final fcmServiceProvider = Provider((ref) => FCMService());
final imagePreloaderServiceProvider =
    Provider((ref) => ImagePreloaderService()); // [NEW]
// [NEW: Pyro Config Loader]
final pyroConfigLoaderProvider = Provider((ref) => PyroConfigLoader());

// Adapters for Interfaces

/// 1. Real History Service (Isar Database)
class HistoryServiceAdapter implements IHistoryService {
  final WallpaperRepository _repo;
  final IsarFeedCacheRepository _cacheRepo;

  HistoryServiceAdapter(this._repo, this._cacheRepo);

  @override
  Future<Map<String, double>> getRawTagScores() async {
    final raw = await _repo.getTagWeights();
    // Convert int weights to double
    return raw.map((key, value) => MapEntry(key, value.toDouble()));
  }

  @override
  Future<String> getTopTag() async {
    final scores = await getRawTagScores();
    if (scores.isEmpty) return "nature"; // Default fallback

    // Sort logic
    var topEntry = scores.entries.first;
    for (var entry in scores.entries) {
      if (entry.value > topEntry.value) {
        topEntry = entry;
      }
    }
    return topEntry.key;
  }

  @override
  Future<List<String>> getDislikedTags() async {
    return await _repo.getBlacklistedTags();
  }

  @override
  Future<List<String>> getSkippedTags() async {
    // Currently no dedicated storage for skipped tags.
    // Return empty or implement separate tracking.
    return [];
  }

  @override
  Future<List<String>> getRecentTags() async {
    return await _repo.getLastShownTags();
  }

  @override
  Future<List<WallpaperEntity>> getCachedMemories() async {
    try {
      return await _cacheRepo.getRecent(100);
    } catch (e) {
      debugPrint("[HistoryService] Failed to load memories: $e");
      return [];
    }
  }
}

/// 2. Real Config Service (Secure Storage + Defaults)
class ConfigServiceAdapter implements IConfigService {
  final SecureStorageService _secureStorage;

  ConfigServiceAdapter(this._secureStorage);

  @override
  Future<UserConfig> getUserConfig() async {
    final eco = await _secureStorage.read(key: 'config_eco') == 'true';
    final therapy =
        (await _secureStorage.read(key: 'config_therapy') ?? 'true') == 'true';
    final dnd =
        (await _secureStorage.read(key: 'config_dnd') ?? 'true') == 'true';
    final weather =
        (await _secureStorage.read(key: 'config_weather') ?? 'true') == 'true';
    final preloadCountStr =
        await _secureStorage.read(key: 'config_preload_count');
    final preloadCount = int.tryParse(preloadCountStr ?? '4') ?? 4;

    // [NEW] Safety Switch
    final sanitization =
        (await _secureStorage.read(key: 'config_tag_sanitization') ?? 'true') ==
            'true';

    return UserConfig(
      isVip: false, // VIP status usually comes from remote/IAP
      enableEcoMode: eco,
      enableTherapy: therapy,
      enableDND: dnd,
      enableWeather: weather,
      preloadCount: preloadCount,
      enableTagSanitization: sanitization, // [NEW]
    );
  }

  @override
  Future<String?> getShadowId() async {
    return await _secureStorage.read(key: 'shadow_id');
  }
}

/// 3. Real Plugin Service (Isar Database)
class PluginServiceAdapter implements IPluginService {
  final PluginRepository _repo;

  PluginServiceAdapter(this._repo);

  @override
  Future<List<dynamic>> getActivePlugins() async {
    // Filter only enabled plugins
    final all = await _repo.getAllPlugins();
    return all.where((p) => p.isEnabled).toList();
  }
}

// --- Dependency Injection ---

final historyServiceProvider = Provider<IHistoryService>((ref) {
  final repo = ref.watch(wallpaperRepositoryProvider);
  final cacheRepo = ref.watch(feedCacheRepositoryProvider);
  return HistoryServiceAdapter(repo, cacheRepo);
});

final configServiceProvider = Provider<IConfigService>((ref) {
  final storage = ref.watch(secureStorageServiceProvider);
  return ConfigServiceAdapter(storage);
});

final enginePluginAdapterProvider = Provider<IPluginService>((ref) {
  final repo = ref.watch(pluginRepositoryProvider);
  return PluginServiceAdapter(repo);
});

// AuraMasterEngine Provider
final auraMasterEngineProvider = Provider<AuraMasterEngine>((ref) {
  final weather = ref.watch(weatherServiceProvider);
  final behavior = ref.watch(userBehaviorServiceProvider);
  final analytics = ref.watch(analyticsServiceProvider);
  final remoteConfig = ref.watch(wallpaperRemoteConfigServiceProvider); // [NEW]
  final fcm = ref.watch(fcmServiceProvider);

  final history = ref.watch(historyServiceProvider);
  final config = ref.watch(configServiceProvider);
  final plugin = ref.watch(enginePluginAdapterProvider);
  final followedAuthorRepo = ref.watch(followedAuthorRepositoryProvider);

  final userProfiling = ref.watch(userProfilingServiceProvider); // [NEW]
  final configLoader = ref.watch(pyroConfigLoaderProvider); // [NEW]

  final engine = AuraMasterEngine(
    weather,
    behavior,
    analytics,
    remoteConfig,
    fcm,
    history,
    config,
    plugin,
    userProfiling, // [NEW]
    followedAuthorRepo,
    configLoader,
  );

  // Initialize engine (fire and forget or await in main)
  // Ensure Isar is initialized before this if possible, usually by main() calling IsarService.init()
  engine.init();

  return engine;
});
