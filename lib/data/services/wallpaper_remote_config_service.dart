import 'dart:async';
import 'package:pyro_config_remote/pyro_config_remote.dart';
import 'package:aura_wallpaper/config/app_constants.dart';
import 'package:aura_wallpaper/config/ad_config.dart';

/// Wallpaper Specific Bridge for Remote Config
/// Wraps the generic [AuraRemoteConfig] with Wallpaper-specific keys and defaults.
class WallpaperRemoteConfigService {
  late final AuraRemoteConfig _remote;

  // Expose the generic stream if needed by MasterEngine for hot-reload wiring
  Stream<Map<String, dynamic>> get onConfigUpdated => _remote.onConfigUpdated;

  // --- Wallpaper Defaults ---
  static const Map<String, dynamic> _defaults = {
    "algo_params": {
      "base_entropy": 0.1,
      "bored_entropy": 0.6,
      "bored_threshold_swipes": 5,
      "immersed_threshold_ms": 3000,
      "high_impact_chance_bored": 0.20,
      "high_impact_chance_immersed": 0.08,
      "decay_factor": 0.95,
      "therapy_weight": 1.5,
      "memory_recall_base_prob": 0.05,
      "memory_recall_exploration_rate": 0.2,
      "followed_author_base_prob": 0.15
    },
    "ad_strategy": {
      "ad_interval_base": 10,
      "ad_interval_rapid": 12,
      "enable_admob_globally": true,
      "force_tier3_for_all": false
    },
    "ad_ids": {
      "banner_id": AdConstants.bannerId,
      "adaptive_banner_id": AdConstants.adaptiveBannerId,
      "interstitial_id": AdConstants.interstitialId,
      "rewarded_interstitial_id": AdConstants.rewardedInterstitialId,
      "rewarded_id": AdConstants.rewardedId,
      "native_id": AdConstants.nativeId,
      "app_open_id": AdConstants.appOpenId,

      // Magma / Unity Support
      "unity_game_id_android": AdConstants.unityGameIdAndroid,
      "unity_game_id_ios": AdConstants.unityGameIdIos,
      "unity_banner_id": AdConstants.unityBannerPlacementId,
      "unity_interstitial_id": AdConstants.unityInterstitialPlacementId,
      "unity_rewarded_id": AdConstants.unityRewardedPlacementId
    },
    // "risk_rules" removed - managed by Pyro SafetyConfig

    "placement_rules": {
      "enable_manual_banner": false,
      "show_banner_home_feed_waterfall": true,
      "show_banner_home_feed_immersive": false,
      "show_image_detail_banner": true,
      "show_banner_default": true,
      "show_native_feed_ad": true,
      "show_native_waterfall_ad": true
    },
    "pyro_config": {"safety_config_url": "", "resonance_config_url": ""}
  };

  WallpaperRemoteConfigService({AuraRemoteConfig? override}) {
    _remote = override ??
        AuraRemoteConfig(
          cloudflareUrl:
              AppConstants.cloudflareConfigUrl, // Wallpaper specific endpoint
          defaults: _defaults,
          cacheKey: AppConstants.wallpaperCacheKey,
        );
  }

  Future<void> init() async {
    await _remote.init();
  }

  // --- Typed Getters (Bridging functionality) ---

  // Pyro Engine Configs
  String get pyroSafetyConfigUrl =>
      _remote.getString('pyro_config', 'safety_config_url');
  String get pyroResonanceConfigUrl =>
      _remote.getString('pyro_config', 'resonance_config_url');

  // Algo Params
  double get baseEntropy => _remote.getDouble('algo_params', 'base_entropy');
  double get boredEntropy => _remote.getDouble('algo_params', 'bored_entropy');
  int get boredThresholdSwipes =>
      _remote.getInt('algo_params', 'bored_threshold_swipes');
  int get immersedThresholdMs =>
      _remote.getInt('algo_params', 'immersed_threshold_ms');
  double get highImpactChanceBored =>
      _remote.getDouble('algo_params', 'high_impact_chance_bored');
  double get highImpactChanceImmersed =>
      _remote.getDouble('algo_params', 'high_impact_chance_immersed');

  // Resonance Params
  double get decayFactor => _remote.getDouble('algo_params', 'decay_factor');
  double get therapyWeight =>
      _remote.getDouble('algo_params', 'therapy_weight');

  // Memory Recall Params
  double get memoryRecallBaseProbability =>
      _remote.getDouble('algo_params', 'memory_recall_base_prob');
  double get memoryRecallExplorationRate =>
      _remote.getDouble('algo_params', 'memory_recall_exploration_rate');

  // Followed Author Params
  double get followedAuthorBaseProbability =>
      _remote.getDouble('algo_params', 'followed_author_base_prob');

  // Ad Strategy
  int get adIntervalBase => _remote.getInt('ad_strategy', 'ad_interval_base');
  int get adIntervalRapid => _remote.getInt('ad_strategy', 'ad_interval_rapid');
  bool get enableAdMobGlobally =>
      _remote.getBool('ad_strategy', 'enable_admob_globally');
  bool get forceTier3ForAll =>
      _remote.getBool('ad_strategy', 'force_tier3_for_all');

  // Ad IDs (AdMob - Legacy/Primary)
  String get bannerAdId => _remote.getString('ad_ids', 'banner_id');
  String get adaptiveBannerAdId =>
      _remote.getString('ad_ids', 'adaptive_banner_id');
  String get interstitialAdId => _remote.getString('ad_ids', 'interstitial_id');
  String get rewardedInterstitialAdId =>
      _remote.getString('ad_ids', 'rewarded_interstitial_id');
  String get rewardedAdId => _remote.getString('ad_ids', 'rewarded_id');
  String get nativeAdId => _remote.getString('ad_ids', 'native_id');
  String get appOpenAdId => _remote.getString('ad_ids', 'app_open_id');

  // Magma / Unity IDs
  String get unityGameIdAndroid =>
      _remote.getString('ad_ids', 'unity_game_id_android');
  String get unityGameIdIos => _remote.getString('ad_ids', 'unity_game_id_ios');
  String get unityBannerId => _remote.getString('ad_ids', 'unity_banner_id');
  String get unityInterstitialId =>
      _remote.getString('ad_ids', 'unity_interstitial_id');
  String get unityRewardedId =>
      _remote.getString('ad_ids', 'unity_rewarded_id');

  // Risk Rules are now managed by TagSanitizer (Pyro Engine)

  // Placement Rules (Manual Bridge)
  bool get enableManualBanner =>
      _remote.getBool('placement_rules', 'enable_manual_banner');
  bool get showImageDetailBanner =>
      _remote.getBool('placement_rules', 'show_image_detail_banner');
  bool get showNativeFeedAd =>
      _remote.getBool('placement_rules', 'show_native_feed_ad');
  bool get showNativeWaterfallAd =>
      _remote.getBool('placement_rules', 'show_native_waterfall_ad');

  bool shouldShowBanner(String placementKey) {
    try {
      final section = _remote.getSection('placement_rules');
      if (section.containsKey(placementKey)) {
        return section[placementKey] == true;
      }
      return _remote.getBool('placement_rules', 'show_banner_default');
    } catch (e) {
      return true; // Default safe fallback
    }
  }
}
