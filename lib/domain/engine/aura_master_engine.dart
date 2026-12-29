// lib/domain/engine/aura_master_engine.dart

import 'dart:async';
import 'dart:math';

// Domain Entities
import 'package:aura_wallpaper/domain/entities/wallpaper.dart';
import 'package:aura_wallpaper/domain/repository/followed_author_repository.dart';
// Core Engine (The Independent Package)
import 'package:pyro_engine/pyro_engine.dart' hide Decision;

import '../../data/services/analytics_service.dart';
import '../../data/services/fcm_service.dart';
import '../../data/services/pyro_config_loader.dart';
import '../../data/services/user_behavior_service.dart';
import '../../data/services/user_profiling_service.dart';
import '../../data/services/wallpaper_remote_config_service.dart';
// Services
import '../../data/services/weather_service.dart';
// Adapters
import '../../infrastructure/adapters/pyro_adapter.dart';
import 'algorithm_types.dart';

// -------------------------------------------------------------------------
// Interfaces
// -------------------------------------------------------------------------

abstract class IHistoryService {
  Future<Map<String, double>> getRawTagScores();
  Future<List<String>> getDislikedTags();
  Future<List<String>> getSkippedTags();
  Future<List<String>> getRecentTags();
  Future<String> getTopTag();
  Future<List<WallpaperEntity>> getCachedMemories();
}

abstract class IConfigService {
  Future<UserConfig> getUserConfig();
  Future<String?> getShadowId();
}

abstract class IPluginService {
  Future<List<dynamic>> getActivePlugins();
}

// -------------------------------------------------------------------------
// AuraMasterEngine (The Orchestrator)
// -------------------------------------------------------------------------

class AuraMasterEngine {
  final WeatherService _weatherService;
  final UserBehaviorService _behaviorService;
  final AnalyticsService _analytics;
  final WallpaperRemoteConfigService _remoteConfig;
  final FCMService _fcm;

  final IHistoryService _historyService;
  final IConfigService _configService;
  final IPluginService _pluginService;
  final UserProfilingService _userProfilingService;
  final FollowedAuthorRepository _followedAuthorRepository;
  final PyroConfigLoader _configLoader;

  // --- Algorithm Instances (From Pyro Engine) ---

  // 1. Atomic Calculators
  final _attentionAlgo = AttentionAlgorithm();
  // final _behaviorAlgo = BehaviorAlgorithm();

  // 2. Synthesizers
  final _engagementAlgo = EngagementAlgorithm();
  final _variableRewardAlgo = VariableRewardAlgorithm();

  // 3. Decision Engines
  late ResonanceAlgorithm _resonanceAlgo;
  late TagSanitizer _tagSanitizer;

  // Default config: Clean and empty by default (Left for host App and Shadow Accounts to inject)
  static const _defaultResonanceConfig = ResonanceConfig.empty;

  final _aestheticAlgo =
      NegativeFeedbackAlgorithm(); // Renamed from AestheticAlgorithm
  final _riskMaster = RiskMasterEngine();
  final _memoryRecallAlgo = MemoryRecallAlgorithm();
  final _followedAuthorAlgo = FollowedAuthorAlgorithm(); // Legacy

  // 4. Schedulers
  final _pacingAlgo = CommercialPacingAlgorithm();

  // [NEW] Dynamic Safe Hosts from Remote Config
  List<String> _currentSafeHosts = [];

  // [NEW] Ad Strategy Broadcast
  final _adStrategyController = StreamController<AdTrafficTier>.broadcast();
  Stream<AdTrafficTier> get onAdStrategyChanged => _adStrategyController.stream;

  AuraMasterEngine(
    this._weatherService,
    this._behaviorService,
    this._analytics,
    this._remoteConfig,
    this._fcm,
    this._historyService,
    this._configService,
    this._pluginService,
    this._userProfilingService,
    this._followedAuthorRepository,
    this._configLoader,
  ) {
    // Initialize Resonance with Config
    _resonanceAlgo = ResonanceAlgorithm(_defaultResonanceConfig);
    // Initialize Sanitizer with safe empty config
    _tagSanitizer = TagSanitizer(SafetyConfig.empty);
  }

