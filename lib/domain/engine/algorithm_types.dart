// lib/core/engine/algorithm_types.dart

import 'package:aura_wallpaper/domain/entities/wallpaper.dart';

// ignore_for_file: implementation_imports
// Export everything from Pyro Algorithm Recommend EXCEPT Decision
// We keep Decision locally because it depends on WallpaperEntity (Domain).
// Pyro's Decision is generic, which is great for the engine but the UI expects concrete WallpaperEntity.
export 'package:pyro_algorithm_recommend/pyro_algorithm_recommend.dart'
    hide Decision;
export 'package:pyro_algorithm_recommend/src/models/safety_config.dart';
export 'package:pyro_algorithm_recommend/src/models/resonance_config.dart';
export 'package:pyro_algorithm_recommend/src/safety/tag_sanitizer.dart';
export 'package:pyro_algorithm_recommend/src/algorithms/attention_algorithm.dart';
export 'package:pyro_algorithm_recommend/src/algorithms/variable_reward_algorithm.dart';
export 'package:pyro_algorithm_recommend/src/algorithms/negative_feedback_algorithm.dart';
export 'package:pyro_algorithm_recommend/src/algorithms/memory_recall_algorithm.dart';
export 'package:pyro_algorithm_recommend/src/algorithms/followed_author_algorithm.dart';
export 'package:pyro_algorithm_recommend/src/algorithms/commercial_pacing_algorithm.dart';
// Note: Pyro types like AtmosphereState, UserConfig, RiskProfile will be used globally.

// --- Local Decision Class (Domain Specific) ---
// This acts as the "Bridge" or "Concrete Implementation" of a Decision for this App.

// NOTE: We could potentially make this implement/extend Pyro's generic decision if we wanted polymorphism,
// but for simple JSON/Data passing, a standalone class is fine as long as the engine produces it.
import 'package:pyro_algorithm_recommend/pyro_algorithm_recommend.dart'
    show
        RiskProfile,
        AdTrafficTier; // Explicitly import needed types for Decision

class Decision {
  final String type; // 'FETCH', 'LOCAL', 'NOTHING', 'COLOR', 'AD'
  final String? query;
  final String? colorHex;
  final int intervalMinutes; // Next update interval
  final bool isAd; // Is Ad placeholder
  final String reason; // Explainability
  final RiskProfile? riskProfile; // RESTORED
  final AdTrafficTier? adTier; // REPLACED: New standard
  final WallpaperEntity? recallEntity; // Domain Specific
  final String? pluginId; // Force specific plugin

  Decision(this.type,
      {this.query,
      this.colorHex,
      this.intervalMinutes = 60,
      this.isAd = false,
      this.riskProfile,
      this.adTier,
      this.recallEntity,
      this.pluginId,
      required this.reason});

  // Factory Methods matching Pyro's intent but producing Domain Objects

  factory Decision.ad(
          {required AdTrafficTier tier, required RiskProfile risk}) =>
      Decision('AD',
          intervalMinutes: 0,
          isAd: true,
          adTier: tier,
          riskProfile: risk,
          reason: "流量变现($tier | $risk)");

  factory Decision.fetch(String query,
          {int interval = 60,
          String reason = "Algorithm Recommendation",
          String? pluginId}) =>
      Decision('FETCH',
          query: query,
          intervalMinutes: interval,
          reason: reason,
          pluginId: pluginId);

  factory Decision.recall(WallpaperEntity entity) => Decision('RECALL',
      recallEntity: entity, reason: "Memory Recall (Nostalgia)");

  factory Decision.followedAuthor(String authorName, String sourceId) =>
      Decision('FETCH',
          query: authorName,
          pluginId: sourceId,
          reason: "Followed Author Update");
}
