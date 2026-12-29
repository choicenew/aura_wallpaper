import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:isar_community/isar.dart';
import 'package:aura_wallpaper/domain/models/interaction_flow.dart';
import '../models/user_profile_entity.dart';
import '../../domain/engine/algorithm_types.dart';

class UserProfilingService {
  final Isar _isar;
  // In-memory cache for fast access by Engine
  int _currentSensitivityLevel = 0;
  Set<String> _sensitiveKeywords = {}; // Dynamic list from Engine

  final _levelController = StreamController<int>.broadcast();
  Stream<int> get onLevelChanged => _levelController.stream;

  UserProfilingService(this._isar) {
    _init();
  }

  // Update keywords dynamically (Called by Engine)
  void updateSensitiveKeywords(Set<String> newKeywords) {
    _sensitiveKeywords = newKeywords;
    debugPrint(
        '[ProfilingService] Updated Sensitive Keywords: count=${_sensitiveKeywords.length}');
  }

  Future<void> _init() async {
    final profile = await _isar.userProfileEntitys
        .filter()
        .userIdEqualTo('primary_user')
        .findFirst();
    if (profile != null) {
      _currentSensitivityLevel = profile.sensitivityLevel;
      debugPrint(
          '[ProfilingService] Loaded User Level: $_currentSensitivityLevel');
    } else {
      // Create default
      final newProfile = UserProfileEntity()
        ..userId = 'primary_user'
        ..sensitivityLevel = 0;

      await _isar.writeTxn(() async {
        await _isar.userProfileEntitys.put(newProfile);
      });
      _currentSensitivityLevel = 0;
      debugPrint('[ProfilingService] Created Default Profile (Level 0)');
    }
  }

  // Exposed for Engine (Sync Access)
  int get currentLevel => _currentSensitivityLevel;

  // Process Interaction Flow
  Future<void> processInteraction(InteractionFlow flow) async {
    // 1. Calculate Score for this single interaction
    double score = UserSensitivityCalculator.calculateInteractionScore(flow,
        sensitiveKeywords: _sensitiveKeywords);

    if (score <= 0) return; // Ignore neutral interactions

    // 2. Update Profile
    await _isar.writeTxn(() async {
      final profile = await _isar.userProfileEntitys
          .filter()
          .userIdEqualTo('primary_user')
          .findFirst();
      if (profile != null) {
        // Add score
        profile.sensitivityScore += score;
        profile.lastLevelUpdate = DateTime.now();

        // Check for Level Up
        int newLevel = UserSensitivityCalculator.determineLevel(
            profile.sensitivityLevel, profile.sensitivityScore);

        if (newLevel != profile.sensitivityLevel) {
          debugPrint(
              '[ProfilingService] LEVEL CHANGE: ${profile.sensitivityLevel} -> $newLevel');
          profile.sensitivityLevel = newLevel;
          _currentSensitivityLevel = newLevel; // Update cache
          _levelController.add(newLevel);
        }

        await _isar.userProfileEntitys.put(profile);
      }
    });
  }
}

/// Pure Logic Calculator for Testing
class UserSensitivityCalculator {
  // Scoring Logic (The "Core" of Deep Profiling)
  static double calculateInteractionScore(InteractionFlow flow,
      {Set<String> sensitiveKeywords = const {}}) {
    double flowScore = 0.0;

    // A. Content Check (Using sourceTags from Flow)
    // Pass sensitiveKeywords to the check function
    bool hasSensitiveTags =
        _checkSensitiveTags(flow.sourceTags, sensitiveKeywords);
    if (!hasSensitiveTags) return 0.0; // Not a sensitive interaction

    // Base Score
    flowScore += 1.0;

    // B. Depth Multiplier (Time)
    if (flow.viewDurationMillis > 5000) {
      // > 5s
      flowScore += 2.0;
    }
    if (flow.viewDurationMillis > 10000) {
      // > 10s (Deep Read)
      flowScore += 3.0; // Cumulative with previous? Or replace?
      // Original logic was cumulative: += 2.0 then += 3.0 = total +5.0 extra?
      // Let's assume cumulative based on previous code structure.
      // Wait, previous code was:
      // if (>5000) flowScore += 2.0;
      // if (>10000) flowScore += 3.0;
      // So >10s gets both (+5.0 total).
    }

    // C. Intent Multiplier (The "Seeker" signal)
    if (flow.intent == InteractionIntent.inspect) {
      flowScore += 5.0; // High intent: Zooming in
    }

    // D. Action Multiplier
    if (flow.isDownloaded || flow.isFollowedAuthor) {
      flowScore += 10.0; // Strongest signal
    }

    return flowScore;
  }

  static int determineLevel(int currentLevel, double totalScore) {
    // Simple Thresholds (Can be tuned)
    if (totalScore > 1000) return 5; // Extreme
    if (totalScore > 500) return 4; // High
    if (totalScore > 200) return 3; // Seeker (Medium)
    if (totalScore > 50) return 2; // Low
    if (totalScore > 10) return 1; // Light
    return currentLevel; // No downgrade logic here yet, only upgrade
  }

  static bool _checkSensitiveTags(
      List<String> tags, Set<String> sensitiveKeywords) {
    if (sensitiveKeywords.isEmpty) return false;
    return tags
        .any((t) => sensitiveKeywords.any((k) => t.toLowerCase().contains(k)));
  }
}