  Future<void> init() async {
    await _analytics.init();
    await _remoteConfig.init();
    await _fcm.init();

    // Start listening for updates
    _configureAlgorithms();

    // [NEW] Listen for User Level Changes -> Ad Strategy Update
    _userProfilingService.onLevelChanged.listen((newLevel) {
      _handleUserLevelChange(newLevel);
    });

    // [NEW] Load Pyro Configs via Loader
    try {
      // Parallel fetch using URLs from initialized RemoteConfig
      final safetyFuture =
          _configLoader.fetchSafetyConfig(_remoteConfig.pyroSafetyConfigUrl);
      final resonanceFuture = _configLoader
          .fetchResonanceConfig(_remoteConfig.pyroResonanceConfigUrl);

      final results = await Future.wait([safetyFuture, resonanceFuture]);
      final safetyConfig = results[0] as SafetyConfig;
      final resonanceConfig = results[1] as ResonanceConfig?;

      // Apply
      _tagSanitizer = TagSanitizer(safetyConfig);
      if (resonanceConfig != null) {
        _resonanceAlgo = ResonanceAlgorithm(resonanceConfig);
      }

      // Sync sensitive keywords to Profiling Service
      _userProfilingService.updateSensitiveKeywords(safetyConfig.blacklist);
    } catch (e) {
      print("[AuraEngine] Pyro Config Load Failed: $e");
    }

    // Initialize Ads with Remote Config IDs
    // [DEPRECATED] AdManager.initialize replaced by Magma in main.dart
    // final adConfig = AdConfig(...);
    // AdManager.initialize(adConfig);
  }

  /// Updates dynamic params and listens for remote config changes
  void _configureAlgorithms() {
    // Subscribe to Remote Config Stream for Hot Updates
    _remoteConfig.onConfigUpdated.listen((_) async {
      print(
          "[AuraMasterEngine] Remote Config Updated. Refreshing Pyro Configs...");

      try {
        // 1. Refetch Pyro Configs
        final safetyFuture =
            _configLoader.fetchSafetyConfig(_remoteConfig.pyroSafetyConfigUrl);
        final resonanceFuture = _configLoader
            .fetchResonanceConfig(_remoteConfig.pyroResonanceConfigUrl);

        final results = await Future.wait([safetyFuture, resonanceFuture]);
        final safetyConfig = results[0] as SafetyConfig;
        final resonanceConfig = results[1] as ResonanceConfig?;

        // 2. Update Algorithms
        // A. Tag Sanitizer (Safety)
        _tagSanitizer = TagSanitizer(safetyConfig);

        // [NEW] Update Dynamic Safe Hosts
        _currentSafeHosts = safetyConfig.safeHosts;

        // B. Resonance (Interest)
        if (resonanceConfig != null) {
          _resonanceAlgo = ResonanceAlgorithm(resonanceConfig);
        }

        // C. User Profiling Service (Push new sensitive keywords)
        // Extract "blacklist" or define a specific "sensitive" list in SafetyConfig if needed.
        // For now, assuming blacklist contains the sensitive keywords to watch for.
        // Or if SafetyConfig has a specific field, use that.
        // Based on current SafetyConfig, it has 'blacklist'.
        _userProfilingService.updateSensitiveKeywords(safetyConfig.blacklist);

        print("[AuraMasterEngine] Algorithm Configs Refreshed Successfully.");
      } catch (e) {
        print("[AuraMasterEngine] Failed to refresh Pyro Configs: $e");
      }
    });
  }

  void _handleUserLevelChange(int newLevel) {
    // Convert int -> Enum
    final userSensitivity = UserSensitivityLevel
        .values[newLevel.clamp(0, UserSensitivityLevel.values.length - 1)];

    // We need 'plugins' to determine risk, but getting them async here is tricky.
    // For now, let's assume 'environmental risk' doesn't change as fast as user level
    // OR just use an empty list if only UserLevel matters heavily.
    // Ideally, we should cache the last known plugins or re-fetch.
    // Let's re-fetch for correctness, but fire-and-forget.
    _pluginService.getActivePlugins().then((plugins) {
      final pyroPlugins = plugins.map((p) => PyroPluginAdapter(p)).toList();

      // [REF] Use Strict Mapping for Ad Tier with VIP Override
      _configService.getUserConfig().then((config) {
        final AdTrafficTier newTier;
        if (config.isVip) {
          newTier = AdTrafficTier.none; // VIP -> No Ads
        } else {
          newTier = _riskMaster.determineAdTier(userLevel: userSensitivity);
        }

        print(
            "[AuraMasterEngine] Level $newLevel (VIP: ${config.isVip}) -> Ad Strategy: $newTier");
        _adStrategyController.add(newTier);
      });
    });
  }

  // --- The Core Feed Composition Flow ---
  Future<List<Decision>> generateFeed(int count) async {
    // Step 1: Parallel Data Fetching
    final weatherFuture = _weatherService.fetchCurrentWeather(lat: 0, lng: 0);
    final metricsFuture = _behaviorService.getMetrics();
    final scoresFuture = _historyService.getRawTagScores();
    final dislikedFuture = _historyService.getDislikedTags();
    final skippedFuture = _historyService.getSkippedTags();
    final configFuture = _configService.getUserConfig();
    final pluginsFuture = _pluginService.getActivePlugins();
    final memoriesFuture = _historyService.getCachedMemories();
    final followedAuthorsFuture =
        _followedAuthorRepository.getFollowedAuthors();

    await Future.wait([
      weatherFuture,
      metricsFuture,
      scoresFuture,
      dislikedFuture,
      skippedFuture,
      configFuture,
      pluginsFuture,
      memoriesFuture,
      followedAuthorsFuture
    ]);

    final weather = await weatherFuture;
    final rawMetrics = await metricsFuture;
    final historyScores = await scoresFuture;
    final config = await configFuture; // Moved up for safety check

    // [NEW] Sanitize History Tags (Safety Layer)
    final Map<String, double> sanitizedScores;
    // ... (rest is same)
    if (config.enableTagSanitization) {
      sanitizedScores = <String, double>{};
      for (var entry in historyScores.entries) {
        final cleanTag = _tagSanitizer.sanitize(entry.key);
        if (cleanTag != null) {
          // Accumulate scores if multiple dirty tags map to same clean tag
          sanitizedScores[cleanTag] =
              (sanitizedScores[cleanTag] ?? 0.0) + entry.value;
        }
      }
    } else {
      // User opted out of safety/cleaning -> Use raw scores
      sanitizedScores = historyScores;
    }

    final dislikedTags = await dislikedFuture;
    final skippedTags = await skippedFuture;
    // config awaited above
    final plugins = await pluginsFuture;
    final memories = await memoriesFuture;
    final followedAuthors = await followedAuthorsFuture;

    // Step 2: Atomic Metrics Calculation
    double attentionScore = rawMetrics.averageAttentionScore;
    if (attentionScore == 0.0) {
      attentionScore = _attentionAlgo.calculateScore(
          viewDurationMillis: (rawMetrics.sessionDurationSeconds % 60) * 1000,
          hasDeepInteraction: false, // Wallpaper: Zoom/Pan
          isSaved: false);
    }

    // Step 3: Strategy Synthesis (Engagement)
    final engagementParams = _engagementAlgo.calculate(
        attentionScore: attentionScore,
        rapidSwitchCount: rawMetrics.rapidSwitchCount,
        sessionDuration: rawMetrics.sessionDurationSeconds,
        externalActivitySignal: rawMetrics.externalActivitySignal);

    // Step 4: Decision Layer Execution

    // 4.1 Risk & Traffic
    final int rawLevel = _userProfilingService.currentLevel;
    final UserSensitivityLevel userSensitivity = UserSensitivityLevel
        .values[rawLevel.clamp(0, UserSensitivityLevel.values.length - 1)];

    // ADAPTER: Wrap plugins
    final pyroPlugins = plugins.map((p) => PyroPluginAdapter(p)).toList();

    // Changed from RiskProfile to AdTrafficTier
    // [REF] Calculate separate Risk and Tier
    final AdTrafficTier adTier;
    if (config.isVip) {
      adTier = AdTrafficTier.none;
    } else {
      adTier = _riskMaster.determineAdTier(userLevel: userSensitivity);
    }

    // [REF] Inject Dynamic Safe Hosts from SafetyConfig
    // Note: _tagSanitizer has SafetyConfig but it might be private.
    // Better to store 'currentSafetyConfig' in AuraMasterEngine state.
    // For now, access via a new field or assume TagSanitizer exposes it if needed.
    // OR just skip dynamic hosts for now if not easily accessible without refactoring TagSanitizer.
    // Wait, we have access to _tagSanitizer, but maybe we need to store safeHosts separately from remote config update.
    // Let's assume we can get it or just pass null for default.
    // Actually, let's add a `_currentSafeHosts` field to AuraMasterEngine updated in `_configureAlgorithms`.

    final RiskProfile riskProfile = _riskMaster.determineRiskProfile(
        plugins: pyroPlugins,
        userLevel: userSensitivity,
        safeHosts: _currentSafeHosts);

    // 4.2 Aesthetics (Negative Filtering)
    final negativePrefs = _aestheticAlgo.computeNegativePreferences(
        dislikedTags: dislikedTags, skippedTags: skippedTags);

    // 4.3 Resonance (Content Weighting)
    final weightedTags = _resonanceAlgo.computeWeights(
      baseWeights: sanitizedScores,
      weather: weather,
      config: config,
      negativePrefs: negativePrefs,
    );

    // 4.4 Variable Reward (Jackpot/High Impact)
    final dispatchSignal =
        _variableRewardAlgo.shouldTriggerJackpot(engagementParams.state, 20);

    // Step 5: Scheduling (Dynamic Breathing Pacing)
    final adSlots =
        _pacingAlgo.calculateAdSlots(count, engagementParams.entropy);

    // Step 6: Feed Composition
    List<Decision> feed = [];
    double currentEntropy = engagementParams.entropy;

    for (int i = 0; i < count; i++) {
      // A. Ads (Commercial Pacing)
      if (adSlots.contains(i)) {
        feed.add(Decision.ad(tier: adTier, risk: riskProfile));
        continue;
      }

      // B. Variable Reward (High Impact Dispatch)
      if (dispatchSignal.trigger && i == 5) {
        String topTag = _rouletteWheelSelection(weightedTags, 0.0);
        feed.add(
            Decision.fetch(topTag, reason: "Variable Reward (High Impact)"));
        continue;
      }

      // C. Memory Recall (Nostalgia)
      if (_memoryRecallAlgo
          .shouldRecall(_remoteConfig.memoryRecallBaseProbability)) {
        // ADAPTER: Wrap memories
        final pyroMemories =
            memories.map((m) => PyroContentAdapter(m)).toList();

        final candidateWrapper = _memoryRecallAlgo.selectCandidate(
          pyroMemories,
          weightedTags,
          explorationFactor: _remoteConfig.memoryRecallExplorationRate,
        );

        if (candidateWrapper != null) {
          // Unwrap Adapter to get Domain Entity
          // We must cast because selectCandidate logic returned wrapper
          // But wait, candidateWrapper IS PyroContentAdapter type if the list was List<PyroContentAdapter>
          // So we can access .entity
          if (candidateWrapper is PyroContentAdapter) {
            feed.add(Decision.recall(candidateWrapper.entity));
            continue;
          }
        }
      }

      // D. Followed Authors
      if (_followedAuthorAlgo
          .shouldRecommend(_remoteConfig.followedAuthorBaseProbability)) {
        final author = _followedAuthorAlgo.selectCandidate(followedAuthors);
        if (author != null) {
          feed.add(Decision.followedAuthor(author.authorName, author.sourceId));
          continue;
        }
      }

      // E. Standard Content
      String keyword = _rouletteWheelSelection(weightedTags, currentEntropy);
      feed.add(Decision.fetch(keyword));
    }

    return feed;
  }

  // Background task
  Future<Decision> computeBackgroundUpdate() async {
    final weather = await _weatherService.fetchCurrentWeather(lat: 0, lng: 0);
    final history = await _historyService.getRawTagScores();
    final config = await _configService.getUserConfig();

    final weightedTags = _resonanceAlgo.computeWeights(
      baseWeights: history,
      weather: weather,
      config: config,
      negativePrefs: NegativePreferences.empty,
    );

    String keyword = _rouletteWheelSelection(weightedTags, 0.2);
    return Decision.fetch(keyword, interval: 60);
  }

  String _rouletteWheelSelection(Map<String, double> weights, double entropy) {
    double total = weights.values.fold(0.0, (a, b) => a + b);
    if (total <= 0) return "random";

    double randomScore = total * (entropy / (1.0 - entropy + 0.001));
    double finalTotal = total + randomScore;
    double point = Random().nextDouble() * finalTotal;

    if (point > total) return "random";

    double current = 0.0;
    for (var e in weights.entries) {
      current += e.value;
      if (point <= current) return e.key;
    }
    return weights.keys.first;
  }
}
